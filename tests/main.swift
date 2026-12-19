import Foundation
func expect(_ test:Bool,_ name:String) {
    if !test {fputs("FAIL "+name+"\n",stderr);exit(1)}
}
let row:Obj=["path":"/Users/Demo/A","kind":"cache","bytes":12,"identity":["1","2","3"]]
let validText=String(decoding:try encode([row]),as:UTF8.self)
let rows=try parseList(validText)
expect(rows.count==1,"valid list")
for bad in [validText+"danger","[]",validText.replacingOccurrences(of:"Demo/A",with:"Demo/../A"),
            validText.replacingOccurrences(of:"Demo/A",with:"Demo//A"),
            String(decoding:try encode([row,row]),as:UTF8.self)] {
    expect((try? parseList(bad))==nil,"unsafe selection")
}
var child=row
child["path"]="/Users/Demo/A/B"
let nested=String(decoding:try encode([row,child]),as:UTF8.self)
expect((try? parseList(nested))==nil,"overlap")
expect(active("Chrome",["google chrome"])==true,"app detection")
expect(active("pip",["other"])==nil,"unknown command state")
expect(active("Chrome",[])==nil,"no process list")
let server=Server()
server.host="127.0.0.1:12345"
func request(_ route:String,method:String="GET",extra:String="",host:String="127.0.0.1:12345")->Response {
    server.respond(method+" "+server.prefix+route+" HTTP/1.1\r\nHost: "+host+"\r\n"+extra)
}
expect(request("status").code==200,"status")
expect(request("report",host:"external.invalid").code==403,"host filter")
expect(request("report",extra:"Origin: https://external.invalid").code==403,"origin filter")
expect(request("scan",method:"POST").code==403,"no forced refresh")
expect(request("../SKILL.md").code==404,"static allowlist")
expect(request("delete",method:"POST").code==403,"no deletion")
expect(server.respond("GET /report HTTP/1.1\r\nHost: "+server.host).code==404,"session isolation")
expect(videoResponse(Data([1,2,3]),"bytes=1-2").body==Data([2,3]),"video range")
expect(videoResponse(Data([1,2,3]),"bytes=3-").code==416,"invalid range")
let tmp=fm.currentDirectoryPath.url.appendingPathComponent(".build").appendingPathComponent(UUID().uuidString)
try fm.createDirectory(at:tmp,withIntermediateDirectories:true)
defer {try? fm.removeItem(at:tmp)}
let path=tmp.appendingPathComponent("测试 副本.dmg").path
try Data([1,2,3]).write(to:path.url)
let id=info(path)!.identity
expect(installerHash(path,id,3) != nil,"local file")
try fm.createSymbolicLink(atPath:path+".link",withDestinationPath:path)
expect(installerHash(path+".link",id,3)==nil,"reject symlink")
try Data([1,2,3,4]).write(to:path.url)
expect(installerHash(path,id,3)==nil,"changed file")
print("DiskLens tests passed")
