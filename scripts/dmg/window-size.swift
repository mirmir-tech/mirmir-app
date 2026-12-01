// Prints the window size Finder stored in a folder's .DS_Store, as
// "<width>x<height>", or nothing when it stored none.
//
//   swift scripts/dmg/window-size.swift <volume>/.DS_Store
//
// Finder keeps a folder's window settings in its "bwsp" record: a binary
// property list whose WindowBounds is "{{x, y}, {width, height}}".
// scripts/release.sh reads it back because Finder can store another size
// than the one AppleScript set.
import Foundation

let arguments = CommandLine.arguments
guard arguments.count == 2, let data = FileManager.default.contents(atPath: arguments[1]) else {
    FileHandle.standardError.write(Data("usage: window-size.swift <.DS_Store>\n".utf8))
    exit(2)
}
let bytes = [UInt8](data)
let marker = Array("bwspblob".utf8)
guard let start = bytes.indices.dropLast(marker.count + 4).first(where: { Array(bytes[$0..<$0 + marker.count]) == marker }) else {
    exit(0)
}
let lengthAt = start + marker.count
let length = bytes[lengthAt..<lengthAt + 4].reduce(0) { $0 << 8 | Int($1) }
let plistAt = lengthAt + 4
guard plistAt + length <= bytes.count,
      let settings = try? PropertyListSerialization.propertyList(from: Data(bytes[plistAt..<plistAt + length]), format: nil) as? [String: Any],
      let bounds = settings["WindowBounds"] as? String
else { exit(0) }
let size = NSRectFromString(bounds).size
print("\(Int(size.width))x\(Int(size.height))")
