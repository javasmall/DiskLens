import Foundation

let folderNames = [
    "Users": "用户目录",
    "Applications": "应用程序",
    "Library": "资源库",
    "System": "系统资源",
    "private": "系统临时文件与数据库",
    "opt": "Homebrew 等工具",
    "usr": "本地工具",
    "Desktop": "桌面",
    "Downloads": "下载",
    "Documents": "文稿",
    "Pictures": "图片",
    "Movies": "影片",
    "Containers": "应用沙盒",
    "Group Containers": "共享容器",
    "Application Support": "应用支持数据",
    "Caches": "缓存",
    "com.tencent.xinWeChat": "微信",
    "com.tencent.qq": "QQ",
    "com.bytedance.macos.feishu": "飞书",
    "com.kingsoft.wpsoffice.mac": "WPS",
    "com.netease.163music": "网易云音乐",
    "com.tencent.meeting": "腾讯会议",
    "LarkShell": "飞书",
    "Code": "VS Code",
    "Lark.localized": "飞书",
    ".nvm": "Node.js 环境",
    ".vscode": "VS Code 扩展",
    ".npm": "npm",
    ".codex": "Codex",
    ".m2": "Maven",
    ".gradle": "Gradle",
]
let aliases = [
    "Chrome": ["Google Chrome", "Google Chrome Canary"],
    "Edge": ["Microsoft Edge"],
    "语雀": ["语雀", "yuque-desktop", "Yuque"],
    "网易云音乐": ["NeteaseMusic", "网易云音乐"],
    "钉钉": ["DingTalk", "钉钉"],
    "VS Code": ["Visual Studio Code", "Code", "Electron"],
    "飞书": ["Lark", "Feishu", "飞书", "LarkShell"],
    "Codex": ["Codex", "ChatGPT", "codex"],
    "Homebrew": ["brew"],
    "pip": ["pip", "pip3", "uv"],
    "Steam": ["Steam", "steam_osx", "steamwebhelper"],
    "OpenClaw": ["openclaw", "OpenClaw"],
    "QQ": ["QQ", "QQNT"],
]
let cacheRules = [
    (".npm/_cacache", "npm 下载缓存", "再次安装依赖时会重新下载。", "npm"),
    (".npm/_npx", "npx 临时工具", "下次调用可能需要重新下载。", "npx"),
    ("Library/Application Support/Code/CachedExtensionVSIXs", "VS Code 扩展安装包", "保留已安装的扩展与配置。", "VS Code"),
    ("Library/Application Support/Code/Cache", "VS Code 网页缓存", "重开后会按需重新生成。", "VS Code"),
    ("Library/Application Support/Qoder/SharedClientCache/index", "Qoder 代码索引", "首次打开项目需重新索引。", "Qoder"),
    ("Library/Application Support/Qoder/CachedData", "Qoder 编译缓存", "首次启动可能稍慢。", "Qoder"),
    ("Library/Caches/com.google.GeminiMacOS/ZeroStateTakeoverImageCache", "Gemini 图片缓存", "仅限图片，保留应用更新包、日志和用户数据。", "Gemini"),
    ("Library/Caches/com.netease.163music/WebKit/NetworkCache", "网易云音乐网页缓存", "仅限网页请求，不含下载和离线音乐。", "网易云音乐"),
    ("Library/Caches/com.alibaba.DingTalkMac/WebKit/NetworkCache", "钉钉网页缓存", "仅限网页请求，保留消息和离线数据。", "钉钉"),
    ("Library/Application Support/Code/CachedData", "VS Code 编译缓存", "下次启动会重新编译，保留扩展和配置。", "VS Code"),
    ("Library/Caches/pip", "pip 下载缓存", "下次安装 Python 包时重新下载。", "pip"),
    ("Library/Caches/Homebrew/downloads", "Homebrew 下载包", "保留已安装的工具。", "Homebrew"),
    ("Library/Application Support/Codex/GraphiteDawnCache", "Codex 图形缓存", "仅图形渲染缓存，保留会话和工作区。", "Codex"),
]

