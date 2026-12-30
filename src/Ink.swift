import AppKit
import CryptoKit
import Security
import PDFKit

struct Problem: LocalizedError {
    let message: String
    init(_ s: String) { message=s }
    var errorDescription: String? { message }
}

struct StoredProfile: Codable {
    struct Initials: Codable {
        let hashes: Set<Data>
        let preview: Data
    }
    // Missing in earlier versions. Keep the signature fields at their original keys.
    var initials: Initials? = nil
    let hashes:Set<Data>
    let preview:Data?
    var image:NSImage? {preview.flatMap { NSImage(data:$0) }}
    // Reuse the alpha of existing profiles without rewriting the user's Keychain item.
    func image(in ink: Ink) -> NSImage? {
        Self.tinted(image, with: ink.color)
    }
    func initialsImage(in ink: Ink, active: Bool = true) -> NSImage? {
        Self.tinted(initials.flatMap { NSImage(data: $0.preview) }, with: active ? ink.color : .gray)
    }
    private static func tinted(_ image: NSImage?, with color: NSColor) -> NSImage? {
        guard let image else { return nil }
        return NSImage(size: image.size, flipped: false) { rect in
            image.draw(in: rect)
            color.setFill()
            rect.fill(using: .sourceIn)
            return true
        }
    }
    static func decode(_ data:Data) throws -> StoredProfile {
        let decoder=JSONDecoder()
        if let current=try? decoder.decode(Self.self,from:data) {return current}
        return StoredProfile(hashes:try decoder.decode(Set<Data>.self,from:data),preview:nil)
    }
}

extension StoredProfile {
    init(_ stroke:Stroke, compact: Bool = false) throws {
        // Render the initials at print resolution. The alpha mask is the only stamp source.
        let width = compact ? 408 : 320
        let height = compact ? 264 : 88
        guard let bitmap=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:width,pixelsHigh:height,
            bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,
            bytesPerRow:0,bitsPerPixel:0),let c=NSGraphicsContext(bitmapImageRep:bitmap)?.cgContext else {
            throw Problem(L("Vorschaubild konnte nicht erstellt werden."))
        }
        c.clear(CGRect(x:0,y:0,width:width,height:height))
        let bounds=stroke.shape.boundingBox
        let scale=min(CGFloat(width-8)/bounds.width,CGFloat(height-8)/bounds.height)
        c.translateBy(x:CGFloat(width)/2,y:CGFloat(height)/2);c.scaleBy(x:scale,y:scale)
        c.translateBy(x:-bounds.midX,y:-bounds.midY)
        c.addPath(stroke.shape);c.setFillColor(Ink.royal.color.cgColor);c.fillPath()
        guard let png=bitmap.representation(using:.png,properties:[:]) else {
            throw Problem(L("Vorschaubild konnte nicht gespeichert werden."))
        }
        self.init(hashes:stroke.hashes,preview:png)
    }
}

enum Profile {
    static let query: [String:Any] = [
        kSecClass as String:kSecClassGenericPassword,
        kSecAttrService as String:"app.unterschriftblau.profile.v2",
        kSecAttrAccount as String:"preview",
        // Use the local login keychain and its app ACL. This Developer ID
        // distribution has no provisioned Data Protection access group.
        kSecUseDataProtectionKeychain as String:false,
        kSecAttrSynchronizable as String:false
    ]
    // A non-empty JSON null replaces the entire value when macOS permits
    // updating a legacy item but refuses to remove its container.
    private static let emptyValue = Data("null".utf8)

    private static func value(matching identity: [String: Any]) throws -> Data? {
        var request = identity
        request[kSecReturnData as String] = true
        var item: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess else { throw keychainError(status) }
        guard let data = item as? Data else { throw Problem(L("Schlüsselbund konnte nicht gelesen werden.")) }
        return data
    }

    static func read(matching identity: [String: Any] = query) throws -> StoredProfile? {
        guard let data = try value(matching: identity), data != emptyValue else { return nil }
        return try StoredProfile.decode(data)
    }

