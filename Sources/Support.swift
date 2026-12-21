import Foundation
import CryptoKit
import Darwin

typealias Obj = [String:Any]
let fm = FileManager.default
let home = fm.homeDirectoryForCurrentUser.path
let dataRoot = "/System/Volumes/Data"
let library = home + "/Library", support = library + "/Application Support", cache = library + "/Caches"
let stateDir = cache + "/mac-storage-review"
let mb = 1_000_000
let personalFolders = ["Downloads","Desktop","Documents","Movies","Pictures","PycharmProjects","vue_project"]
let version = "1.1.0"

struct Failure: Error, CustomStringConvertible {
    let description: String
    init(_ msg:String) {description=msg}
}
extension String {
    var parent:String { (self as NSString).deletingLastPathComponent }
    var leaf:String { (self as NSString).lastPathComponent }
    var url:URL { URL(fileURLWithPath:self) }
    var clean:Bool { hasPrefix("/") && !(self as NSString).pathComponents.contains("..") &&
        !(self as NSString).pathComponents.contains(".") && !contains("//") && !hasSuffix("/") &&
        rangeOfCharacter(from:.controlCharacters)==nil }
    var digest:String { SHA256.hash(data: Data(utf8)).map {String(format:"%02x",$0)}.joined() }
}
func encode(_ value:Any) throws -> Data { try JSONSerialization.data(withJSONObject:value,options:[.withoutEscapingSlashes]) }
func loadJSON(_ path:String) -> Any? {
    guard let info = info(path), info.regular, info.st_size < 32_000_000,
          let bytes=try? Data(contentsOf:path.url) else {return nil}
    return try? JSONSerialization.jsonObject(with:bytes)
}
func info(_ path:String) -> stat? {
    var s=stat()
    guard path.clean, lstat(path,&s)==0 else {return nil}
    return s
}
extension stat {
    var regular:Bool { st_mode & S_IFMT == S_IFREG }
    var directory:Bool { st_mode & S_IFMT == S_IFDIR }
    var local:Bool { st_flags & 0x40000000 == 0 }
    var identity:[String] { [String(st_dev),String(st_ino),String(st_mtimespec.tv_sec*1_000_000_000 + st_mtimespec.tv_nsec)] }
}
func valid(_ path:String, file:Bool=false) -> stat? {
    guard let s=info(path), s.st_dev==info(home)?.st_dev, s.local,
          file ? (s.regular && s.st_nlink==1) : s.directory,
          let actual=realpath(path,nil) else {return nil}
    defer {free(actual)}
    guard String(cString:actual)==path, info(path.parent)?.st_dev == s.st_dev else {return nil}
    return s
}
func children(_ path:String) -> [String] {
    guard valid(path) != nil else {return []}
    return ((try? fm.contentsOfDirectory(atPath:path)) ?? []).map{path+"/"+$0}
}
func run(_ command:String,_ args:[String], timeout:Double=20) throws -> (Data,Data,Int32) {
    let p=Process(), out=Pipe(), err=Pipe()
    p.executableURL=command.url
    p.arguments=args
    p.environment=["PATH":"/usr/bin:/bin:/usr/sbin:/sbin","LC_ALL":"C","HOME":home]
    p.standardInput=FileHandle.nullDevice
    p.standardOutput=out
    p.standardError=err
    try p.run()
    let timer=DispatchWorkItem {if p.isRunning {p.terminate()}}
    DispatchQueue.global().asyncAfter(deadline:.now()+timeout,execute:timer)
    // Drain stderr concurrently so a protected directory tree cannot fill the pipe.
    let group=DispatchGroup()
    final class Buffer { var data=Data() }
    let errors=Buffer()
    group.enter()
    DispatchQueue.global().async { errors.data=err.fileHandleForReading.readDataToEndOfFile(); group.leave() }
    let result=out.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    timer.cancel()
    group.wait()
    if p.terminationReason == .uncaughtSignal {throw Failure("系统命令超时或被中断，请稍后重试。")}
    return (result,errors.data,p.terminationStatus)
}
func plist(_ args:[String]) throws -> Obj {
    let (data,_,rc)=try run("/usr/sbin/diskutil",args)
    guard rc==0,let obj=try? PropertyListSerialization.propertyList(from:data,format:nil) as? Obj
        else {throw Failure("无法读取 APFS 卷信息，请检查数据卷是否已挂载。")}
    return obj
}
func capacity() throws -> Obj {
    let details=try plist(["info","-plist",dataRoot])
    let listing=try plist(["apfs","list","-plist"])
    let roles=["System":"macOS 系统","Preboot":"预启动卷","Recovery":"恢复卷","Update":"更新卷","VM":"虚拟内存"]
    guard let id=details["DeviceIdentifier"] as? String,
          let ref=details["APFSContainerReference"] as? String,
          let group=(listing["Containers"] as? [Obj])?.first(where:{$0["ContainerReference"] as? String == ref}),
          let total=group["CapacityCeiling"] as? Int,let free=group["CapacityFree"] as? Int,
          let volumes=group["Volumes"] as? [Obj],
          let used=volumes.first(where:{$0["DeviceIdentifier"] as? String==id})?["CapacityInUse"] as? Int
          else {throw Failure("仅支持使用 APFS 数据卷的 macOS。")}
    var other=[Obj]()
    for v in volumes where v["DeviceIdentifier"] as? String != id {
        let role=(v["Roles"] as? [String])?.first ?? ""
        other.append(["name":roles[role] ?? (v["Name"] as? String ?? "其他卷"),"size":v["CapacityInUse"] as? Int ?? 0])
    }
    return ["total":total,"free":free,"data":used,"volumes":other]
}
func item(_ path:String,_ size:Int,_ name:String,_ kind:String,_ note:String,_ app:String,_ s:stat)->Obj {
    ["path":path,"size":size,"name":name,"kind":kind,"note":note,"app":app,"identity":s.identity,"modified":s.st_mtimespec.tv_sec]
}
func sum(_ rows:[Obj]) -> Int {rows.reduce(0){ $0 + ($1["size"] as? Int ?? 0) }}
func largest(_ a:Obj,_ b:Obj)->Bool {
    let x=a["size"] as? Int ?? 0, y=b["size"] as? Int ?? 0
    return x==y ? (a["path"] as? String ?? "") < (b["path"] as? String ?? "") : x>y
}
func writePrivate(_ data:Data,_ name:String) throws {
    let url=(stateDir+"/"+name).url
    try data.write(to:url,options:.atomic)
    try fm.setAttributes([.posixPermissions:0o600],ofItemAtPath:url.path)
}
