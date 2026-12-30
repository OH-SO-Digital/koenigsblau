import AppKit
import CoreText

enum Card {
    static let signatureField = CGRect(x: 22, y: 72, width: 254, height: 86)
    static let initialsField = CGRect(x: 288, y: 72, width: 130, height: 86)

    static func data(darkMode: Bool = false, includeInitials: Bool = false, addingOnly: Bool = false) throws -> Data {
        let bytes=NSMutableData()
        var page=CGRect(x:0,y:0,width:440,height:282)
        guard let consumer=CGDataConsumer(data:bytes),let c=CGContext(consumer:consumer,mediaBox:&page,nil) else {throw Problem(L("Die Signaturkarte konnte nicht erstellt werden."))}
        let blue = darkMode ? CGColor(red:0.57,green:0.73,blue:1,alpha:1) : CGColor(red:0.18,green:0.34,blue:0.83,alpha:1)
        let dark = CGColor(gray:darkMode ? 0.95 : 0.14,alpha:1)
        func write(_ text:String,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat,_ bold:Bool=false,_ color:CGColor?=nil) {
            let font=CTFontCreateWithName((bold ? "HelveticaNeue-Bold" : "HelveticaNeue") as CFString,size,nil)
            let line=CTLineCreateWithAttributedString(NSAttributedString(string:text,attributes:[NSAttributedString.Key(kCTFontAttributeName as String):font,NSAttributedString.Key(kCTForegroundColorAttributeName as String):color ?? dark]))
            c.textPosition=CGPoint(x:x,y:y);CTLineDraw(line,c)
        }
        c.beginPDFPage(nil)
        c.setFillColor(CGColor(gray:darkMode ? 0.13 : 1,alpha:1));c.fill(page)
        write("KÖNIGSBLAU",22,254,9,true,blue)
        write(L("Deine Signaturkarte"),22,225,21,true)
        write(L("Klicke auf „Unterschreiben“. Fehlt die Taste, klicke zuerst auf „Markierungen“."),22,202,11)
        let hint = addingOnly ? L("Setze dein schwarzes Kürzel rechts ein. Deine Unterschrift bleibt erhalten.")
            : includeInitials ? L("Setze links deine Unterschrift und rechts dein Kürzel ein. Beide in Schwarz.")
            : L("Ziehe deine schwarze Unterschrift in das linke Feld.")
        write(hint,22,186,10.5)
        func field(_ rect: CGRect, _ title: String, enabled: Bool, note: String) {
            let muted = CGColor(gray: darkMode ? 0.66 : 0.43, alpha: 1)
            write(title,rect.minX,164,9.5,true,enabled ? blue : muted)
            c.setStrokeColor(enabled ? blue : CGColor(gray: darkMode ? 0.35 : 0.81,alpha:1))
            c.setFillColor(CGColor(gray: enabled ? 1 : (darkMode ? 0.21 : 0.93),alpha:1))
            c.setLineWidth(0.9)
            c.addPath(CGPath(roundedRect:rect,cornerWidth:9,cornerHeight:9,transform:nil))
            c.drawPath(using:.fillStroke)
            if !enabled { write(note,rect.minX+11,rect.midY-3,9,false,muted) }
        }
        field(signatureField,L("Unterschrift"),enabled:!addingOnly,note:L("Bereits hinterlegt"))
        field(initialsField,L("Kürzel"),enabled:includeInitials,note:L("Optional · ausgeschaltet"))
        write(L("Noch keine Unterschrift? Wähle „Kamera“."),22,55,10,true)
        write(L("Richte die Schrift auf weißem Papier an der blauen Linie aus. Klicke auf „Fertig“."),22,41,10)
        write(L("Sichere mit Befehlstaste + S und bestätige in „Königsblau“."),22,17,11,true,blue)
        c.endPDFPage();c.closePDF()
        // Quartz adds system and producer information to its PDF by default.
        let card = InkPDF(data: bytes as Data)
        guard card.problem.isEmpty, let clean = card.render([:]) else {
            throw Problem(L("Die Signaturkarte konnte nicht erstellt werden."))
        }
        return clean
    }

