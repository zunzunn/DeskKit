import AppKit
for size in [16,32,128,256,512] {
 for scale in 1...2 {
 let n = size * scale
 let rep = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:n,pixelsHigh:n,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
 NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:rep)
 let factor = CGFloat(n)/100
 NSGraphicsContext.current!.cgContext.scaleBy(x:factor,y:factor)
 NSGradient(starting:.systemIndigo, ending:.systemCyan)!.draw(in:NSBezierPath(roundedRect:NSMakeRect(6,6,88,88),xRadius:21,yRadius:21),angle:65)
 NSColor.white.setFill()
 for (x,y) in [(26,26),(52,26),(26,52)] {
 NSBezierPath(roundedRect:NSMakeRect(CGFloat(x),CGFloat(y),22,22),xRadius:6,yRadius:6).fill()
 }
 NSBezierPath(ovalIn:NSMakeRect(52,52,22,22)).fill()
 try rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:".build/DeskKit.iconset/icon_\(size)x\(size)\(scale == 2 ? "@2x" : "").png"))
 }
}
func chunk(_ tag:String,_ payload:Data) -> Data {
 var length = UInt32(payload.count+8).bigEndian
 return Data(tag.utf8) + Data(bytes:&length,count:4) + payload
}
var data = Data()
for (tag,size) in [("icp4","16"),("icp5","32"),("icp6","32@2x"),("ic07","128"),("ic08","256"),("ic09","512"),("ic10","512@2x")] {
 let width = size.split(separator:"@")[0]
 data += chunk(tag,try Data(contentsOf:URL(fileURLWithPath:".build/DeskKit.iconset/icon_\(width)x\(size).png")))
}
try chunk("icns",data).write(to:URL(fileURLWithPath:".build/DeskKit.icns"))