func runningApps() -> Set<String> {
    guard let (out,_,rc)=try? run("/bin/ps",["-axo","comm="],timeout:6),rc==0 else {return []}
    var names=Set<String>()
    for line in String(decoding:out,as:UTF8.self).lowercased().split(separator:"\n") {
        let parts=line.split(separator:"/")
        if let last=parts.last {names.insert(String(last))}
        for part in parts where part.hasSuffix(".app") {names.insert(String(part.dropLast(4)))}
    }
    return names
}
func active(_ app:String,_ names:Set<String>)->Bool? {
    if names.isEmpty || app.isEmpty {return nil}
    if (aliases[app] ?? [app]).contains(where:{names.contains($0.lowercased())}) {return true}
    return ["pip","npm","npx","pnpm","Homebrew"].contains(app) ? nil : false
}
func overlap(_ a:String,_ b:String)->Bool {a==b || a.hasPrefix(b+"/") || b.hasPrefix(a+"/")}
func candidates(_ sizes:inout [String:Int],_ errors:inout Int)->[Obj] {
    var out=[String:Obj]()
    func add(_ path:String,_ label:String,_ note:String,_ app:String,_ kind:String="cache") {
        guard let s=valid(path), !out.keys.contains(where:{overlap($0,path)}) else {return}
        guard let (parts,issues)=try? usage(path,0) else {errors+=1;return}
        errors+=issues.count
        guard issues.isEmpty, let size=parts[path], size>=mb,valid(path)?.identity==s.identity else {return}
        sizes[path]=size
        out[path]=item(path,size,label,kind,note,app,s)
    }
    for (path,label,note,app) in cacheRules {add(home+"/"+path,label,note,app)}
    for folder in children(cache+"/pnpm") where folder.leaf.range(of:"^v[0-9]+$",options:.regularExpression) != nil {
        for sub in ["metadata","metadata-full"] {
            add(folder+"/"+sub,"pnpm 包元数据 · "+folder.leaf+"/"+sub,"联网安装时会重新获取，保留依赖仓库与项目。","pnpm")
        }
    }
    let renderer=["Cache":"网页缓存","Code Cache":"脚本缓存","GPUCache":"图形缓存"]
    for (app,root) in [("Chrome",cache+"/Google/Chrome"),("Edge",cache+"/Microsoft Edge")] {
        for d in children(root) where d.leaf.range(of:"^(Default|Profile [0-9]+|Guest Profile)$",options:.regularExpression) != nil {
            for (sub,cn) in renderer {add(d+"/"+sub,app+" "+cn+" · "+d.leaf,"仅限渲染缓存，保留书签、密码和登录数据。",app)}
        }
    }
    for (app,root) in [("Steam",support+"/Steam/config/htmlcache"),("QQ",library+"/Containers/com.tencent.qq/Data/Library/Application Support/QQ"),
        ("Codex",cache+"/Codex/Default"),("Codex",support+"/Codex"),("语雀",support+"/yuque-desktop"),("钉钉",support+"/DingTalkMac"),("Qoder",support+"/Qoder")] {
        for (sub,cn) in renderer {
            let suffix=app=="Codex" ? (root.hasSuffix("/Default") ? " · 浏览器" : " · 客户端") : ""
            add(root+"/"+sub,app+" "+cn+suffix,"仅网页渲染缓存，重新打开后按需加载。",app)
        }
    }
    for (base,tag) in [(support+"/LarkShell","本地"),(library+"/Containers/com.bytedance.macos.feishu/Data/Library/Application Support/LarkShell","沙盒")] {
        for sub in ["Cache","CodeCache","GPUCache","iron/Cache"] {add(base+"/"+sub,"飞书网页缓存 · "+tag+" / "+sub,"重新访问后按需加载。","飞书")}
        for engine in ["aha","iron"] {
            for user in children(base+"/"+engine+"/users") {
                for profile in children(user) where profile.leaf.hasPrefix("profile_") {
                    add(profile+"/Service Worker/CacheStorage","飞书离线存储 · "+tag+" / "+engine,"离线页面可能不可用，先确认内容已同步。","飞书","review")
                }
            }
        }
    }
    func appVersion(_ path:String)->[String]? {
        let file=path+"/Contents/Info.plist"
        guard valid(path) != nil,valid(file,file:true) != nil,
              let meta=NSDictionary(contentsOfFile:file),
              let id=meta["CFBundleIdentifier"] as? String,let build=meta["CFBundleVersion"] as? String else {return nil}
        return [id,build]
    }
    for d in children(cache) where d.leaf.hasPrefix("com.apple.SwiftUI.Drag-") {
        for p in children(d) where p.hasSuffix(".app") {
            let original="/Applications/"+p.leaf
            if let v=appVersion(original),v==appVersion(p),info(p)?.st_ino != info(original)?.st_ino {
                let app=String(p.leaf.dropLast(4))
                add(p,app+" 拖拽副本","版本与已安装应用一致，需确认未从此处运行。",app,"review")
            }
        }
    }
    let ext=home+"/.vscode/extensions"
    if let obsolete=loadJSON(ext+"/.obsolete") as? [String:Bool] {
        var current=Set<String>(),complete=true
        let profiles=children(support+"/Code/User/profiles").filter{info($0)?.directory==true}
        for folder in [ext]+profiles {
            guard let records=loadJSON(folder+"/extensions.json") as? [Obj] else {complete=false;break}
            for x in records {
                guard let key=x["relativeLocation"] as? String ?? ((x["location"] as? Obj)?["path"] as? String)?.leaf else {complete=false;break}
                current.insert(key)
            }
        }
        if complete {
            for p in children(ext) where obsolete[p.leaf]==true && !current.contains(p.leaf) {
                add(p,"旧扩展 · "+p.leaf,"VS Code 已标记废弃，执行前再次核对所有配置。","VS Code","review")
            }
        }
    }
    for node in children(home+"/.nvm/versions/node") {
        let root=node+"/lib/node_modules",live=root+"/openclaw"
        guard valid(live) != nil, (node+"/bin/openclaw").url.resolvingSymlinksInPath().path.parent==live,
              let a=loadJSON(live+"/package.json") as? Obj,a["name"] as? String=="openclaw",let current=a["version"] as? String else {continue}
        for p in children(root) where p.leaf.hasPrefix(".openclaw-") {
            if valid(p) != nil,let b=loadJSON(p+"/package.json") as? Obj,b["name"] as? String=="openclaw",
               let old=b["version"] as? String,old != current {
                add(p,"OpenClaw 旁存版本 "+old,"命令指向另一版本，仍需核对网关与进程。","OpenClaw","review")
            }
        }
    }
    return out.values.sorted(by:largest)
}
