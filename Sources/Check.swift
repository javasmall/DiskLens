import Foundation

func parseList(_ text:String) throws -> [Obj] {
    let error=Failure("请使用完整导出的清单，不能包含空项、重叠路径或额外指令。")
    var raw=text.replacingOccurrences(of:"\r\n",with:"\n").trimmingCharacters(in:.whitespacesAndNewlines)
    if !raw.hasPrefix("[") {
        let pieces=raw.components(separatedBy:"\n[\n")
        guard pieces.count==2 else {throw error}
        raw="[\n"+pieces[1]
    }
    let tail="\n处理后报告成功项、跳过项及原因、清理前后可用空间和实测差额。"
    if raw.hasSuffix(tail) {raw.removeLast(tail.count)}
    guard let rows=try? JSONSerialization.jsonObject(with:Data(raw.utf8)) as? [Obj],
          !rows.isEmpty,rows.count<=2000 else {throw error}
    var paths=Set<String>()
    for row in rows {
        guard let p=row["path"] as? String,p.clean,!paths.contains(where:{overlap($0,p)}),
              let id=row["identity"] as? [String],id.count==3,row["bytes"] is Int,row["kind"] is String else {throw error}
        paths.insert(p)
    }
    return rows
}

func compare(_ rows:[Obj],_ report:Obj)->[Obj] {
    let nodes=report["nodes"] as? [String:[Obj]] ?? [:]
    let files=report["files"] as? [Obj] ?? []
    let items=report["items"] as? [Obj] ?? []
    var choices=[String:Obj]()
    for x in Array(nodes.values.joined())+files+items where x["identity"] != nil {
        if let path=x["path"] as? String {choices[path]=x}
    }
    let selected=Set(rows.compactMap{$0["path"] as? String})
    let processes=runningApps()
    return rows.map { x in
        let path=x["path"] as! String
        func result(_ message:String)->Obj {["path":path,"result":message]}
        guard let now=choices[path],let kind=now["kind"] as? String,kind==x["kind"] as? String else {return result("跳过 · 已不存在或不在当前候选范围")}
        guard let identity=now["identity"] as? [String],x["identity"] as? [String]==identity,
              x["bytes"] as? Int==now["size"] as? Int,valid(path,file:kind=="file")?.identity==identity else {return result("跳过 · 项目发生变化")}
        let original=now["duplicateOf"] as? String
        guard original==x["duplicateOf"] as? String,!selected.contains(original ?? "") else {return result("跳过 · 原件或副本关系变化，或同时选择了原件")}
        if now["running"] as? Bool==true || active(now["app"] as? String ?? "",processes)==true {return result("跳过 · 应用仍在运行")}
        return result(kind=="cache" ? "匹配 · 核对运行状态" : "匹配 · 需要确认")
    }
}
func check(_ path:String?) throws {
    let handle:FileHandle
    if let path=path,path != "-" {handle=try FileHandle(forReadingFrom:path.url)}else{handle = .standardInput}
    let bytes=handle.readDataToEndOfFile()
    guard var text=String(data:bytes,encoding:.utf8) else {throw Failure("清单编码须为 UTF-8。")}
    if text.first=="\u{FEFF}" {text.removeFirst()}
    let chosen=try parseList(text)
    let (r,_)=try scan {fputs($0+"\n",stderr)}
    let results=compare(chosen,r)
    print(String(decoding:try encode(results),as:UTF8.self))
    if results.contains(where:{($0["result"] as? String)?.hasPrefix("跳过")==true}) {exit(2)}
}
