import AppKit
let a = CommandLine.arguments
let img = NSImage(contentsOfFile: a[1])!
let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
let h = Int(a[3])!, w = rep.pixelsWide
let cg = rep.cgImage!.cropping(to: CGRect(x: 0, y: 0, width: w, height: h))!
let out = NSBitmapImageRep(cgImage: cg)
try! out.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
