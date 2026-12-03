import AppKit
import CoreText
import PDFKit
import Foundation

let root = URL(fileURLWithPath:CommandLine.arguments[1],isDirectory:true)
let out = root.appendingPathComponent("plaquette",isDirectory:true)
try FileManager.default.createDirectory(at:out,withIntermediateDirectories:true)
let W:CGFloat=595.276, H:CGFloat=841.89, M:CGFloat=42
func c(_ n:UInt32,_ a:CGFloat=1)->NSColor {NSColor(srgbRed:CGFloat((n>>16)&255)/255,green:CGFloat((n>>8)&255)/255,blue:CGFloat(n&255)/255,alpha:a)}
let red=c(0xcd282b), ink=c(0x202020), muted=c(0x585858), paper=c(0xf1f3f2)
func box(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ color:NSColor){color.setFill();NSBezierPath(rect:NSRect(x:x,y:y,width:w,height:h)).fill()}
func line(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ color:NSColor,_ weight:CGFloat=0.6){box(x,y,w,weight,color)}
func font(_ size:CGFloat,_ bold:Bool=false,_ black:Bool=false)->NSFont {NSFont(name:black ? "Arial-Black" : (bold ? "Arial-BoldMT":"ArialMT"),size:size) ?? NSFont.systemFont(ofSize:size,weight:bold ? .bold:.regular)}
@discardableResult func txt(_ s:String,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat,_ color:NSColor=ink,_ bold:Bool=false,_ width:CGFloat=520,_ height:CGFloat=200,_ spacing:CGFloat=3)->CGFloat {
 let p=NSMutableParagraphStyle();p.lineSpacing=spacing;p.lineBreakMode = .byWordWrapping
 let a=NSAttributedString(string:s,attributes:[.font:font(size,bold),.foregroundColor:color,.paragraphStyle:p])
 let bounds=a.boundingRect(with:NSSize(width:width,height:10000),options:[.usesLineFragmentOrigin,.usesFontLeading])
 if bounds.height>height+1 {fatalError("DÉBORDEMENT: \(s.prefix(50)) — \(bounds.height) / \(height)")}
 a.draw(with:NSRect(x:x,y:y,width:width,height:height),options:[.usesLineFragmentOrigin,.usesFontLeading])
 return bounds.height
}
let signature = NSImage(contentsOf: root.appendingPathComponent("logo-egip-georama.png"))!
func logo(_ x:CGFloat,_ y:CGFloat,_ scale:CGFloat=1){
 signature.draw(in:NSRect(x:x-6*scale,y:y-6*scale,width:163*scale,height:163*scale*718/1600), from:.zero, operation:.sourceOver, fraction:1, respectFlipped:true, hints:[.interpolation:NSImageInterpolation.high])
}
let pdfURL=out.appendingPathComponent("EGIP-SARL-Plaquette.pdf")
var media=CGRect(x:0,y:0,width:W,height:H)
let cg=CGContext(pdfURL as CFURL,mediaBox:&media,[kCGPDFContextTitle:"EGIP SARL — Présentation de nos services",kCGPDFContextAuthor:"EGIP SARL"] as CFDictionary)!
func page(_ draw:()->Void){
 cg.beginPDFPage(nil);cg.saveGState();cg.translateBy(x:0,y:H);cg.scaleBy(x:1,y:-1)
 NSGraphicsContext.saveGraphicsState();NSGraphicsContext.current=NSGraphicsContext(cgContext:cg,flipped:true)
 box(0,0,W,H,.white);draw()
 NSGraphicsContext.restoreGraphicsState();cg.restoreGState();cg.endPDFPage()
}

struct Entry: Decodable { let title, body: String }
struct Chapter: Decodable { let id, nav, title, intro, image, alt, caption: String; let items: [Entry] }
let edition = try JSONDecoder().decode([Chapter].self, from: Data(contentsOf: out.appendingPathComponent("edition.json")))
let coral = c(0xcd282b), fog = c(0xdfdfdf), rule = c(0xd9d9d9)
let span = W - 2*M
let contacts = [("Gérard BERING","PDG","gerard.bering@egipsarl.fr"),("Lenaic BERING","Directeur","lenaic.bering@egipsarl.fr")]