    // The path coordinates alone do not include the graphics state around a Preview stamp.
    // Compare renderings with and without each path on the small setup card only.
    private static func pixels(_ data: Data) throws -> [UInt8] {
        guard let source = CGDataProvider(data:data as CFData),
              let document = CGPDFDocument(source), document.numberOfPages == 1,
              let page = document.page(at:1), page.rotationAngle == 0,
              page.getBoxRect(.mediaBox) == CGRect(x:0,y:0,width:440,height:282),
              page.getBoxRect(.cropBox) == page.getBoxRect(.mediaBox),
              let context = CGContext(data:nil,width:880,height:564,bitsPerComponent:8,bytesPerRow:880,
                                      space:CGColorSpaceCreateDeviceGray(),bitmapInfo:CGImageAlphaInfo.none.rawValue),
              let buffer = context.data else {
            throw Problem(L("Bitte verwende die unveränderte Signaturkarte."))
        }
        context.scaleBy(x:2,y:2)
        context.setFillColor(gray:1,alpha:1)
        context.fill(page.getBoxRect(.mediaBox))
        context.drawPDFPage(page)
        return Array(UnsafeBufferPointer(start:buffer.assumingMemoryBound(to:UInt8.self),count:880*564))
    }

    private static func bounds(of stroke: Stroke, in card: Document, original: [UInt8]) throws -> CGRect {
        var stream = card.editableStream(stroke.index)
        stream.replaceSubrange(stroke.range.location..<NSMaxRange(stroke.range),with:Data(" ".utf8))
        // render mutates its qpdf instance. Start from the original bytes on each pass.
        guard let bytes = InkPDF(data:card.input).render([NSNumber(value:stroke.index):stream]) else {
            throw Problem(L("Die Signaturkarte konnte nicht gelesen werden."))
        }
        let without = try pixels(bytes)
        var box = CGRect.null
        for i in original.indices where Int(without[i]) - Int(original[i]) > 32 {
            box = box.union(CGRect(x:CGFloat(i%880)/2,y:CGFloat(563-i/880)/2,width:0.5,height:0.5))
        }
        guard !box.isEmpty else { return .null }
        // A clipped fragment can fit a field even when the full outline would not.
        // Check that the complete normalized preview overlaps the visible ink.
        let shape = stroke.shape.boundingBoxOfPath
        guard !shape.isEmpty,
              let mask = CGContext(data:nil,width:880,height:564,bitsPerComponent:8,bytesPerRow:880,
                                   space:CGColorSpaceCreateDeviceGray(),bitmapInfo:CGImageAlphaInfo.none.rawValue),
              let pixels = mask.data?.assumingMemoryBound(to:UInt8.self) else { return .null }
        // Preserve Preview's aspect ratio. Each measured extent can be off by
        // one point because both ends were rounded to half-point pixels.
        let lower = max((box.width-1)/shape.width, (box.height-1)/shape.height)
        let upper = min((box.width+1)/shape.width, (box.height+1)/shape.height)
        // Tapered tips can disappear below the sampling threshold. Allow for
        // that loss here and check actual ink coverage independently below.
        guard lower <= upper * 1.20 else { return .null }
        let scale = (lower+upper)/2
        mask.scaleBy(x:2,y:2)
        mask.translateBy(x:box.midX,y:box.midY)
        mask.scaleBy(x:scale,y:scale)
        mask.translateBy(x:-shape.midX,y:-shape.midY)
        mask.addPath(stroke.shape)
        mask.setFillColor(gray:1,alpha:1)
        mask.fillPath()
        var total = 0, covered = 0
        // Up to a point of tolerance for rasterization at the field edges.
        let nearby = (-2...2).flatMap { y in (-2...2).map { x in y*880+x } }
        for i in original.indices where pixels[i] > 32 {
            total += 1
            if nearby.contains(where: { delta in
                let j = i + delta
                return original.indices.contains(j) && Int(without[j]) - Int(original[j]) > 32
            }) { covered += 1 }
        }
        return total > 0 && covered * 10 >= total * 9 ? box : .null
    }

