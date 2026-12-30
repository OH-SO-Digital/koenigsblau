import AppKit

// Finder supplies the two draggable icons. Keep their hit areas and captions clear.
let width=720, height=400
let output=URL(fileURLWithPath:CommandLine.arguments[1])
for scale in [1,2] {
    let bitmap=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:width*scale,pixelsHigh:height*scale,
        bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
    bitmap.size=NSSize(width:width,height:height)
    let context=NSGraphicsContext(bitmapImageRep:bitmap)!
    NSGraphicsContext.current=context
    let blue=NSColor(srgbRed:0.15,green:0.32,blue:0.85,alpha:1)
    let title=NSColor(srgbRed:0.08,green:0.12,blue:0.24,alpha:1)
    let muted=NSColor(srgbRed:0.27,green:0.34,blue:0.47,alpha:1)
    let pale=NSColor(srgbRed:0.92,green:0.95,blue:1,alpha:1)
    NSGradient(starting:.white,ending:pale)!.draw(in:NSRect(x:0,y:0,width:720,height:400),angle:-90)
    func text(_ value:String,at y:CGFloat,size:CGFloat,weight:NSFont.Weight,color:NSColor) {
        let line=NSAttributedString(string:value,attributes:[.font:NSFont.systemFont(ofSize:size,weight:weight),.foregroundColor:color])
        line.draw(at:NSPoint(x:(720-line.size().width)/2,y:400-y-line.size().height/2))
    }
    text("Unterschrift Blau installieren",at:54,size:28,weight:.bold,color:title)
    text("Ziehe die App nach rechts in den Ordner „Programme“.",at:93,size:17,weight:.regular,color:muted)
    // Two pressure-shaped pen strokes, with the nib lifting at each end.
    let arrow=NSBezierPath()
    func curve(_ x:CGFloat,_ y:CGFloat,_ a:CGFloat,_ b:CGFloat,_ c:CGFloat,_ d:CGFloat) {
        arrow.curve(to:.init(x:x,y:y),controlPoint1:.init(x:a,y:b),controlPoint2:.init(x:c,y:d))
    }
    arrow.move(to:.init(x:259,y:183))
    curve(343,206,281,189,306,229)
    curve(454,205,376,186,411,178)
    curve(346,196,426,177,387,166)
    curve(259,183,312,221,290,190)
    arrow.close()
    arrow.move(to:.init(x:402,y:224))
    curve(456,209,421,217,436,212)
    curve(457,202,461,209,461,205)
    curve(416,165,440,192,428,180)
    curve(446,205,421,181,432,195)
    curve(402,224,428,207,411,214)
    arrow.close()
    blue.setFill()
    arrow.fill()
    text("Öffne die App anschließend im Ordner „Programme“.",at:357,size:15,weight:.medium,color:muted)
    let name = scale == 1 ? "install.png" : "install@2x.png"
    try bitmap.representation(using:.png,properties:[:])!.write(to:output.appendingPathComponent(name))
}
