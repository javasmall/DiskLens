import AppKit
import Foundation
import Darwin

struct Session {
    let origin:String
    let base:String
    init?() {
        guard let obj=loadJSON(stateDir+"/"+sessionFile) as? Obj,
              let host=obj["host"] as? String,let prefix=obj["prefix"] as? String,
              let pid=obj["pid"] as? Int32,pid>1,kill(pid,0)==0,
              host.hasPrefix("127.0.0.1:"),let port=UInt16(host.dropFirst(10)),port>0,
              prefix.count==38,prefix.first=="/",prefix.last=="/",
              UUID(uuidString:String(prefix.dropFirst().dropLast())) != nil else {return nil}
        origin="http://"+host
        base=origin+prefix
    }
    func read(_ endpoint:String)->Obj? {
        guard let url=URL(string:base+endpoint) else {return nil}
        let config=URLSessionConfiguration.ephemeral
        config.connectionProxyDictionary=[:]
        config.timeoutIntervalForResource=3
        let client=URLSession(configuration:config)
        var req=URLRequest(url:url)
        if endpoint=="scan" {
            req.httpMethod="POST"
            req.setValue(origin,forHTTPHeaderField:"Origin")
            req.setValue("1",forHTTPHeaderField:"X-Storage-Scan")
        }
        final class Reply {var value:Obj?}
        let reply=Reply(),done=DispatchSemaphore(value:0)
        client.dataTask(with:req) {data,response,_ in
            defer {done.signal()}
            if let data=data,let http=response as? HTTPURLResponse,(200...299).contains(http.statusCode) {
                reply.value=try? JSONSerialization.jsonObject(with:data) as? Obj
            }
        }.resume()
        done.wait()
        client.finishTasksAndInvalidate()
        return reply.value
    }
    var available:Bool {
        guard let status=read("status") else {return false}
        return status["service"] as? String=="mac-storage-review" && status["build"] as? String==version
    }
}
func launch(_ refresh:Bool) throws -> Session {
    if let current=Session(),current.available {
        if refresh && current.read("scan")==nil {throw Failure("无法刷新，请重新打开 DiskLens。")}
        return current
    }
    let process=Process()
    process.executableURL=Bundle.main.executableURL
    process.arguments=["--serve"]
    process.currentDirectoryURL=home.url
    process.standardInput=FileHandle.nullDevice
    process.standardOutput=FileHandle.nullDevice
    process.standardError=FileHandle.nullDevice
    try process.run()
    for _ in 0..<120 {
        usleep(100_000)
        if let s=Session(),s.available {return s}
    }
    throw Failure("服务启动失败，请检查应用资源及当前用户的缓存目录权限。")
}
func printJSON(_ obj:Obj) throws {print(String(decoding:try encode(obj),as:UTF8.self))}
func main() throws {
    let args=Array(CommandLine.arguments.dropFirst())
    let mode=args.first ?? "--open"
    if mode=="--version" {print("DiskLens "+version);return}
    if mode=="--capacity" {try printJSON(capacity());return}
    if mode=="--check" {try check(args.dropFirst().first);return}
    if mode=="--help" {
        print("DiskLens [--open | --start] [--refresh] | --status | --summary | --capacity | --check [file|-] | --version")
        return
    }
    try fm.createDirectory(atPath:stateDir,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
    guard let directory=info(stateDir),directory.directory,directory.st_uid==getuid(),directory.st_mode & 0o022==0 else {
        throw Failure("缓存目录不安全，无法启动本地服务。")
    }
    if mode=="--serve" {try Server().serve();return}
    if mode=="--summary" || mode=="--status" {
        guard let session=Session(),let state=session.read("status") else {throw Failure("请先启动 DiskLens。")}
        if mode=="--status" {try printJSON(state);return}
        guard state["busy"] as? Bool==false,state["error"] as? String=="",let result=session.read("summary") else {
            try printJSON(state);exit(3)
        }
        try printJSON(result)
        return
    }
    guard mode=="--open" || mode=="--start" || mode.hasPrefix("-psn_") else {throw Failure("不支持此参数。使用 --help 查看可用命令。")}
    let service=try launch(args.contains("--refresh"))
    print(service.base)
    if mode != "--start" {
        guard let url=URL(string:service.base),NSWorkspace.shared.open(url) else {throw Failure("浏览器未能打开，请在本机访问打印的网址。")}
    }
}

do {try main()} catch {
    let message=(error as? Failure)?.description ?? error.localizedDescription
    fputs(message+"\n",stderr)
    if CommandLine.arguments.count==1 {
        let alert=NSAlert()
        alert.messageText="DiskLens 无法打开"
        alert.informativeText=message
        NSApplication.shared.activate(ignoringOtherApps:true)
        alert.runModal()
    }
    exit(1)
}