    static func save(_ profile: StoredProfile, matching query: [String: Any] = Profile.query) throws {
        let values=[kSecValueData as String:try JSONEncoder().encode(profile)]
        var status=SecItemUpdate(query as CFDictionary,values as CFDictionary)
        if status == errSecItemNotFound {
            var q=query; q[kSecValueData as String]=values[kSecValueData as String]
            status=SecItemAdd(q as CFDictionary,nil)
        }
        guard status == errSecSuccess else { throw Problem(L("Speichern im Schlüsselbund fehlgeschlagen.")) }
    }
    static func deleteIfConfirmed(_ response:NSApplication.ModalResponse,
                                  remove:() throws -> Void) rethrows -> Bool {
        guard response == .alertSecondButtonReturn else {return false}
        try remove()
        return true
    }
    private static func keychainError(_ status: OSStatus) -> Problem {
        let reason = SecCopyErrorMessageString(status, nil) as String? ?? L("Zugriff fehlgeschlagen.")
        return Problem(L("Schlüsselbund (%d) · %@", status, reason))
    }

    static func checkDeletion(_ status: OSStatus, remaining: OSStatus) throws {
        if remaining == errSecItemNotFound { return }
        if status != errSecSuccess && status != errSecItemNotFound { throw keychainError(status) }
        guard remaining == errSecSuccess else { throw keychainError(remaining) }
        throw Problem(L("Das Profil ist weiterhin im Schlüsselbund vorhanden."))
    }

    static func clear() throws {
        try deleteItem(matching: query)
    }

    static func deleteItem(matching identity: [String: Any],
                           delete: (CFDictionary) -> OSStatus = SecItemDelete,
                           update: (CFDictionary, CFDictionary) -> OSStatus = SecItemUpdate) throws {
        // Resolve the same local item as read(), then delete only that specific record.
        var lookup = identity
        lookup[kSecReturnPersistentRef as String] = true
        lookup[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let found = SecItemCopyMatching(lookup as CFDictionary, &result)
        if found == errSecItemNotFound { return }
        guard found == errSecSuccess else { throw keychainError(found) }
        guard let reference = result as? Data, !reference.isEmpty else {
            throw Problem(L("Der Schlüsselbundeintrag konnte nicht eindeutig bestimmt werden."))
        }
        // On macOS kSecMatchItemList limits both writes to the resolved item.
        var item = identity
        item[kSecMatchItemList as String] = [reference]
        let status = delete(item as CFDictionary)
        let remaining = SecItemCopyMatching(lookup as CFDictionary, &result)
        if status == errSecInvalidOwnerEdit, remaining == errSecSuccess,
           result as? Data == reference {
            // Only replace the payload. Never change the owner or access controls.
            let values = [kSecValueData as String: emptyValue]
            let changed = update(item as CFDictionary, values as CFDictionary)
            if changed == errSecInvalidOwnerEdit,
               let service = identity[kSecAttrService as String] as? String,
               let account = identity[kSecAttrAccount as String] as? String {
                throw Problem(L("macOS blockiert das Löschen (−25244). Suche in der Schlüsselbundverwaltung nach „%@“. Entferne nur den Eintrag mit dem Account „%@“ und starte Königsblau neu.", service, account))
            }
            guard changed == errSecSuccess || changed == errSecItemNotFound else {
                throw keychainError(changed)
            }
            if let stored = try value(matching: identity), stored != emptyValue {
                throw Problem(L("Das Profil ist weiterhin im Schlüsselbund vorhanden."))
            }
            return
        }
        try checkDeletion(status, remaining: remaining)
    }
}

enum Ink: Int, CaseIterable {
    // Keep the numeric values used by previous releases.
    case royal = 0, ocean = 1, midnight = 2

    static func saved(in defaults: UserDefaults) -> Ink {
        guard let value = defaults.object(forKey:"ink") as? Int else { return .royal }
        return Ink(rawValue:value) ?? .royal
    }

    func save(in defaults: UserDefaults) {
        defaults.set(rawValue,forKey:"ink")
    }

