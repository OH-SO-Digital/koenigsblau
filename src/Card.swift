import AppKit
import CoreText

enum Card {
    static func data() throws -> Data {
        let bytes=NSMutableData()
        var page=CGRect(x:0,y:0,width:440,height:282)
        guard let consumer=CGDataConsumer(data:bytes),let c=CGContext(consumer:consumer,mediaBox:&page,nil) else {throw Problem("Die Signaturkarte konnte nicht erstellt werden.")}
        let blue=CGColor(red:0.18,green:0.34,blue:0.83,alpha:1)
        let dark=CGColor(gray:0.14,alpha:1)
        func write(_ text:String,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat,_ bold:Bool=false,_ color:CGColor?=nil) {
            let font=CTFontCreateWithName((bold ? "HelveticaNeue-Bold" : "HelveticaNeue") as CFString,size,nil)
            let line=CTLineCreateWithAttributedString(NSAttributedString(string:text,attributes:[NSAttributedString.Key(kCTFontAttributeName as String):font,NSAttributedString.Key(kCTForegroundColorAttributeName as String):color ?? dark]))
            c.textPosition=CGPoint(x:x,y:y);CTLineDraw(line,c)
        }
        c.beginPDFPage(nil)
        c.setFillColor(CGColor(gray:1,alpha:1));c.fill(page)
        write("UNTERSCHRIFT BLAU",22,254,9,true,blue)
        write("Deine Signaturkarte",22,225,21,true)
        write("Klicke auf „Unterschreiben“. Fehlt die Taste, klicke zuerst auf „Markierungen“.",22,202,11)
        write("Wähle deine schwarze Unterschrift und ziehe sie in das blaue Feld.",22,186,11)
        c.setStrokeColor(blue);c.setLineWidth(0.9)
        c.addPath(CGPath(roundedRect:CGRect(x:22,y:72,width:396,height:100),cornerWidth:9,cornerHeight:9,transform:nil));c.strokePath()
        write("Noch keine Unterschrift? Wähle „Kamera“.",22,55,10,true)
        write("Richte die Schrift auf weißem Papier an der blauen Linie aus. Klicke auf „Fertig“.",22,41,10)
        write("Sichere mit Befehlstaste + S. Bestätige die Form in Unterschrift Blau.",22,17,11,true,blue)
        c.endPDFPage();c.closePDF()
        return bytes as Data
    }
    static var folder:URL {FileManager.default.temporaryDirectory.appendingPathComponent("app.unterschriftblau.einrichtung",isDirectory:true)}
    static func create() throws -> URL {
        let dir=folder.appendingPathComponent(UUID().uuidString,isDirectory:true)
        try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
        let file=dir.appendingPathComponent("Signaturkarte.pdf")
        try data().write(to:file,options:.withoutOverwriting)
        return file
    }
    static func discard(_ file:URL) {
        guard file.lastPathComponent=="Signaturkarte.pdf",file.deletingLastPathComponent().deletingLastPathComponent().standardizedFileURL.path==folder.standardizedFileURL.path else {return}
        try? FileManager.default.removeItem(at:file)
        _=rmdir(file.deletingLastPathComponent().path)
    }
}
