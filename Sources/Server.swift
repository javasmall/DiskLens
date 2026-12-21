import Foundation
import Darwin

let assets: [String:String] = ["index.html":"text/html; charset=utf-8","style.css":"text/css; charset=utf-8","app.js":"text/javascript; charset=utf-8","demo.mp4":"video/mp4"]
let sessionFile="session-"+version+".json"
let jsonType="application/json; charset=utf-8"

final class Inventory {
    private let lock=NSLock()
    private var status:Obj=["version":0,"stage":"准备扫描","busy":false,"warning":"","error":"","service":"mac-storage-review","build":version]
    private var report=Data("null".utf8), brief=Data("null".utf8)
    private var lastAccess=ProcessInfo.processInfo.systemUptime
    func expired()->Bool {
        lock.lock();defer {lock.unlock()}
        return status["busy"] as? Bool == false && ProcessInfo.processInfo.systemUptime-lastAccess>7200
    }
    func response(_ route:String) -> Data {
        lock.lock();defer {lock.unlock()}
        lastAccess=ProcessInfo.processInfo.systemUptime
        if route=="report" {return report}
        if route=="summary" {return brief}
        return (try? encode(status)) ?? Data("{}".utf8)
    }
    @discardableResult func start(_ mode:ScanMode) -> Bool {
        lock.lock();defer {lock.unlock()}
        if status["busy"] as? Bool == true {return false}
        status["mode"]=mode.rawValue
        status["busy"]=true; status["stage"]="准备扫描";status["error"]="";status["warning"]=""
        DispatchQueue.global(qos:.utility).async {self.worker(mode)}
        return true
    }
    private func worker(_ mode:ScanMode) {
        let baseline=mode.baseline
        do {
            let old=loadJSON(stateDir+"/"+baseline) as? Obj
            let (r,history)=try scan(mode:mode,prior:old) {text in
                self.lock.lock();self.status["stage"]=text;self.lock.unlock()
            }
            let full=try encode(r),small=try encode(summary(r))
            var warning=""
            if r["homeVisible"] as? Bool == false {
                warning="未能在启动盘上统计主目录，仅展示可读取的卷信息。已暂停个人清理建议。"
            } else {
                do {try writePrivate(encode(history),baseline)}
                catch {warning="本次未能保存对比基线"}
            }
            lock.lock()
            report=full;brief=small
            status["stage"]="扫描完成"
            status["version"]=(status["version"] as? Int ?? 0)+1
            status["warning"]=warning
        }catch {
            lock.lock()
            status["error"]=(error as? Failure)?.description ?? "扫描失败，请检查本机磁盘访问权限后重试。"
            status["stage"]="扫描失败"
        }
        status["busy"]=false
        lock.unlock()
    }
}

struct Response {
    let code:Int
    let body:Data
    let type:String
    let headers:String
    init(_ code:Int,_ body:Data=Data(),_ type:String=jsonType,_ headers:String=""){
        self.code=code;self.body=body;self.type=type;self.headers=headers
    }
    func send(_ fd:Int32, head:Bool=false) {
        let reason=[200:"OK",202:"Accepted",206:"Partial Content",400:"Bad Request",403:"Forbidden",404:"Not Found",409:"Conflict",416:"Range Not Satisfiable"][code] ?? "Error"
        let security="Cache-Control: no-store\r\nReferrer-Policy: no-referrer\r\nCross-Origin-Resource-Policy: same-origin\r\nX-Content-Type-Options: nosniff\r\nContent-Security-Policy: default-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; frame-ancestors 'none'; object-src 'none'; form-action 'none'; base-uri 'none'\r\n"
        let first="HTTP/1.1 \(code) \(reason)\r\nConnection: close\r\nContent-Type: \(type)\r\nContent-Length: \(body.count)\r\n"+headers+security+"\r\n"
        for data in head ? [Data(first.utf8)] : [Data(first.utf8),body] {
            data.withUnsafeBytes {buf in
                var offset=0
                while offset<buf.count {
                    let n=Darwin.send(fd,buf.baseAddress!.advanced(by:offset),buf.count-offset,0)
                    if n<=0 {return}
                    offset+=n
                }
            }
        }
    }
}

func videoResponse(_ data:Data,_ range:String?)->Response {
    let extra="Accept-Ranges: bytes\r\n"
    guard let range=range else {return Response(200,data,"video/mp4",extra)}
    guard range.hasPrefix("bytes=") else {return Response(416)}
    let parts=range.dropFirst(6).split(separator:"-",omittingEmptySubsequences:false)
    guard parts.count==2,let start=Int(parts[0]),start>=0,start<data.count,
          let end=parts[1].isEmpty ? data.count-1 : Int(parts[1]),end>=start else {return Response(416)}
    let last=min(end,data.count-1)
    return Response(206,data.subdata(in:start..<(last+1)),"video/mp4",extra+"Content-Range: bytes \(start)-\(last)/\(data.count)\r\n")
}