    var title:String { [L("Königsblau"),L("Türkisblau"),L("Blauschwarz")][rawValue] }
    func labelColor(for appearance: NSAppearance) -> NSColor {
        guard appearance.usesDarkColors else { return color }
        return color.blended(withFraction: 0.50, of: .white) ?? .labelColor
    }
    var fileSuffix: String {
        switch self {
        case .royal: return "_sig_blue"
        case .ocean: return "_sig_turquoise"
        case .midnight: return "_sig_dark_blue"
        }
    }
    var rgb:[Double] { [[65,105,225],[0,119,157],[39,64,97]][rawValue].map{$0/255} }
    var color:NSColor {NSColor(srgbRed:rgb[0],green:rgb[1],blue:rgb[2],alpha:1)}
}
struct Stroke {
    let index:Int, range:NSRange, path:String, shape:CGPath, hashes:Set<Data>
    private let rotatedHashes: [Set<Data>]
    init?(_ path:String, _ index:Int, _ range:NSRange, pageRotations:[Int] = []) {
        var numbers=[Double](), coords=[Double](), ops=""
        let p=CGMutablePath()
        for word in path.split(whereSeparator:{$0.isWhitespace}) {
            if let n=Double(word), n.isFinite, abs(n)<100000 {
                numbers.append(n); coords.append(n)
                if numbers.count>6 {return nil}
                continue
            }
            func point(_ i:Int)->CGPoint { CGPoint(x:numbers[i],y:numbers[i+1]) }
            switch (word,numbers.count) {
            case ("m",2): p.move(to:point(0))
            case ("l",2): p.addLine(to:point(0))
            case ("c",6): p.addCurve(to:point(4),control1:point(0),control2:point(2))
            case ("h",0): p.closeSubpath()
            default:return nil
            }
            ops+=word; numbers.removeAll(keepingCapacity:true)
        }
        let b=p.boundingBox
        guard numbers.isEmpty,ops.first=="m",ops.filter({$0=="c"}).count>=4,
              b.width>5,b.height>2,coords.count>=32 else {return nil}
        // Preview may store an upright signature in rotated page coordinates.
        // Only rotate the comparison samples. The PDF path stays in its original space.
        func fingerprints(rotation: Int) -> Set<Data> {
            let samples: [Double] = (0..<96).map { k in
                let i = k * (coords.count - 1) / 95
                let x = coords[i - i % 2]
                let y = coords[i - i % 2 + 1]
                let horizontal = i % 2 == 0
                switch rotation {
                case 90: return horizontal ? (y-b.minY)/b.height : (b.maxX-x)/b.width
                case 180: return horizontal ? (b.maxX-x)/b.width : (b.maxY-y)/b.height
                case 270: return horizontal ? (b.maxY-y)/b.height : (x-b.minX)/b.width
                default: return horizontal ? (x-b.minX)/b.width : (y-b.minY)/b.height
                }
            }
            // Multiple offset grids tolerate decimal rounding when Preview resizes a path.
            var result = Set<Data>()
            for j in 0..<16 {
                var bytes = Data(ops.utf8)
                bytes.append(UInt8(j))
                for v in samples {
                    bytes.append(UInt8(clamping:Int(floor(v*128+Double(j)/16))))
                }
                result.insert(Data(SHA256.hash(data:bytes)))
            }
            return result
        }
        self.path=path; self.index=index; self.range=range; shape=p
        hashes = fingerprints(rotation: 0)
        rotatedHashes = pageRotations.filter { [90,180,270].contains($0) }.map { fingerprints(rotation:$0) }
    }
    func matches(_ profile: Set<Data>) -> Bool {
        hashes.intersection(profile).count >= 3 || rotatedHashes.contains { $0.intersection(profile).count >= 3 }
    }
    func blue(_ ink:Ink)->Data {
        let b=shape.boundingBox
        var text="q \(ink.rgb.map{String($0)}.joined(separator:" ")) rg \(path) f \(path) W n "
        func f(_ x:Double)->String {String((x*10000).rounded()/10000)}
        for i in 0..<8600 {
            let big=i<1600
            let x=Double.random(in:b.minX...b.maxX), y=Double.random(in:b.minY...b.maxY)
            guard shape.contains(CGPoint(x:x,y:y)) else {continue}
            let t=Double.random(in:big ? -0.10...0.24 : 0.22...0.85)
            let rx=Double.random(in:big ? 0.12...0.65 : 0.015...0.075)
            let ry=Double.random(in:big ? 0.10...0.45 : 0.035...0.18)
            let rgb=ink.rgb.map{f(max(0,$0+(1-$0)*t))}.joined(separator:" ")
            text+="q \(rgb) rg \(f(rx)) 0 0 \(f(ry)) \(f(x)) \(f(y)) cm 1 0 m 1 .552 .552 1 0 1 c -.552 1 -1 .552 -1 0 c -1 -.552 -.552 -1 0 -1 c .552 -1 1 -.552 1 0 c f Q "
        }
        return Data((text+"Q").utf8)
    }
}

struct SavedPage: Hashable, Identifiable {
    let file: URL
    let number, total, signatures: Int
    let ink: Ink
    var initials: Int = 0
    var addedInitials = false
    var id: Self { self }

