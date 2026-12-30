import AppKit

// AC-1. Both the offline movie and the interactive guide use the same scenes.
enum Film {
    static let scenes: [(title:String, caption:String, seconds:Int)] = [
        ("Die Signaturkarte öffnen", "Klicke in der App auf „Signaturkarte in Vorschau öffnen“. Blende dort mit dem Stift die Werkzeugleiste ein. Klicke auf „Unterschreiben“.",6),
        ("Auf weißem Papier unterschreiben", "Schreibe mit einem dunklen Stift auf ein weißes Blatt ohne Linien. Lass rund um deine Unterschrift etwas Platz.",5),
        ("Mit der Mac-Kamera erfassen", "Wähle „Unterschrift erstellen“, falls angezeigt, dann „Kamera“. Halte die Schrift vor der Kamera an die blaue Linie. Prüfe die Form und klicke auf „Fertig“.",8),
        ("Deine Unterschrift einsetzen", "Klicke unter „Unterschreiben“ auf deine gespeicherte Unterschrift. Ziehe sie ins blaue Feld der Karte. Lass die Schrift schwarz.",7),
        ("Die Karte sichern", "Drücke in Vorschau ⌘S. Lass die Datei am selben Ort und behalte den Namen bei. Unterschrift Blau prüft die Karte automatisch.",6),
        ("Die erkannte Form prüfen", "Vergleiche die angezeigte Form mit deiner Unterschrift. Stimmt sie, klicke auf „Unterschrift übernehmen“.",5),
        ("Dein erstes PDF einfärben", "Setze in Vorschau dieselbe Unterschrift ins Ziel-PDF und sichere es mit ⌘S. Ziehe es auf Unterschrift Blau. Das Original bleibt erhalten.",8)
    ]
    static func route(existing:Bool) -> [Int] {existing ? [0,3,4,5,6] : Array(scenes.indices)}
    static let blue = NSColor(srgbRed:0.13,green:0.32,blue:0.84,alpha:1)
    static let dark = NSColor(srgbRed:0.09,green:0.14,blue:0.24,alpha:1)
    static let muted = NSColor(srgbRed:0.29,green:0.35,blue:0.46,alpha:1)
    static let pale = NSColor(srgbRed:0.88,green:0.92,blue:1,alpha:1)
    static func draw(_ step:Int,_ t:CGFloat,_ position:Int,_ count:Int) {
        func ease(_ start:CGFloat,_ end:CGFloat) -> CGFloat {
            let x = min(1,max(0,(t-start)/(end-start)))
            return x*x*(3-2*x)
        }
        func box(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ color:NSColor,_ radius:CGFloat=8,_ stroke:Bool=false) {
            let p=NSBezierPath(roundedRect:NSRect(x:x,y:y,width:w,height:h),xRadius:radius,yRadius:radius)
            if stroke {color.setStroke();p.lineWidth=1.5;p.stroke()} else {color.setFill();p.fill()}
        }
        func label(_ s:String,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat,_ color:NSColor=dark,_ weight:NSFont.Weight = .medium,_ width:CGFloat=510) {
            let style=NSMutableParagraphStyle()
            style.lineSpacing=2
            (s as NSString).draw(with:NSRect(x:x,y:y,width:width,height:68),options:[.usesLineFragmentOrigin,.usesFontLeading],attributes:[.font:NSFont.systemFont(ofSize:size,weight:weight),.foregroundColor:color,.paragraphStyle:style])
        }
        func symbol(_ name:String,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat) {
            let config = NSImage.SymbolConfiguration(pointSize:size,weight:.medium).applying(.init(paletteColors:[blue]))
            NSImage(systemSymbolName:name,accessibilityDescription:nil)?.withSymbolConfiguration(config)?.draw(in:NSRect(x:x,y:y,width:size,height:size),from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
        }
        func cursor(_ x:CGFloat,_ y:CGFloat,_ click:CGFloat) {
            let r = 9+20*click
            box(x-r,y-r,r*2,r*2,blue.withAlphaComponent(0.45*(1-click)),r)
            let p=NSBezierPath()
            p.move(to:.init(x:x,y:y))
            for (a,b) in [(2,21),(7,16),(12,25),(16,23),(11,14),(19,13)] {
                p.line(to:.init(x:x+CGFloat(a),y:y+CGFloat(b)))
            }
            p.close();p.lineWidth=2.8;NSColor.white.setStroke();p.stroke();dark.setFill();p.fill()
        }
        // Fictional pen strokes, drawn progressively along cubic curves.
        func ink(_ x:CGFloat,_ y:CGFloat,_ scale:CGFloat,_ fraction:CGFloat=1,_ color:NSColor = .black,_ pen:Bool=false) {
            let curves:[[CGFloat]] = [[12,32,32,-13,40,8],[50,33,5,65,13,39],[21,16,64,-5,68,9],[73,23,37,56,43,44],[67,12,83,9,73,31],[65,49,93,12,94,21],[98,37,105,28,115,24],[154,12,60,48,20,55],[69,48,124,42,151,46]]
            func point(_ u:CGFloat,_ v:CGFloat)->CGPoint { CGPoint(x:x+scale*u,y:y+scale*v) }
            let p=NSBezierPath()
            var a=point(0,38),tip=a
            p.move(to:a)
            for (i,c) in curves.enumerated() {
                let f=max(0,min(1,fraction*CGFloat(curves.count)-CGFloat(i)))
                if f==0 {break}
                let b=point(c[0],c[1]),d=point(c[2],c[3]),e=point(c[4],c[5])
                func mix(_ l:CGPoint,_ r:CGPoint)->CGPoint {CGPoint(x:l.x+(r.x-l.x)*f,y:l.y+(r.y-l.y)*f)}
                let ab=mix(a,b),bd=mix(b,d),de=mix(d,e)
                let left=mix(ab,bd)
                tip=mix(left,mix(bd,de))
                p.curve(to:tip,controlPoint1:ab,controlPoint2:left)
                a=e
            }
            p.lineWidth=max(1.5,scale*2.5);p.lineCapStyle = .round;color.setStroke();p.stroke()
            if pen && fraction<1 {
                let q=NSBezierPath()
                q.move(to:tip);q.line(to:CGPoint(x:tip.x+54,y:tip.y-66))
                q.lineWidth=9;q.lineCapStyle = .round;dark.setStroke();q.stroke()
                box(tip.x+43,tip.y-70,15,15,blue,8)
            }
        }
        func card() {
            box(101,17,358,187,.white,11)
            box(101,17,358,33,pale,10)
            label("Signaturkarte.pdf",119,25,12)
            symbol("pencil.tip.crop.circle",370,22,23)
            symbol("signature",409,21,25)
            label("Deine Signaturkarte",124,66,16,dark,.bold)
            box(124,99,312,81,blue,7,true)
        }
        box(0,0,560,360,.white,0)
        box(0,0,560,222,NSColor(srgbRed:0.93,green:0.95,blue:1,alpha:1),0)
        switch step {
        case 0:
            if t>=0.26 {card()}
            if t<0.26 {
                box(96,30,368,162,.white,14)
                label("Deine Signaturkarte",143,51,18,dark,.semibold)
                box(143,87,274,41,blue)
                label("Signaturkarte in Vorschau öffnen",158,98,15,.white,.semibold)
                cursor(330,144-34*ease(0,0.13),ease(0.13,0.26))
            } else if t<0.56 {
                box(364,17,35,33,blue,8,true)
                cursor(276+105*ease(0.26,0.43),128-92*ease(0.26,0.43),ease(0.43,0.56))
            } else {
                box(403,17,37,33,blue,8,true)
                box(342,57,157,30,dark)
                label("Unterschreiben",365,63,14,.white)
                cursor(381+40*ease(0.56,0.76),36,ease(0.76,0.95))
            }
        case 1:
            box(113,33,342,164,pale)
            box(109,28,342,164,.white)
            ink(156,63,1.65,ease(0.05,0.87),.black,true)
        case 2:
            if t < 0.2 {
                card()
                box(252,52,228,54,pale)
                box(258,58,216,42,.white)
                label("Unterschrift erstellen",282,69,15,blue,.semibold)
                cursor(417-56*ease(0,0.1),37+43*ease(0,0.1),ease(0.1,0.2))
                break
            }
            box(88,10,384,201,.white,12)
            label("Trackpad",155,22,13,muted)
            box(243,17,76,26,blue)
            label("Kamera",257,22,13,.white)
            label("iPhone",349,22,13,muted)
            box(104,51,352,112,dark)
            let offset=15*(1-ease(0.38,0.64))
            box(163,56+offset,234,94,.white,3)
            ink(202,73+offset,1.06)
            box(109,131,342,1.6,blue,0)
            label("Löschen",116,178,13,muted)
            box(369,172,84,29,t>0.63 ? blue : muted)
            label("Fertig",392,178,13,.white)
            if t<0.38 {cursor(283,31,ease(0.21,0.38))}
            if t>0.62 {cursor(320+90*ease(0.62,0.8),113+73*ease(0.62,0.8),ease(0.8,1))}
        case 3:
            card()
            if t<0.35 {
                box(304,53,191,96,pale)
                box(309,58,181,55,.white)
                ink(340,63,0.77)
                label("Unterschrift erstellen",331,122,12)
                cursor(422-32*ease(0,0.18),34+48*ease(0,0.18),ease(0.18,0.35))
            } else {
                let m=ease(0.45,0.83),x=273-70*m,y=65+45*m
                ink(x,y,1)
                box(x-6,y-4,164,65,blue,1,true)
                for dx in [-6,158] { for dy in [-4,61] {box(x+CGFloat(dx)-3,y+CGFloat(dy)-3,6,6,blue,3)} }
                cursor(x+86,y+32,ease(0.83,1))
            }
        case 4:
            card();ink(203,110,1)
            box(302,48,138,46,t<0.6 ? dark : blue)
            label(t<0.6 ? "⌘  S" : "✓  Gesichert",t<0.6 ? 343 : 315,58,20,.white,.semibold)
            box(124,188,312*ease(0.14,0.65),4,blue,2)
        case 5:
            box(108,15,344,192,.white,12)
            label("Ist das deine Unterschrift?",149,33,20,dark,.semibold)
            ink(186,64,1.25,ease(0,0.36),blue)
            box(172,153,216,36,blue)
            label("Unterschrift übernehmen",190,161,15,.white)
            cursor(390-93*ease(0.36,0.72),100+70*ease(0.36,0.72),ease(0.72,0.97))
        default:
            let m=ease(0.32,0.62)
            box(321,56,193,111,.white,14)
            box(321,56,193,111,blue,14,true)
            ink(369,72,0.65,1,blue)
            label("Unterschrift Blau",354,124,15,blue,.semibold)
            let x=100+231*m
            if t<0.64 {
                box(x,15,148,191,.white)
                label("Brief.pdf",x+18,32,16,dark,.semibold)
                for i in 0..<4 {box(x+18,70+CGFloat(i)*12,i==3 ? 73 : 110,4,pale,2)}
                ink(x+17,136,0.72,ease(0,0.19))
                if t>0.17 && t<0.34 {box(x+43,63,62,32,dark);label("⌘S",x+57,68,17,.white)}
                cursor(x+78,117,ease(0.58,0.65))
            } else {
                box(67,15,460,191,.white)
                label("Brief.pdf",92,55,16)
                ink(321,40,0.83)
                box(92,108,375,1,pale)
                label("Brief_sig_blue.pdf",92,148,16,blue,.semibold)
                ink(321,133,0.83,ease(0.64,0.84),blue)
            }
        }
        let scene=scenes[step]
        label("BEISPIEL   /   \(position+1) VON \(count)",22,236,11,blue,.bold)
        label(scene.title,22,257,22,dark,.bold)
        label(scene.caption,22,292,15,muted,.regular,518)
        box(0,219,560*(CGFloat(position)+t)/CGFloat(count),3,blue,0)
    }
}
