import Foundation
import CryptoKit

func largeFiles(_ errors:inout Int)->[Obj] {
    var found=[Obj](),seen=Set<ino_t>()
    let skip:Set<String>=["node_modules","venv","__pycache__"]
    let bundles:Set<String>=["app","bundle","photoslibrary","pvm","framework","sparsebundle","pkg","library"]
    let temp:Set<String>=["part","download","crdownload","icloud"]
    for folder in personalFolders {
        let root=home+"/"+folder
        guard let base=valid(root) else { continue }
        var pending=[root]
        while let dir=pending.popLast() {
            guard let names=try? fm.contentsOfDirectory(atPath:dir) else {errors+=1;continue}
            for name in names where !name.hasPrefix(".") {
                let p=dir+"/"+name
                guard let s=info(p),s.local,s.st_dev==base.st_dev else {continue}
                let ext=(name as NSString).pathExtension.lowercased()
                if s.directory && !skip.contains(name) && !bundles.contains(ext) {pending.append(p);continue}
                let size=Int(s.st_blocks)*512
                guard s.regular,size>=50*mb,!temp.contains(ext),valid(p,file:true) != nil,seen.insert(s.st_ino).inserted else {continue}
                found.append(item(p,size,name,"file","个人文件，核对用途和备份后再移入废纸篓。","",s))
            }
        }
    }
    return Array(found.sorted(by:largest).prefix(150))
}

// Only read same-size local installers. Revalidate the opened file on both sides of the read.
func installerHash(_ path:String,_ id:[String],_ size:Int)->Data? {
    guard valid(path,file:true)?.identity==id else {return nil}
    let fd=open(path,O_RDONLY|O_NOFOLLOW|O_NONBLOCK)
    guard fd>=0 else {return nil}
    let handle=FileHandle(fileDescriptor:fd,closeOnDealloc:true)
    defer {try? handle.close()}
    func unchanged()->Bool {
        var s=stat()
        return fstat(fd,&s)==0 && s.regular && s.st_nlink==1 && s.local && s.st_size==size && s.identity==id
    }
    guard unchanged() else {return nil}
    var sha=SHA256(),remaining=size
    while remaining>0 {
        guard let chunk=try? handle.read(upToCount:min(remaining,mb)), !chunk.isEmpty else {return nil}
        sha.update(data:chunk)
        remaining-=chunk.count
    }
    return unchanged() ? Data(sha.finalize()) : nil
}
func installers(_ files:inout [Obj])->[Obj] {
    var groups=[Int:[Int]](),budget=2000*mb,result=[Obj]()
    for i in files.indices {
        let p=files[i]["path"] as! String
        guard p.parent==home+"/Downloads",["dmg","pkg"].contains((p as NSString).pathExtension.lowercased()),
              let s=valid(p,file:true),s.st_size<=1000*mb,s.st_size>0 else {continue}
        groups[Int(s.st_size),default:[]].append(i)
    }
    for (size,indexes) in groups.sorted(by:{$0.key<$1.key}) where indexes.count>1 && size*2<=budget {
        var matches=[Data:String]()
        func path(_ index:Int)->String { files[index]["path"] as! String }
        let ordered=indexes.sorted{(path($0).count,path($0)) < (path($1).count,path($1))}
        for i in ordered where size<=budget {
            let p=path(i)
            budget-=size
            guard let key=installerHash(p,files[i]["identity"] as! [String],size) else {continue}
            guard let original=matches[key] else {matches[key]=p;continue}
            files[i]["duplicateOf"]=original
            files[i]["tier"]="review"
            files[i]["note"]="与「"+original.leaf+"」校验一致。保留原件，确认未挂载后仅移除这份副本。"
            result.append(files[i])
        }
    }
    return result
}
let wechat=library+"/Containers/com.tencent.xinWeChat"
let wx=wechat+"/Data/Documents/xwechat_files"
let offline=support+"/yuque-desktop/Service Worker/CacheStorage"
func recommendations(_ items:inout [Obj],_ files:inout [Obj],_ sizes:[String:Int])->Obj {
    let names=runningApps()
    var totals=[String:Int](),manual=[Obj](),tiers=Obj()
    for x in items where x["kind"] as? String=="cache" {totals[x["app"] as! String,default:0]+=x["size"] as! Int}
    for i in items.indices {
        let app=items[i]["app"] as! String
        let running=active(app,names)
        items[i]["running"]=running as Any? ?? NSNull()
        items[i]["tier"]=items[i]["kind"] as? String != "cache" ? "review" :
            (running==false && (totals[app] ?? 0)>=20*mb ? "first" : "later")
    }
    items.append(contentsOf:installers(&files))
    for (key,title) in [("attach","微信聊天附件"),("video","微信聊天视频"),("file","微信聊天文件")] {
        let parts=sizes.filter{$0.key.hasPrefix(wx+"/") && $0.key.hasSuffix("/msg/"+key) && $0.key.parent.parent.parent==wx}
        let n=parts.values.reduce(0,+)
        if n>=20*mb {
            var row:Obj=["name":title,"size":n,"tier":"manual","path":"@wx-"+key,"app":"微信",
                        "note":"在微信「设置 → 存储空间」中按会话筛选，保留重要原件和聊天数据库。"]
            if parts.count==1 {row["location"]=parts.keys.first}
            manual.append(row)
        }
    }
    if let n=sizes[offline],n>=20*mb {
        manual.append(["name":"语雀离线网页","app":"语雀","size":n,"tier":"manual","path":"@yuque-offline","location":offline,
                       "note":"可能包含离线文档。确认同步后再通过应用管理，不直接删除目录。"])
    }
    for key in ["first","later","review","manual"] {
        let rows=(items+manual).filter{$0["tier"] as? String==key}
        var groups=[String:Int]()
        for x in rows {
            let app=x["app"] as? String ?? ""
            groups[app.isEmpty ? x["name"] as! String : app,default:0]+=x["size"] as! Int
        }
        tiers[key]=["count":rows.count,"size":sum(rows),"apps":pairs(groups)] as Obj
    }
    return ["tiers":tiers,"manual":manual,"processCheck":!names.isEmpty]
}
