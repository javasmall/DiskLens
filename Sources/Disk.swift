import Foundation

func usage(_ path:String,_ depth:Int) throws -> ([String:Int],[String]) {
    let (out,err,rc)=try run("/usr/bin/du",["-x","-k","-d",String(depth),path],timeout:600)
    return parseUsage(path,out,err,rc)
}

func parseUsage(_ path:String,_ out:Data,_ err:Data,_ rc:Int32) -> ([String:Int],[String]) {
    var result=[String:Int]()
    for bytes in out.split(separator:10) {
        guard let line=String(bytes:bytes,encoding:.utf8),let tab=line.firstIndex(of:"\t"),
              let amount=Int(line[..<tab]),amount>=0,amount<Int.max/1024 else {continue}
        let key=String(line[line.index(after:tab)...])
        if key.clean && (key==path || key.hasPrefix(path+"/")) {result[key]=amount*1024}
    }
    var warnings=String(decoding:err,as:UTF8.self).split(separator:"\n").map(String.init)
    if rc != 0 && warnings.isEmpty {warnings.append("读取未完成")}
    return (result,warnings)
}
func pairs(_ groups:[String:Int]) -> [[Any]] {
    groups.sorted{ $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value }.map {[$0.key,$0.value]}
}
func coverage(_ disk:Obj,_ scanned:Int,_ visible:Int,_ warnings:[String]) -> Obj {
    var categories=[String:Int](),blocked=0,denied=0
    let areas=[("/private/var/folders","系统与应用临时目录"),("/private/var/db","系统数据库"),("/private","其他系统运行目录"),(library,"用户资源库"),(home,"其他个人目录"),("/Library","系统级资源库"),("/System","系统资源"),("/.Spotlight-V100","Spotlight 索引")]
    for line in warnings {
        if line.hasSuffix(": Operation not permitted") {blocked+=1}
        else if line.hasSuffix(": Permission denied") {denied+=1}
        else {continue}
        let key=areas.first {line.hasPrefix("du: "+dataRoot+$0.0+"/") || line.hasPrefix("du: "+dataRoot+$0.0+": ")}?.1 ?? "其他受限位置"
        categories[key,default:0]+=1
    }
    let snapshots=(try? plist(["apfs","listSnapshots","-plist",dataRoot]))?["Snapshots"] as? [Obj]
    let data=disk["data"] as! Int
    let volumeDelta=(disk["total"] as! Int)-(disk["free"] as! Int)-data-sum(disk["volumes"] as! [Obj])
    return ["scanned":scanned,"visible":visible,"small":scanned-visible,"delta":data-scanned,"volumeDelta":volumeDelta,
            "snapshots":snapshots?.count as Any? ?? NSNull(),"protected":blocked,"denied":denied,"areas":pairs(categories),"other":warnings.count-blocked-denied]
}
