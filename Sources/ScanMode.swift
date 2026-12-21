import Foundation
import Darwin

enum ScanMode:String, CaseIterable {
    case normal, deep, enhanced

    var baseline:String {
        self == .normal ? "baseline.json" : "baseline-" + rawValue + ".json"
    }
    static func request(_ args:[String]) throws -> ScanMode? {
        var selected:ScanMode?
        var rest=args[...]
        while let flag=rest.popFirst() {
            if flag=="--refresh" {continue}
            guard flag=="--mode",selected==nil,let name=rest.popFirst(),let mode=ScanMode(rawValue:name) else {
                throw Failure("请使用 --mode normal、deep 或 enhanced。")
            }
            selected=mode
        }
        return selected ?? (args.contains("--refresh") ? .normal : nil)
    }
}

// Probe directory access without listing entries or reading private files.
// There is no public API for querying the Full Disk Access switch.
let privacyPaths = ["/Mail","/Messages","/Safari"].map {library+$0}
let privacyHelp = "未能确认受保护目录可读。请在「系统设置 → 隐私与安全性 → 完全磁盘访问权限」检查 DiskLens 或启动它的终端/助手，重新启动相关程序后再试。也可改用普通或深度扫描。"

func checkPrivacyAccess(_ paths:[String] = privacyPaths) throws {
    var readable=false
    for path in paths {
        guard let dir=opendir(path) else {
            if errno == ENOENT {continue}
            throw Failure(privacyHelp)
        }
        closedir(dir)
        readable=true
    }
    if !readable {throw Failure(privacyHelp)}
}

// Only a fixed system command runs as administrator. No request, pathname,
// environment variable or filename is interpolated into the shell program.
// Keep diagnostics separate from du's buffered output. Base64 preserves raw
// bytes across AppleScript's text conversion without privileged temp files.
let adminCommand = #"""
{ warnings=$(LC_ALL=C /usr/bin/du -x -k -d 4 /System/Volumes/Data/private /System/Volumes/Data/Library /System/Volumes/Data/System /System/Volumes/Data/.fseventsd 2>&1 >&3); rc=$?; /usr/bin/printf '\000%s\000%s' "$rc" "$warnings"; } 3>&1 | /usr/bin/base64
"""#
let adminScript = """
on run argv
    with timeout of 600 seconds
        return do shell script (item 1 of argv) with administrator privileges with prompt "DiskLens 只读统计系统目录大小。网页服务和清理清单不会获得管理员权限。"
    end timeout
end run
"""

func decodeAdminUsage(_ output:Data,_ error:Data,_ code:Int32) throws -> (Data,Data,Int32) {
    guard code == 0 else {
        if String(decoding:error,as:UTF8.self).contains("(-128)") {throw Failure("已取消管理员授权。可以改用普通扫描。")}
        throw Failure("管理员授权或统计失败。请在本机重试，或选择普通扫描。")
    }
    guard let bytes=Data(base64Encoded:output,options:.ignoreUnknownCharacters) else {throw Failure("管理员统计返回无效数据。")}
    let fields=bytes.split(separator:0,maxSplits:2,omittingEmptySubsequences:false)
    guard fields.count==3, let rc=Int32(String(decoding:fields[1],as:UTF8.self)), rc==0 || rc==1,
          rc==0 || !fields[2].isEmpty else {throw Failure("管理员统计没有正常完成，请重试。")}
    return (Data(fields[0]),Data(fields[2]),rc)
}

func adminUsage() throws -> (Data,Data,Int32) {
    let (out,err,rc)=try run("/usr/bin/osascript",["-e",adminScript,adminCommand],timeout:630)
    return try decodeAdminUsage(out,err,rc)
}

typealias UsageResult = ([String:Int],[String])

// An administrator process can have less access to the user's private data
// than the calling app. Keep the original scan and substitute whole disjoint
// system subtrees only when they improve coverage. Never add a subtree twice.
func combineUsage(_ standard:UsageResult,_ elevated:UsageResult) throws -> UsageResult {
    var (sizes,warnings)=standard
    guard var total=sizes[dataRoot] else {throw Failure("无法统计数据卷。")}
    var measured=false
    for leaf in ["/private","/Library","/System","/.fseventsd"] {
        let root=dataRoot+leaf
        guard let bytes=elevated.0[root] else {continue}
        measured=true
        let previous=sizes[root] ?? 0
        guard bytes>=previous else {continue}
        func inside(_ path:String)->Bool {path==root || path.hasPrefix(root+"/")}
        func about(_ line:String)->Bool {line.hasPrefix("du: "+root+"/") || line.hasPrefix("du: "+root+": ")}
        let delta=bytes-previous
        guard delta<=Int.max-total else {throw Failure("系统目录合计超出范围。")}
        total+=delta
        sizes=sizes.filter{!inside($0.key)}
        sizes.merge(elevated.0.filter{inside($0.key)}) {_,new in new}
        warnings.removeAll(where:about)
        warnings+=elevated.1.filter(about)
    }
    guard measured else {throw Failure("未能获得系统目录统计。请改用普通扫描。")}
    sizes[dataRoot]=total
    return (sizes,warnings)
}

func volumeUsage(_ mode:ScanMode, probe:() throws -> Void = {try checkPrivacyAccess()},
                 admin:() throws -> (Data,Data,Int32) = adminUsage,
                 standard:() throws -> UsageResult = {try usage(dataRoot,5)},
                 progress:(String)->Void) throws -> UsageResult {
    if mode == .normal {
        progress("正在统计用户目录、应用与系统资源")
        return try standard()
    }
    if mode == .enhanced {
        progress("正在检查受保护目录访问权限")
        try probe()
    }
    progress("请在 macOS 弹窗授权，授权后将统计系统目录")
    let (out,err,rc)=try admin()
    let system=parseUsage(dataRoot,out,err,rc)
    progress("正在以当前用户权限统计个人目录并核对系统占用")
    let result=try combineUsage(standard(),system)
    if mode == .enhanced && result.1.contains(where:{ line in
        privacyPaths.contains { line.hasPrefix("du: "+dataRoot+$0+": ") }
    }) {throw Failure(privacyHelp)}
    return result
}
