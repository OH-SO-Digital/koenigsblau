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
    // A single arch. The inner contour widens the descending ink stroke.
    let arrow=NSBezierPath()
    func curve(_ x:CGFloat,_ y:CGFloat,_ a:CGFloat,_ b:CGFloat,_ c:CGFloat,_ d:CGFloat) {
        arrow.curve(to:.init(x:x,y:y),controlPoint1:.init(x:a,y:b),controlPoint2:.init(x:c,y:d))
    }
    // Cubic approximation of a 110° arc, tapering at the start.
    // The two nib cuts bisect toward the Finder folder at (560, 204).
    arrow.move(to:.init(x:253,y:174))
    curve(457,235,286,260,389,291)
    curve(436,260,450,244,443,253)
    curve(469,228,451,249,461,238)
    curve(468,225,470,226,470,225)
    curve(419,228,450,226,433,225)
    curve(452,231,429,231,442,232)
    curve(253,174,381,284,291,255)
    arrow.close()
    blue.setFill()
    arrow.fill()
    text("Öffne die App anschließend im Ordner „Programme“.",at:357,size:15,weight:.medium,color:muted)
    let name = scale == 1 ? "install.png" : "install@2x.png"
    try bitmap.representation(using:.png,properties:[:])!.write(to:output.appendingPathComponent(name))
}