    static func enroll(_ snapshot: Data, includeInitials: Bool, existing: StoredProfile?) throws -> StoredProfile {
        let card = try Document(data:snapshot)
        let addingOnly = existing?.preview != nil
        let expected = (addingOnly ? 0 : 1) + (includeInitials ? 1 : 0)
        let hint = addingOnly ? L("Setze nur das Kürzel ins rechte Feld und sichere erneut.")
            : includeInitials ? L("Setze links eine Unterschrift und rechts ein Kürzel ein. Sichere dann erneut.")
            : L("Setze nur deine Unterschrift in das linke Feld und sichere erneut.")
        guard expected > 0, card.strokes.count == expected else { throw Problem(hint) }
        let original = try pixels(card.input)
        var signature: Stroke?
        var initials: Stroke?
        for stroke in card.strokes {
            let box = try bounds(of:stroke,in:card,original:original)
            guard !box.isEmpty else { throw Problem(hint) }
            if !addingOnly, signature == nil, signatureField.insetBy(dx:-2,dy:-2).contains(box) {
                signature = stroke
            } else if includeInitials, initials == nil, initialsField.insetBy(dx:-2,dy:-2).contains(box) {
                initials = stroke
            } else { throw Problem(hint) }
        }
        var profile: StoredProfile
        if let signature {
            if let existing, !signature.matches(existing.hashes) {
                throw Problem(L("Diese Form passt nicht zum Profil. Verwende dieselbe gespeicherte Unterschrift aus Vorschau."))
            }
            profile = try StoredProfile(signature)
        } else if addingOnly, let existing {
            profile = existing
        } else { throw Problem(hint) }
        if let initials {
            guard !initials.matches(profile.hashes) else {
                throw Problem(L("Wähle für das Kürzel eine andere Form als für die Unterschrift."))
            }
            let mark = try StoredProfile(initials,compact:true)
            guard let preview = mark.preview else { throw Problem(L("Vorschaubild fehlt.")) }
            profile.initials = .init(hashes:mark.hashes,preview:preview)
        }
        return profile
    }

    static func validateSnapshot(_ snapshot: Data, at file: URL) throws {
        guard let current = try? Data(contentsOf:file), current == snapshot else {
            throw Problem(L("Die Karte wurde geändert. Bitte prüfe die neue Form."))
        }
    }

    // Preview edits PDFs in a user-selected location in place. It duplicates
    // files in our private container before the first change.
    static func create(at file: URL, darkMode: Bool = false, includeInitials: Bool = false,
                       addingOnly: Bool = false) throws -> Session {
        let blank = try data(darkMode: darkMode, includeInitials: includeInitials, addingOnly: addingOnly)
        do {
            try blank.write(to: file, options: .withoutOverwriting)
        } catch CocoaError.fileWriteFileExists {
            throw Problem(L("Diese Datei existiert schon. Wähle einen neuen Namen oder öffne die gespeicherte Karte."))
        }
        return try Session(file)
    }

    // Both new and imported cards belong to the user. Never delete them or
    // persist an access bookmark. Keep the exact snapshot shown for confirmation.
    final class Session {
        let url: URL
        private let scoped: Bool
        private(set) var snapshot: Data
        private var pending: Data?

        init(_ file: URL) throws {
            guard file.isFileURL, file.pathExtension.lowercased() == "pdf" else {
                throw Problem(L("Bitte eine PDF-Datei wählen."))
            }
            let access = file.startAccessingSecurityScopedResource()
            do {
                snapshot = try Data(contentsOf: file)
            } catch {
                if access { file.stopAccessingSecurityScopedResource() }
                throw error
            }
            url = file
            scoped = access
        }

        deinit {
            if scoped { url.stopAccessingSecurityScopedResource() }
        }

        func savedChanges() -> Bool {
            guard let data = try? Data(contentsOf: url), !data.isEmpty, data != snapshot else {
                pending = nil
                return false
            }
            guard data == pending else { pending = data; return false }
            snapshot = data
            pending = nil
            return true
        }
    }
}
