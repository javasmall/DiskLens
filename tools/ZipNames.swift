// ditto may store UTF-8 names without the ZIP language flag. Mark both headers
// for the small, single-disk, non-ZIP64 archives built by package.sh.
import Foundation

for path in CommandLine.arguments.dropFirst() {
    let url=URL(fileURLWithPath:path)
    var data=try Data(contentsOf:url)
    func u16(_ offset:Int)->Int {Int(data[offset]) + 256*Int(data[offset+1])}
    func u32(_ offset:Int)->Int {u16(offset) + 65536*u16(offset+2)}
    let end=data.count-22
    precondition(end>=0 && u32(end)==0x06054b50 && u16(end+20)==0)
    var entry=u32(end+16)
    for _ in 0..<u16(end+10) {
        precondition(u32(entry)==0x02014b50)
        let local=u32(entry+42), size=u16(entry+28)
        precondition(u32(local)==0x04034b50)
        let name=data[entry+46..<entry+46+size]
        precondition(String(data:name,encoding:.utf8) != nil)
        if name.contains(where:{$0>=128}) {
            data[entry+9] |= 8
            data[local+7] |= 8
        }
        entry += 46+size+u16(entry+30)+u16(entry+32)
    }
    precondition(entry==end)
    try data.write(to:url,options:.atomic)
}