func photo(_ name: String, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, focus: CGFloat = 0.5) {
 let url = out.appendingPathComponent("visuels/" + name + ".jpg")
 guard let provider = CGDataProvider(url: url as CFURL),
       let original = CGImage(jpegDataProviderSource: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
 else { fatalError("Visuel manquant : " + name) }
 let frames:[String:CGRect]=[
 "accueil":CGRect(x:510,y:430,width:710,height:594),
 "incendie":CGRect(x:290,y:330,width:970,height:694),
 "supervision":CGRect(x:530,y:200,width:1006,height:720),
 "briefing":CGRect(x:390,y:610,width:1120,height:414)]
 let image = frames[name].flatMap { original.cropping(to:$0) } ?? original
 let scale = max(w/CGFloat(image.width), h/CGFloat(image.height))
 let iw = CGFloat(image.width)*scale, ih = CGFloat(image.height)*scale
 cg.saveGState()
 cg.clip(to: CGRect(x:x,y:y,width:w,height:h))
 cg.translateBy(x:x+(w-iw)/2, y:y+(h-ih)*focus+ih)
 cg.scaleBy(x:1,y:-1)
 cg.draw(image,in:CGRect(x:0,y:0,width:iw,height:ih))
 cg.restoreGState()
}
func link(_ url:String,_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat){
 cg.setURL(URL(string:url)! as CFURL, for:CGRect(x:x,y:H-y-h,width:w,height:h))
}
// Les tracés et les pictogrammes sont imprimés en vectoriel.
let wine = c(0xcd282b), rose = c(0xbebebe), graphite = c(0x232323)
let deep = c(0x212121), slate = c(0x4c4c4c), blush = c(0xf1f1f1)
func pt(_ x:CGFloat,_ y:CGFloat)->CGPoint { CGPoint(x:x,y:y) }
func stroke(_ path:CGPath,_ color:NSColor,_ width:CGFloat){
 cg.saveGState();cg.addPath(path);cg.setStrokeColor(color.cgColor);cg.setLineWidth(width)
 cg.setLineJoin(.round);cg.setLineCap(.round);cg.strokePath();cg.restoreGState()
}
func fill(_ path:CGPath,_ color:NSColor){
 cg.addPath(path);cg.setFillColor(color.cgColor);cg.fillPath()
}
func ellipse(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat)->CGPath{
 CGPath(ellipseIn:CGRect(x:x,y:y,width:w,height:h),transform:nil)
}
func gradient(_ path:CGPath,_ a:NSColor,_ b:NSColor,_ from:CGPoint,_ to:CGPoint) {
 cg.saveGState();cg.addPath(path);cg.clip()
 let blend=CGGradient(colorsSpace:CGColorSpace(name:CGColorSpace.sRGB)!,colors:[a.cgColor,b.cgColor] as CFArray,locations:[0,1])!
 cg.drawLinearGradient(blend,start:from,end:to,options:[.drawsBeforeStartLocation,.drawsAfterEndLocation]);cg.restoreGState()
}
func ribbon(_ left:CGFloat,_ c1:CGPoint,_ c2:CGPoint,_ right:CGFloat,below:Bool=true)->CGPath{
 let p=CGMutablePath();p.move(to:pt(-2,left))
 p.addCurve(to:pt(W+2,right),control1:c1,control2:c2)
 let edge=below ? H+2 : -2
 p.addLine(to:pt(W+2,edge));p.addLine(to:pt(-2,edge));p.closeSubpath();return p
}
func clipped(_ path:CGPath,_ draw:()->Void){
 cg.saveGState();cg.addPath(path);cg.clip();draw();cg.restoreGState()
}
func contours(_ x:CGFloat,_ y:CGFloat,_ radius:CGFloat,_ count:Int,_ tint:NSColor){
 for i in 0..<min(count,2) {
  let r=radius+CGFloat(i)*11
  stroke(ellipse(x-r,y-r,r*2,r*2),tint,i==0 ? 1.1:0.65)
 }
}
let building = NSImage(contentsOf:root.appendingPathComponent("building-watermark-v2.png"))!
let cameraCover = NSImage(contentsOf:root.appendingPathComponent("security-hero.png"))!
func buildingWatermark() {
 let imageHeight = W * building.size.height / building.size.width
 building.draw(in:NSRect(x:0,y:0,width:W,height:imageHeight),from:.zero,operation:.sourceOver,fraction:0.12,respectFlipped:true,hints:[.interpolation:NSImageInterpolation.high])
}
func stock(_ x:CGFloat=563,_ y:CGFloat=20){
 box(0,0,W,H,c(0xfffdfb))
 buildingWatermark()

 contours(x,y,143,4,c(0xcd282b,0.14))
}
func running(_ label:String){
 txt(label.uppercased(),M,37,9,wine,true,390,16,0)
 logo(W-M-79,23,0.52)
}
func folio(_ n:Int,_ dark:Bool=false){
 let col=dark ? c(0xe4e4e4):slate
 txt("EGIP SARL   /   SÉCURITÉ PRIVÉE",M,810,8.0,col,true,420,15,0)
 txt(String(format:"%02d  /  06",n),503,809,9,col,true,54,16,0)
}
func display(_ text:String,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat,_ color:NSColor,_ width:CGFloat,_ ital:Bool=false){
 let face=NSFont(name:ital ? "Georgia-Italic":"HelveticaNeue-Bold",size:size) ?? font(size,true)
 let a=NSAttributedString(string:text,attributes:[.font:face,.foregroundColor:color,.kern:ital ? -1.5:-1.0])
 precondition(a.size().width<=width+2,"Titre trop long : "+text)
 a.draw(at:pt(x,y))
}

enum Symbol {case guardSite, badge, ticket, hardhat, flame, warning, alarm, camera, detector, route, clock, pin, phone, mail, team}
func icon(_ symbol:Symbol,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat,_ tint:NSColor){
 cg.saveGState();cg.translateBy(x:x,y:y);cg.scaleBy(x:size/24,y:size/24)
 let p=CGMutablePath()
 func move(_ x:CGFloat,_ y:CGFloat){p.move(to:pt(x,y))}
 func to(_ x:CGFloat,_ y:CGFloat){p.addLine(to:pt(x,y))}
 func curve(_ x:CGFloat,_ y:CGFloat,_ a:CGFloat,_ b:CGFloat,_ d:CGFloat,_ e:CGFloat){p.addCurve(to:pt(x,y),control1:pt(a,b),control2:pt(d,e))}
 func ring(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat){p.addEllipse(in:CGRect(x:x,y:y,width:w,height:h))}
 func rect(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ r:CGFloat){p.addRoundedRect(in:CGRect(x:x,y:y,width:w,height:h),cornerWidth:r,cornerHeight:r)}
 switch symbol {
 case .guardSite:
  move(12,2);to(21,6);to(21,12);curve(12,22,21,17,16,20);curve(3,12,8,20,3,17);to(3,6);p.closeSubpath()
  move(8,12);to(11,15);to(16,9)
 case .badge:
  rect(2,5,20,15,2);ring(5,8,4,4);move(4,16);curve(11,16,6,13,9,13)
  move(14,10);to(19,10);move(14,14);to(19,14)
 case .ticket:
  move(3,6);to(21,6);to(21,10);curve(21,14,17,10,17,14);to(21,18);to(3,18);to(3,14);curve(3,10,7,14,7,10);p.closeSubpath()
  move(14,8);to(14,10);move(14,13);to(14,16)
 case .hardhat:
  move(3,16);curve(9,7,3,12,6,8);move(15,7);curve(21,16,18,8,21,12)
  move(10,12);to(10,5);to(14,5);to(14,12);rect(2,16,20,4,1)
 case .flame:
  move(13,2);curve(18,10,15,7,15,8);to(19,7);curve(12,22,26,18,18,22)
  curve(6,9,3,22,2,16);curve(8,14,6,12,7,13);curve(13,2,9,10,13,8);p.closeSubpath()
 case .warning:
  move(12,3);to(22,20);to(2,20);p.closeSubpath();move(12,9);to(12,14);ring(11.6,16.6,0.8,0.8)
 case .alarm:
  move(4,17);to(7,14);to(7,10);curve(17,10,7,3,17,3);to(17,14);to(20,17);p.closeSubpath()
  move(10,20);curve(14,20,11,22,13,22);move(3,10);curve(5,5,3,8,4,6);move(21,10);curve(19,5,21,8,20,6)
 case .camera:
  move(2,7);to(18,4);to(21,11);to(6,14);p.closeSubpath();move(9,14);to(12,19);to(20,19);move(20,16);to(20,21)
 case .detector:
  rect(3,6,18,4,1.6);move(5,10);curve(19,10,5,17,19,17);move(8,19);curve(16,19,10,22,14,22);move(10,17);curve(14,17,11,19,13,19)
 case .route:
  ring(2,4,5,5);ring(17,15,5,5);move(7,6.5);to(15,6.5);curve(15,12,19,6.5,19,12);to(9,12);curve(9,17.5,5,12,5,17.5);to(17,17.5)
 case .clock:
  ring(2.5,2.5,19,19);move(12,6);to(12,12);to(16,15)
 case .pin:
  move(12,22);curve(4,10,9,19,4,14);curve(20,10,4,0,20,0);curve(12,22,20,14,15,19);p.closeSubpath();ring(9.5,7,5,5)
 case .phone:
  move(4,3);to(8,3);to(10,8);to(8,10);curve(14,16,9,13,11,15);to(16,14);to(21,16);to(21,20)
  curve(17,21,21,22,19,22);curve(3,7,10,19,5,14);curve(4,3,2,5,2,3)
 case .mail:
  rect(2,5,20,14,1.5);move(3,6);to(12,13);to(21,6)
 case .team:
  ring(4,4,7,7);ring(15,6,5,5);move(2,20);curve(14,20,2,12,14,12);move(15,14);curve(22,20,19,12,22,15)
 }
 stroke(p,tint,1.65);cg.restoreGState()
}
func iconDisc(_ type:Symbol,_ x:CGFloat,_ y:CGFloat,_ dark:Bool=false){
 fill(CGPath(rect:CGRect(x:x,y:y,width:31,height:31),transform:nil),dark ? c(0xcecece,0.12):c(0xc4c4c4,0.38))
 icon(type,x+6.5,y+6.5,18,dark ? rose:wine)
}
page {
 cameraCover.draw(in:NSRect(x:0,y:180,width:W,height:397),from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
 let top=ribbon(183,pt(219,204),pt(452,151),178,below:false)
 fill(top,.white)
 clipped(top){
 buildingWatermark()
 }
 logo(M,33,1.24)
 box(268,40,3,91,c(0xcd282b))
 txt("EUROPÉENNE",287,42,16,graphite,true,266,26,0)
 txt("GARDIENNAGE",287,67,18,graphite,true,266,28,0)
 txt("& INTERVENTION PRIVÉE",287,98,12,c(0xcd282b),true,266,25,0)
 fill(ribbon(422,pt(159,369),pt(361,566),348),c(0xcd282b,0.54))
 fill(ribbon(450,pt(201,371),pt(409,552),378),c(0xcd282b,0.79))
 let skirt=ribbon(468,pt(191,385),pt(410,572),408)
 gradient(skirt,c(0x202020),c(0x363636),pt(75,778),pt(595,425))
 clipped(skirt){contours(615,812,184,7,c(0xcecece,0.15))}
 txt("SURVEILLANCE HUMAINE  /  SOLUTIONS TECHNIQUES",M,512,9.4,rose,true,span,18,0)
 display("La sécurité",M,544,54,.white,span)
 display("avant tout.",M,608,54,rose,span,true)
 icon(.pin,M,724,20,rose);txt("Vincennes · Depuis 2005",M+29,727,13,.white,true,225,24,0)
 icon(.clock,314,724,20,rose);txt("Astreinte 24 h/24 et 7 j/7",343,727,13,.white,true,220,24,0)
 folio(1,true)
}
page {
 let ch=edition[0];stock(593,73);running("Le mot du président")
 display(ch.title,M,89,33,graphite,span)
 txt(ch.intro,M,156,15,graphite,true,285,150,4)
 let px:CGFloat=358, py:CGFloat=157, width:CGFloat=195
 photo("gerard-bering",px,py,width,width*2/3)
 line(px,py+width*2/3,width,red,2)
 txt("Gérard BERING",px,303,18,graphite,true,width,27,0)
 txt("PDG d’EGIP SARL",px,334,11,wine,true,width,22,0)
 var y:CGFloat=383
 for item in ch.items {
  y += txt(item.title,M,y,13,wine,true,span,24,0) + 7
  y += txt(item.body,M,y,10.6,slate,false,span,135,2.4) + 17
 }
 folio(2)
}

page {
 let ch=edition[1];stock(614,231);running("Les missions")
 display("La surveillance",M,85,34,graphite,320)
 display("sur le terrain",M,125,34,wine,320,true)
 txt(ch.intro,M,188,12,slate,false,272,84,3)
 let cut=ellipse(335,103,315,222)
 clipped(cut){photo("incendie",330,101,275,225,focus:0.23)}
 stroke(ellipse(327,96,334,237),c(0xcd282b,0.37),1.2)
 let symbols:[Symbol]=[.guardSite,.badge,.ticket,.hardhat,.flame,.warning]
 for (i,item) in ch.items.enumerated(){
  let x=M+CGFloat(i%2)*264, y:CGFloat=339+CGFloat(i/2)*136
  iconDisc(symbols[i],x,y)
  _=txt(item.title,x+40,y+3,13.4,graphite,true,207,40,1)
  txt(item.body,x,y+44,11.4,slate,false,237,83,3)
 }
 box(0,744,W,H-744,deep)
 line(M,744,span,red,2)
 txt("Agents spécialisés en établissements recevant du public (ERP) et en immeubles de grande hauteur (IGH), selon la mission.",M,758,9.6,.white,false,span,35,2)
 folio(3,true)
}
page {
 let ch=edition[2];box(0,0,W,H,deep)
 photo("supervision",0,110,W,247,focus:0.15)
 box(0,0,W,110,.white);clipped(CGPath(rect:CGRect(x:0,y:0,width:W,height:110),transform:nil)){buildingWatermark()};running("Les équipements")
 fill(ribbon(281,pt(189,212),pt(418,393),245),c(0xcd282b,0.68))
 let bottom=ribbon(302,pt(190,237),pt(418,402),271)
 gradient(bottom,c(0x232323),c(0x3b3b3b),pt(102,755),pt(624,320))
 clipped(bottom){contours(620,730,206,7,c(0xffffff,0.085))}
 display(ch.title,M,354,32,.white,span)
 txt(ch.intro,M,412,12.2,c(0xebebeb),false,span,65,3.5)
 let kinds:[Symbol]=[.alarm,.camera,.detector,.badge]
 for (i,item) in ch.items.enumerated(){
  let x=M+CGFloat(i%2)*264, y:CGFloat=510+CGFloat(i/2)*137
  iconDisc(kinds[i],x,y,true);txt(item.title,x+41,y+5,13.6,.white,true,205,37,0)
  txt(item.body,x,y+46,11.4,c(0xebebeb),false,237,81,3)
 }
 folio(4,true)
}
page {
 let ch=edition[3];stock(601,65);running("La méthode")
 display("Préparer et suivre",M,88,33,graphite,span)
 display("la mission",M,130,33,wine,span,true)
 txt(ch.intro,M,193,12.2,slate,false,278,94,3)
 let lens=ellipse(343,92,263,200)
 clipped(lens){photo("briefing",340,88,270,209,focus:0.26)}
 stroke(ellipse(339,87,278,210),c(0xcd282b,0.36),1)
 let track=CGMutablePath();track.move(to:pt(76,334))
 track.addCurve(to:pt(98,455),control1:pt(60,377),control2:pt(109,409))
 track.addCurve(to:pt(75,578),control1:pt(94,502),control2:pt(63,534))
 track.addCurve(to:pt(98,700),control1:pt(83,618),control2:pt(112,653))
 stroke(track,c(0xcdcdcd),7);stroke(track,c(0xcd282b),1.2)
 let stops:[CGPoint]=[pt(76,334),pt(98,455),pt(75,578),pt(98,700)]
 for (i,item) in ch.items.enumerated(){
  let pos=stops[i]
  fill(ellipse(pos.x-20,pos.y-20,40,40),i==0 ? wine : c(0xf8f8f8))
  stroke(ellipse(pos.x-20,pos.y-20,40,40),wine,1.1)
  txt(String(format:"%02d",i+1),pos.x-9,pos.y-9,15,i==0 ? .white:wine,true,23,22,0)
  txt(item.title,146,pos.y-17,18,graphite,true,397,31,0)
  txt(item.body,146,pos.y+18,12,slate,false,388,64,3)
 }
 folio(5)
}
page {
 stock(545,30);running("Contacts")
 display("Parlons de votre site.",M,98,37,graphite,span)
 txt("Pour préparer notre échange, indiquez le type de locaux, les horaires à couvrir et les accès à surveiller.",M,169,13,slate,false,465,65,4)
 for (i,person) in contacts.enumerated(){
  let x=M+CGFloat(i)*265
  txt(person.0,x,278,21,graphite,true,242,35,0)
  txt(person.1,x,318,12.2,wine,true,237,25,0)
  icon(.mail,x,361,17,wine);txt(person.2,x+25,362,11.4,slate,false,218,25,0)
  link("mailto:"+person.2,x,353,244,38)
 }
 let middle=ribbon(477,pt(156,404),pt(420,549),421)
 fill(ribbon(456,pt(142,389),pt(421,527),401),c(0xa0a0a0,0.49))
 gradient(middle,c(0x242424),c(0x434343),pt(72,786),pt(569,478))
 clipped(middle){contours(603,800,146,8,c(0xffffff,0.10))}
 icon(.phone,M,532,23,rose);txt("STANDARD",M+32,537,10,rose,true,210,20,0)
 icon(.clock,306,532,23,rose);txt("ASTREINTE 24 H/24 ET 7 J/7",338,537,9.6,rose,true,215,20,0)
 txt("01 69 00 58 57",M,576,23,.white,true,243,39,0)
 txt("06 65 07 07 90",306,576,23,.white,true,247,39,0)
 link("tel:+33169005857",M,569,243,46);link("tel:+33665070790",306,569,247,46)
 icon(.pin,M,661,20,rose);txt("112 avenue de Paris · 94300 Vincennes",M+32,663,13,.white,true,span-30,25,0)
 txt("EUR GARDIENNAGE INTERVENTION PRIVEE (EGIP)\nSIREN 484 533 260   ·   SIRET 484 533 260 00010",M,715,10,c(0xe5e5e5),false,span,42,3)
 txt("Scènes de mission illustrées par des images générées.",M,776,8.5,c(0xe5e5e5),false,span,18,0)
 folio(6,true)
}
cg.closePDF()
guard let document=PDFDocument(url:pdfURL),document.pageCount==6 else { fatalError("PDF incomplet") }
for i in 0..<document.pageCount {
 let sheet=document.page(at:i)!
 for (width,ext,prefix) in [(1200,"png","page"),(196,"jpg","mini"),(1000,"jpg","lecture")] {
  let img=sheet.thumbnail(of:NSSize(width:CGFloat(width),height:CGFloat(width)*1.415),for:.mediaBox)
  guard let tiff=img.tiffRepresentation,let rep=NSBitmapImageRep(data:tiff) else{ fatalError("Aperçu indisponible") }
  let bytes=rep.representation(using:ext=="png" ? .png:.jpeg,properties:[.compressionFactor:width>196 ? 0.86:0.76])!
  let name=String(format:"%@-%02d.%@",prefix,i+1,ext)
  try bytes.write(to:out.appendingPathComponent(name),options:.atomic)
 }
}
print("Plaquette et aperçus prêts.")

// Le site et le PDF utilisent le même texte pour les missions, les équipements et la méthode.
func escapeHTML(_ value:String)->String {
 value.replacingOccurrences(of:"&",with:"&amp;").replacingOccurrences(of:"<",with:"&lt;")
      .replacingOccurrences(of:">",with:"&gt;").replacingOccurrences(of:"\"",with:"&quot;")
}
let siteURL=root.appendingPathComponent("index2.html")
var html=try String(contentsOf:siteURL,encoding:.utf8)
func insert(_ name:String,_ content:String) {
 let start="<!-- "+name+" : début -->", end="<!-- "+name+" : fin -->"
 guard let first=html.range(of:start), let last=html.range(of:end,range:first.upperBound..<html.endIndex) else { fatalError("Repères absents : "+name) }
 html.replaceSubrange(first.upperBound..<last.lowerBound,with:"\n"+content+"\n    ")
}
let sections=edition.map { ch -> String in
 let portrait=ch.id=="entreprise" ? "<figure class=\"portrait\"><img src=\"plaquette/visuels/gerard-bering.jpg\" alt=\"Portrait de Gérard BERING\" width=\"1536\" height=\"1024\" loading=\"lazy\"><figcaption>Gérard BERING, PDG d’EGIP SARL</figcaption></figure>":""
 let list=ch.id=="methode" ? "ol":"ul"
 let entries=ch.items.map{"<li><h3>"+escapeHTML($0.title)+"</h3><p>"+escapeHTML($0.body)+"</p></li>"}.joined(separator:"\n")
 let notes=["entreprise":"Bureaux, commerces, entrepôts, chantiers, parkings et habitat résidentiel. Une astreinte téléphonique est disponible 24 h/24 et 7 j/7.","missions":"Selon la mission, EGIP mobilise aussi des agents spécialisés en établissements recevant du public (ERP) et en immeubles de grande hauteur (IGH)."]
 let note=notes[ch.id].map{"<p class=\"chapter-note\">"+escapeHTML($0)+"</p>"} ?? ""
 return """
    <section class="chapter" id="\(ch.id)" aria-labelledby="titre-\(ch.id)"><div class="ed-wrap chapter-layout">
      <div class="chapter-copy"><p class="kicker">\(escapeHTML(ch.nav))</p><h2 id="titre-\(ch.id)">\(escapeHTML(ch.title))</h2><p>\(escapeHTML(ch.intro))</p></div>
      \(portrait)
      <figure class="chapter-figure"><img src="plaquette/visuels/\(ch.image).jpg" alt="\(escapeHTML(ch.alt))" width="1536" height="1024" loading="lazy"><figcaption>\(escapeHTML(ch.caption))</figcaption></figure>
      <\(list) class="chapter-items">\(entries)</\(list)>\(note)
    </div></section>
 """
}
insert("chapitres",sections.joined(separator:"\n"))
let labels=["Couverture","Entreprise","Missions","Équipements","Méthode","Contacts"]
let descriptions=["Couverture. La sécurité avant tout.","Présentation de l’entreprise et portrait de Gérard BERING, PDG.","Les six missions de surveillance humaine.","Alarme, vidéosurveillance, détection incendie et contrôle d’accès.","Préparer et suivre une mission en quatre étapes.","Coordonnées de Gérard et Lenaic BERING, standard et astreinte."]
insert("miniatures",labels.enumerated().map{ i,label in
 let n=String(format:"%02d",i+1), active=i==0 ? " aria-current=\"page\"":""
 return """
           <a href="plaquette/page-\(n).png" data-page="\(i+1)" data-preview="plaquette/lecture-\(n).jpg" data-description="\(descriptions[i])" data-title="\(label)"\(active)><img src="plaquette/mini-\(n).jpg" alt="" width="196" height="277" loading="lazy">\(label)</a>
 """
}.joined(separator:"\n"))
try html.write(to:siteURL,atomically:true,encoding:.utf8)