    func thumbnail(size: CGFloat) -> NSImage? {
        guard let doc = PDFDocument(url: file), let page = doc.page(at: number-1) else { return nil }
        return page.thumbnail(of: NSSize(width: size, height: size), for: .cropBox)
    }
}

private enum InitialStamp {
    // A PDF stencil paints just the transparent preview's ink. No background
    // rectangle, signature matching, account identifiers or external resources.
    static func stencil(_ mark: StoredProfile.Initials, ink: Ink) throws -> Data {
        guard let image=NSBitmapImageRep(data:mark.preview)?.cgImage,
              image.width <= 1024, image.height <= 1024,
              let ctx=CGContext(data:nil,width:image.width,height:image.height,bitsPerComponent:8,
                                bytesPerRow:image.width,space:CGColorSpaceCreateDeviceGray(),
                                bitmapInfo:CGImageAlphaInfo.none.rawValue),
              let bytes=ctx.data?.assumingMemoryBound(to:UInt8.self) else { throw Problem(L("Vorschaubild fehlt.")) }
        let box=CGRect(x:0,y:0,width:image.width,height:image.height)
        ctx.setFillColor(gray:1,alpha:1)
        ctx.fill(box)
        ctx.draw(image,in:box)
        let rgb=ink.rgb.map{String($0)}.joined(separator:" ")
        // ASCIIHex keeps arbitrary bitmap bytes from being interpreted as PDF operators.
        var payload=Data(("/KBInitials BMC\n\(rgb) rg\nBI /W \(image.width) /H \(image.height) /IM true /BPC 1 /D [1 0] /F /AHx ID\n").utf8)
        let digits=Array("0123456789ABCDEF".utf8)
        for row in 0..<image.height {
            for x in stride(from:0,to:image.width,by:8) {
                var value=0
                for b in 0..<8 where x+b < image.width && bytes[row*image.width+x+b] < 206 {
                    value |= 128 >> b
                }
                payload.append(digits[value >> 4])
                payload.append(digits[value & 15])
            }
        }
        payload.append(Data(">\nEI\nEMC\nQ\n".utf8))
        return payload
    }

    // Only standalone labels and short field captions, not occurrences in prose.
    static func hasCaption(_ text: String?) -> Bool {
        guard let text else {return false}
        let label = #"(?im)^[\t _.,:/–—-]*(?:(?:ort|place)[, /]+)?(?:(?:datum|date)[, /]+)?(?:(?:applicant|customer|client|authorized|employee|witness|buyer|seller)[ \t]+)?(?:unterschrift(?:en)?|signature(?:s)?|sign here)(?:[ \t]+(?:(?:des|der|von|of)[ \t]+[^\r\n.:]{1,45}|auftraggeber(?:in)?|auftragnehmer(?:in)?|kunde|kundin|mitarbeiter(?:in)?|käufer(?:in)?|verkäufer(?:in)?))?[\t _.,:/–—-]*$"#
        return text.range(of:label,options:.regularExpression) != nil
    }

