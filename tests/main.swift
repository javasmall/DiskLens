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

let reuse=try ScanMode.request([])
let refresh=try ScanMode.request(["--refresh"])
expect(reuse==nil && refresh == .normal,"default reuse and normal refresh")
for mode in ScanMode.allCases {
    let parsed=try ScanMode.request(["--mode",mode.rawValue])
    expect(parsed==mode,"explicit mode")
}
for bad in [["--mode"],["--mode","sudo"],["--mode","normal","--mode","deep"],["--mode","deep","/tmp"]] {
    do {_=try ScanMode.request(bad);expect(false,"reject invalid options")} catch is Failure {}
}
let scanHeaders="Origin: http://127.0.0.1:12345\r\nX-Storage-Scan: 1\r\n"
expect(request("scan",method:"POST",extra:scanHeaders+"X-Scan-Mode: root").code==400,"reject unknown mode")
expect(request("scan",method:"POST",extra:scanHeaders+"X-Scan-Mode: deep\r\nX-Scan-Mode: normal").code==400,"no ambiguous mode")
expect(request("scan",method:"POST",extra:"X-Storage-Scan: 1\r\nX-Scan-Mode: enhanced").code==403,"admin requires origin")
expect(Set(ScanMode.allCases.map{$0.baseline}).count==3 && ScanMode.normal.baseline=="baseline.json","independent baselines")
let adminBytes=Data(("10\t"+dataRoot+"/private\n\0"+"1\0du: "+dataRoot+"/private/test: Permission denied").utf8)
let ordinary:UsageResult=([dataRoot:20000,dataRoot+"/Users":18000,dataRoot+"/private":2000],["du: "+dataRoot+"/private/old: Permission denied"])
let sample=try decodeAdminUsage(adminBytes.base64EncodedData(),Data(),0)
let deep=try volumeUsage(.deep,probe:{throw Failure("unexpected probe")},admin:{sample},standard:{ordinary}) {_ in}
expect(deep.0[dataRoot]==28240 && deep.0[dataRoot+"/Users"]==18000 && deep.1.count==1 && deep.1[0].contains("/test:"),"partial administrator data")
let less=try combineUsage(ordinary,([dataRoot+"/private":10,dataRoot+"/Users":5000],[]))
expect(less.0==ordinary.0 && less.1==ordinary.1,"do not replace better user coverage")
let normal=try volumeUsage(.normal,probe:{throw Failure("unexpected probe")},admin:{throw Failure("unexpected admin")},standard:{ordinary}) {_ in}
expect(normal.0==ordinary.0,"normal scan stays unprivileged")
var didCheck=false
let enhanced=try volumeUsage(.enhanced,probe:{didCheck=true},admin:{sample},standard:{ordinary}) {_ in}
expect(didCheck && enhanced.0==deep.0,"enhanced probe and scan")
var prompted=false
let noAccess=try? volumeUsage(.enhanced,probe:{throw Failure(privacyHelp)},admin:{prompted=true;return sample}) {_ in}
expect(noAccess==nil && !prompted,"missing permission stops before admin prompt")
let denied=Data(("du: "+dataRoot+privacyPaths[0]+": Operation not permitted").utf8)
expect((try? volumeUsage(.enhanced,probe:{},admin:{sample},standard:{(ordinary.0,[String(decoding:denied,as:UTF8.self)])}) {_ in})==nil,"reject denied protected roots")
expect((try? decodeAdminUsage(Data("invalid".utf8),Data(),0))==nil,"bad administrator response")
do {
    _=try decodeAdminUsage(Data(),Data("User canceled. (-128)".utf8),1)
    expect(false,"canceled")
} catch let error as Failure {expect(error.description.contains("取消"),"cancellation message")}
try checkPrivacyAccess([tmp.path])
expect((try? checkPrivacyAccess([tmp.path+"/missing"]))==nil,"missing probes never mean full access")
let (_,_,compiled)=try run("/usr/bin/osascript",["-e","return 1","-e",adminScript.replacingOccurrences(of:"on run argv",with:"on checkSyntax(argv)").replacingOccurrences(of:"end run",with:"end checkSyntax")])
expect(compiled==0,"compile AppleScript without authorizing")
print("DiskLens tests passed")
