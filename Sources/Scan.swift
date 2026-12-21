import Foundation

func scan(mode:ScanMode = .normal,prior:Obj?=nil,progress:(String)->Void) throws -> (Obj,Obj) {
    let start=Date()
    progress("正在读取 APFS 容量")
    _=try capacity()
    let (raw,warnings)=try volumeUsage(mode,progress:progress)
    guard let scanned=raw[dataRoot] else {throw Failure("数据卷读取失败。请检查磁盘权限。")}
    var errors=warnings.count
    var sizes=[String:Int]()
    for (p,n) in raw {sizes[p==dataRoot ? "/" : String(p.dropFirst(dataRoot.count))]=n}
    let homeVisible=sizes[home] != nil
    progress("正在比对缓存、版本与聊天附件")
    var items=homeVisible ? candidates(&sizes,&errors) : []
    if homeVisible {
        for p in [home+"/.vscode/extensions",home+"/.nvm/versions/node",support+"/Steam",support+"/Code",home+"/.codex",wx,offline] where valid(p) != nil {
            if let (extra,issues)=try? usage(p,p==wx ? 3 : p==offline ? 0 : 1) {
                sizes.merge(extra){_,new in new}
                errors+=issues.count
            }else {errors+=1}
        }
    }
    progress("正在筛选大文件与目录变化")
    var files=homeVisible ? largeFiles(&errors) : []
    let personal=Set(personalFolders.map{home+"/"+$0})
    var current=[String:Int](),changes=[Obj](),nodes=[String:[Obj]]()
    let old=prior?["sizes"] as? [String:Int]
    func location(_ p:String)->String {
        let source=dataRoot+p
        guard raw[source] != nil else {return p}
        if let a=info(source), let b=info(p),a.st_dev==b.st_dev,a.st_ino==b.st_ino {return p}
        return source
    }
    for (p,n) in sizes where p != "/" && sizes[p.parent] != nil {
        let key=p.digest
        current[key]=n
        let name=p.leaf.hasPrefix("wxid_") ? "微信账号" : folderNames[p.leaf] ?? (p.hasSuffix(".app") ? String(p.leaf.dropLast(4)) : p.leaf)
        if n>=5*mb {
            var row:Obj=["path":p,"name":name,"location":location(p),"size":n]
            if p.parent=="/Applications",p.hasSuffix(".app"),let s=valid(p),location(p)==p {
                row=item(p,n,name,"app","仅移除应用本体，保留用户资料。先核对应用与运行状态。",name,s)
            }else if personal.contains(p.parent),!p.leaf.hasPrefix("."),let s=valid(p),location(p)==p {
                row=item(p,n,name,"folder","含整个文件夹及其子目录，需确认内容后移入废纸篓。","",s)
            }
            nodes[p.parent,default:[]].append(row)
        }
        if let old=old {
            let previous=old[key] ?? 0
            if previous>=0 && abs(n-previous)>=10*mb {
                changes.append(["name":name,"path":p,"location":location(p),"size":n,"delta":n-previous,"new":old[key]==nil])
            }
        }
    }
    if let bytes=sizes[wx],bytes>0 {nodes[wechat]=[["name":"微信账号数据","size":bytes,"path":wx]]}
    for key in nodes.keys {nodes[key]?.sort(by:largest)}
    let changedPaths=Set(changes.map{$0["path"] as! String})
    var parents=Set<String>()
    for key in changedPaths {
        var p=key.parent
        while p != "/" && !p.isEmpty {parents.insert(p);p=p.parent}
    }
    let diff=changes.filter{!parents.contains($0["path"] as! String)}.sorted{abs($0["delta"] as! Int)>abs($1["delta"] as! Int)}
    progress("正在核对安装包副本、应用状态和数据卷差额")
    let advice=recommendations(&items,&files,sizes)
    let disk=try capacity()
    let audit=coverage(disk,scanned,sum(nodes["/"] ?? []),warnings)
    let clock=ISO8601DateFormatter()
    clock.timeZone = .current
    let stamp=clock.string(from:Date())
    var report:Obj=["mode":mode.rawValue,"disk":disk,"stamp":stamp,"home":home,"nodes":nodes,"items":items,"files":files,
                    "seconds":round(-start.timeIntervalSinceNow*10)/10,"errors":errors,"scope":personalFolders,
                    "audit":audit,"advice":advice,"changes":Array(diff.prefix(60)),"homeVisible":homeVisible]
    if let last=prior?["stamp"] as? String,let free=prior?["free"] as? Int,free>=0 {
        report["last"]=["stamp":last,"free":free] as Obj
    }
    return (report,["stamp":stamp,"free":disk["free"]!,"sizes":current])
}

func summary(_ r:Obj)->Obj {
    var small=Obj()
    for key in ["mode","stamp","disk","audit","advice","errors","seconds","last","homeVisible"] {small[key]=r[key]}
    small["top"]=(r["nodes"] as? [String:[Obj]])?["/"]
    small["items"]=(r["items"] as? [Obj])?.map{row in row.filter{["name","app","tier","size","note","running"].contains($0.key)}}
    small["changes"]=Array(((r["changes"] as? [Obj]) ?? []).prefix(8))
    return small
}