    static func placement(_ page: PDFPage) throws -> String {
        let box=page.bounds(for:.cropBox).intersection(page.bounds(for:.mediaBox))
        guard !box.isEmpty, !box.isInfinite, page.rotation % 90 == 0 else { throw Problem(L("PDF-Prüfung fehlgeschlagen.")) }
        // Work in the visible crop box. Transform a unit image in the viewer's
        // bottom-right corner back into the unrotated PDF coordinate system.
        let size=min(1,min(box.width,box.height)/120)
        let w=42*size,h=w*88/136,m=18*size
        let matrix:[CGFloat]
        switch (page.rotation % 360 + 360) % 360 {
        case 90: matrix=[0,w,-h,0,box.maxX-m,box.maxY-m-w]
        case 180: matrix=[-w,0,0,-h,box.minX+m+w,box.maxY-m]
        case 270: matrix=[0,-w,h,0,box.minX+m,box.minY+m+w]
        default: matrix=[w,0,0,h,box.maxX-m-w,box.minY+m]
        }
        return matrix.map{String(format:"%.5f",Double($0))}.joined(separator:" ")
    }
}

final class Document {
    let pdf:InkPDF, input:Data
    var strokes=[Stroke]()
    convenience init(_ url:URL) throws {
        guard url.isFileURL, url.pathExtension.lowercased()=="pdf" else {throw Problem(L("Bitte eine PDF-Datei wählen."))}
        try self.init(data: Data(contentsOf:url))
    }
    init(data: Data) throws {
        input=data
        pdf=InkPDF(data:input)
        if !pdf.problem.isEmpty {throw Problem(L(pdf.problem))}
        // Preview sometimes shares the color space between several drawings.
        // Replace only the filled path, preserving the surrounding graphics state.
        let color = #"(?<!\S)/Cs[0-9]+\s+cs\s+0(?:\.0+)?\s+sc\s+"#
        let fill = #"(([0-9.+\-\smlch]++)f)(?!\S)"#
        let first=try NSRegularExpression(pattern:color+fill)
        let next=try NSRegularExpression(pattern:#"\s+(?:0(?:\.0+)?\s+sc\s+)?"#+fill)
        for (i,stream) in pdf.streams.enumerated() {
            let text=String(decoding:stream.map{ $0<128 ? $0 : 127 },as:UTF8.self)
            let rotations = pdf.streamRotations[i].map(\.intValue)
            for start in first.matches(in:text,range:NSRange(location:0,length:stream.count)) {
                // Subsequent fills inherit the same black ink only while no
                // intervening operator changes graphics state.
                var current:NSTextCheckingResult? = start
                while let m = current {
                    if m.range.length<500000, let r=Range(m.range(at:2),in:text),
                       let stroke=Stroke(String(text[r]),i,m.range(at:1),pageRotations:rotations) {
                        strokes.append(stroke)
                    }
                    let end=NSMaxRange(m.range)
                    current=next.firstMatch(in:text,options:.anchored,range:NSRange(location:end,length:stream.count-end))
                }
            }
        }
    }
    // Keep the original bridged NSData untouched across independent edits.
    func editableStream(_ index: Int) -> Data {
        Data([UInt8](pdf.streams[index]))
    }

    func convert(_ url:URL, profile:Set<Data>, initials:StoredProfile.Initials? = nil, addInitials:Bool = false, ink:Ink = .royal,
                 chooseFolder: ((URL) throws -> URL)? = nil) throws -> [SavedPage] {
        let stamp = addInitials ? initials : nil
        var signaturesByStream = [Int:Int]()
        var initialsByStream = [Int:Int]()
        let hits = strokes.filter { stroke in
            if stroke.matches(profile) {
                signaturesByStream[stroke.index,default:0] += 1
            } else if let initials, stroke.matches(initials.hashes) {
                initialsByStream[stroke.index,default:0] += 1
            } else { return false }
            return true
        }
        guard let before=PDFDocument(data:input), before.pageCount>0, before.pageCount==pdf.pageStreams.count else {
            throw Problem(L("PDF-Prüfung fehlgeschlagen."))
        }
        var placements=[NSNumber:String]()
        var pages=[(Int,Int,Int)]()
        let stampTag=Data("/KBInitials BMC".utf8)
        let inkTag=Data("/KBInk BMC".utf8)
        for (index,streams) in pdf.pageStreams.enumerated() {
            let n=streams.reduce(0){$0+(signaturesByStream[$1.intValue] ?? 0)}
            let m=streams.reduce(0){$0+(initialsByStream[$1.intValue] ?? 0)}
            // Recolor every matching mark, including ones on signature pages.
            // Only newly placed initials are gated by the switch.
            if n+m>0 { pages.append((index+1,n,m)); continue }
            guard stamp != nil, !pdf.signatureFields[index].boolValue,
                  !streams.contains(where:{
                      let data=pdf.streams[$0.intValue]
                      return data.range(of:stampTag) != nil || data.range(of:inkTag) != nil
                  }),
                  let page=before.page(at:index), !InitialStamp.hasCaption(page.string) else { continue }
            placements[NSNumber(value:index)]=try InitialStamp.placement(page)
            pages.append((index+1,0,1))
        }
        if pages.isEmpty, stamp != nil {throw Problem(L("Keine Seite für ein Kürzel frei und keine passende Unterschrift gefunden."))}
        if pages.isEmpty, initials != nil {throw Problem(L("Keine passende Unterschrift und kein passendes Kürzel gefunden."))}
        if pages.isEmpty, strokes.isEmpty {throw Problem(L("Keine passende Unterschrift gefunden. Füge in Apple Vorschau eine schwarze Unterschrift über „Unterschreiben“ ein und sichere das PDF mit ⌘S."))}
        if pages.isEmpty {throw Problem(L("Verwende genau die schwarze Unterschrift aus Apple Vorschau, die du auf der Signaturkarte benutzt hast."))}
        var changes=[NSNumber:Data]()
        for hit in hits.reversed() {
            let key=NSNumber(value:hit.index)
            var stream=changes[key] ?? editableStream(hit.index)
            let painted = Data("/KBInk BMC ".utf8) + hit.blue(ink) + Data(" EMC".utf8)
            stream.replaceSubrange(hit.range.location..<NSMaxRange(hit.range),with:painted)
            changes[key]=stream
        }
        let stencil = try !placements.isEmpty ? stamp.map { try InitialStamp.stencil($0,ink:ink) } : nil
        guard let data=pdf.render(changes,placements:placements,stamp:stencil ?? Data()),let after=PDFDocument(data:data),
              before.pageCount==after.pageCount, before.pageCount>0 else {throw Problem(L("PDF-Prüfung fehlgeschlagen."))}
        for i in 0..<before.pageCount {
            guard let a=before.page(at:i),let b=after.page(at:i),a.string==b.string,
                  a.bounds(for:.mediaBox).equalToApprox(b.bounds(for:.mediaBox)),a.rotation==b.rotation else {throw Problem(L("Text oder Seitenformat weicht ab."))}
        }
        let stem = url.deletingPathExtension().lastPathComponent + ink.fileSuffix
        let parent = url.deletingLastPathComponent()
        let file: URL
        do {
            file = try Self.save(data, stem: stem, in: parent)
        } catch let error as POSIXError where [.EPERM, .EACCES, .EROFS].contains(error.code) {
            guard let chooseFolder else { throw error }
            file = try Self.save(data, stem: stem, in: chooseFolder(parent))
        }
        return pages.map { SavedPage(file:file, number:$0.0, total:after.pageCount, signatures:$0.1, ink:ink, initials:$0.2, addedInitials:placements[NSNumber(value:$0.0-1)] != nil) }
    }

    // Create the file exclusively with private permissions before writing any PDF data.
    private static func save(_ data: Data, stem: String, in directory: URL) throws -> URL {
        for n in 1...9999 {
            let name = stem + (n == 1 ? "" : "_\(n)") + ".pdf"
            let file = directory.appendingPathComponent(name)
            let fd = open(file.path, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW | O_CLOEXEC, 0o600)
            if fd < 0 {
                let code = errno
                if code == EEXIST { continue }
                throw POSIXError(POSIXErrorCode(rawValue: code) ?? .EIO)
            }
            let handle = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
            do {
                try handle.write(contentsOf: data)
                try handle.close()
                return file
            } catch {
                try? handle.close()
                try? FileManager.default.removeItem(at: file)
                throw error
            }
        }
        throw Problem(L("Kein freier Dateiname gefunden."))
    }
}

extension CGRect {
    func equalToApprox(_ other:CGRect)->Bool {
        abs(minX-other.minX)<0.001 && abs(minY-other.minY)<0.001 && abs(maxX-other.maxX)<0.001 && abs(maxY-other.maxY)<0.001
    }
}
