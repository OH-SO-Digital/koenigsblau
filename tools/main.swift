import AppKit

let fps = 24
let width = 1120, height = 720
let output = FileHandle.standardOutput
let args = CommandLine.arguments
let preview = args.contains("--frames")
let route = Film.route(existing: args.contains("--existing"))
precondition(route.first == 0 && route.last == 6)
precondition(Film.route(existing:true) == [0,3,4,5,6])
let ctx = CGContext(data:nil,width:width,height:height,bitsPerComponent:8,bytesPerRow:4*width,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.translateBy(x:0,y:CGFloat(height))
ctx.scaleBy(x:2,y:-2)
NSGraphicsContext.current = NSGraphicsContext(cgContext:ctx,flipped:true)
for (position,step) in route.enumerated() {
    let count = Film.scenes[step].seconds * fps
    for frame in 0..<count {
        if preview && frame != count * 4/5 {continue}
        autoreleasepool {
            Film.draw(step, CGFloat(frame)/CGFloat(count),position,route.count)
            ctx.flush()
            if preview {
                let rep = NSBitmapImageRep(cgImage:ctx.makeImage()!)
                try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"frame-\(step).png"))
            } else {
                output.write(Data(bytesNoCopy:ctx.data!,count:width*height*4,deallocator:.none))
            }
        }
    }
}
