import AppKit
import Foundation

let root = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let output = root.appendingPathComponent("cartes-de-visite", isDirectory: true)
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
let width = 1004, height = 650
let scale = CGFloat(width) / 850
func color(_ hex: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 255)/255, green: CGFloat((hex >> 8) & 255)/255, blue: CGFloat(hex & 255)/255, alpha: 1)
}
let red = color(0xcd282b), ink = color(0x191a1d)
func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ fill: NSColor) {
    fill.setFill(); NSBezierPath(rect: NSRect(x:x,y:y,width:w,height:h)).fill()
}
func text(_ value: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ fill: NSColor, _ bold: Bool = false, fontName: String? = nil) {
    let font = NSFont(name: fontName ?? (bold ? "Arial-BoldMT" : "ArialMT"), size:size) ?? NSFont.systemFont(ofSize:size,weight:bold ? .bold : .regular)
    let style = NSMutableParagraphStyle(); style.lineBreakMode = .byClipping
    let string = NSAttributedString(string:value, attributes:[.font:font,.foregroundColor:fill,.paragraphStyle:style])
    string.draw(at:NSPoint(x:x,y:y))
}
let signature = NSImage(contentsOf: root.appendingPathComponent("logo-egip-georama.png"))!
func logo(){
 signature.draw(in:NSRect(x:44,y:32,width:265,height:265.0*718/1600), from:.zero, operation:.sourceOver, fraction:1, respectFlipped:true, hints:[.interpolation:NSImageInterpolation.high])
}
let people = [("Gérard BERING","PDG","gerard.bering@egipsarl.fr","gerard-bering-pdg.png"),("Lenaic BERING","DIRECTEUR","lenaic.bering@egipsarl.fr","lenaic-bering-directeur.png")]
for (name, role, email, filename) in people {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:width,pixelsHigh:height,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
    let context = NSGraphicsContext(bitmapImageRep:bitmap)!
    NSGraphicsContext.saveGraphicsState()
    context.cgContext.translateBy(x:0,y:CGFloat(height))
    context.cgContext.scaleBy(x:scale,y:-scale)
    NSGraphicsContext.current=NSGraphicsContext(cgContext:context.cgContext,flipped:true)
    context.cgContext.setShouldAntialias(true)
    rect(0,0,850,CGFloat(height)/scale,.white)
    if let watermark = NSImage(contentsOf:root.appendingPathComponent("building-watermark-v2.png")) {
        watermark.draw(in:NSRect(x:0,y:0,width:850,height:850*793.0/1983),from:.zero,operation:.sourceOver,fraction:0.16,respectFlipped:true,hints:nil)
    }
    rect(0,0,850,5,red)
    
    logo()
    text("EUROPÉENNE GARDIENNAGE",381,61,19,ink,true)
    text("& INTERVENTION PRIVÉE",381,91,19,ink,true)
    text(name,54,202,45,ink,true)
    text(role,57,264,22,red,true)
    rect(57,316,52,3,red)
    text("La sécurité avant tout.",57,338,24,ink,true)
    rect(0,400,850,151,ink)
    rect(0,400,8,151,red)
    text("01 69 00 58 57",56,418,28,.white,true)
    text(email,56,461,25,.white)
    text("112 avenue de Paris",470,421,24,.white)
    text("94300 Vincennes",470,460,24,.white)
    text("ASTREINTE 24H/24  ·  06 65 07 07 90",56,508,19,color(0xdddddd),true)
    NSGraphicsContext.restoreGraphicsState()
    bitmap.size=NSSize(width:CGFloat(width)*72/300,height:CGFloat(height)*72/300)
    let data=bitmap.representation(using:.png,properties:[:])!
    try data.write(to:output.appendingPathComponent(filename))
    print("\(filename) — \(width) × \(height) px — 300 dpi")
}