// One bounded request per connection. No path mapping outside the fixed resource table.
final class Server {
    let inventory=Inventory()
    let prefix="/"+UUID().uuidString.lowercased()+"/"
    var host=""
    var files=[String:Data]()
    func respond(_ request:String)->Response {
        var lines=request.components(separatedBy:"\r\n")
        let first=lines.removeFirst().split(separator:" ")
        guard first.count==3,first[1].hasPrefix(prefix) else {return Response(404)}
        var fields=[String:String]()
        for line in lines where !line.isEmpty {
            guard let i=line.firstIndex(of:":") else {return Response(400)}
            let key=line[..<i].lowercased()
            guard fields[key]==nil else {return Response(400)}
            fields[key]=line[line.index(after:i)...].trimmingCharacters(in:.whitespaces)
        }
        let route=String(first[1].dropFirst(prefix.count)),origin="http://"+host
        let navigate=first[0]=="GET" && route=="" && fields["sec-fetch-mode"]=="navigate"
        guard fields["host"]==host, (fields["origin"] ?? origin)==origin,
              navigate || ["none","same-origin"].contains(fields["sec-fetch-site"] ?? "none") else {return Response(403)}
        if first[0]=="POST" {
            guard route=="scan", fields["origin"]==origin,fields["x-storage-scan"]=="1" else {return Response(403)}
            guard let mode=ScanMode(rawValue:fields["x-scan-mode"] ?? "normal") else {return Response(400)}
            guard inventory.start(mode) else {return Response(409)}
            return Response(202,Data("{}".utf8))
        }
        guard first[0]=="GET" || first[0]=="HEAD" else {return Response(403)}
        if ["report","status","summary"].contains(route) {return Response(200,inventory.response(route))}
        let name=route.isEmpty ? "index.html":route
        guard let type=assets[name],let data=files[name] else {return Response(404)}
        if name=="demo.mp4" {return videoResponse(data,fields["range"])}
        return Response(200,data,type)
    }
    func serveClient(_ fd:Int32) {
        defer {close(fd)}
        var timeout=timeval(tv_sec:5,tv_usec:0)
        for key in [SO_RCVTIMEO,SO_SNDTIMEO] {_=setsockopt(fd,SOL_SOCKET,key,&timeout,socklen_t(MemoryLayout<timeval>.size))}
        var data=Data(),buffer=[UInt8](repeating:0,count:4096)
        while data.count<16384 {
            let n=recv(fd,&buffer,4096,0)
            guard n>0 else {return}
            data.append(contentsOf:buffer.prefix(n))
            if let end=data.range(of:Data([13,10,13,10])) {
                let request=String(decoding:data[..<end.lowerBound],as:UTF8.self)
                respond(request).send(fd,head:request.hasPrefix("HEAD "))
                return
            }
        }
        Response(400).send(fd)
    }
    func serve(_ mode:ScanMode) throws {
        let lock=open(stateDir+"/server-"+version+".lock",O_CREAT|O_EXLOCK|O_NONBLOCK|O_NOFOLLOW|O_CLOEXEC|O_RDWR,0o600)
        guard lock>=0 else {return}
        defer {close(lock)}
        guard let root=Bundle.main.resourceURL else {throw Failure("缺少应用资源。")}
        for key in assets.keys {files[key]=try Data(contentsOf:root.appendingPathComponent("Web/"+key))}
        signal(SIGPIPE,SIG_IGN)
        let fd=socket(AF_INET,SOCK_STREAM,0)
        guard fd>=0 else {throw Failure("本机网络不可用。")}
        defer {close(fd)}
        _=fcntl(fd,F_SETFD,FD_CLOEXEC)
        var addr=sockaddr_in()
        addr.sin_len=UInt8(MemoryLayout<sockaddr_in>.size)
        addr.sin_family=sa_family_t(AF_INET)
        addr.sin_addr.s_addr=inet_addr("127.0.0.1")
        var len=socklen_t(addr.sin_len)
        let ready=withUnsafeMutablePointer(to:&addr) {ptr in
            ptr.withMemoryRebound(to:sockaddr.self,capacity:1) {a in
                Darwin.bind(fd,a,len)==0 && listen(fd,16)==0 && getsockname(fd,a,&len)==0
            }
        }
        guard ready else {throw Failure("无法监听本机回环地址。")}
        host="127.0.0.1:"+String(UInt16(bigEndian:addr.sin_port))
        inventory.start(mode)
        try writePrivate(encode(["host":host,"prefix":prefix,"pid":Int(getpid())] as Obj),sessionFile)
        let slots=DispatchSemaphore(value:16)
        var event=pollfd(fd:fd,events:Int16(POLLIN),revents:0)
        while !inventory.expired() {
            guard poll(&event,1,3000)>0 else {continue}
            let client=accept(fd,nil,nil)
            guard client>=0 else {continue}
            _=fcntl(client,F_SETFD,FD_CLOEXEC)
            if slots.wait(timeout:.now()) != .success {close(client);continue}
            DispatchQueue.global().async { self.serveClient(client);slots.signal() }
        }
        try? fm.removeItem(atPath:stateDir+"/"+sessionFile)
    }
}
