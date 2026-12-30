#import "Bridge.h"
#include <map>
#include <qpdf/QPDF.hh>
#include <qpdf/QPDFPageObjectHelper.hh>
#include <qpdf/QPDFWriter.hh>
#include <qpdf/Buffer.hh>
@implementation InkPDF {
    QPDF pdf;
    NSData *source;
    std::vector<QPDFObjectHandle> refs;
}
- (instancetype)initWithData:(NSData *)data {
    self=[super init];
    if (!self) return nil;
    _problem=@""; _streams=@[]; _streamRotations=@[]; _pageStreams=@[]; source=[data copy];
    try {
        pdf.setSuppressWarnings(true);
        pdf.setAttemptRecovery(false);
        pdf.processMemoryFile("PDF", (const char *)source.bytes, source.length);
        if(pdf.isEncrypted()){_problem=@"Geschützte PDFs werden übersprungen.";return self;}
        for(auto obj:pdf.getAllObjects()){
            if(obj.isDictionary() && (obj.hasKey("/ByteRange") || obj.getKey("/Type").isNameAndEquals("/Sig"))){
                _problem=@"Dieses PDF ist digital signiert und bleibt unverändert.";return self;
            }
        }
        NSMutableArray *a=[NSMutableArray array];
        NSMutableArray *rotations=[NSMutableArray array];
        NSMutableArray *pages=[NSMutableArray array];
        std::map<QPDFObjGen,NSUInteger> seen;
        size_t total=0;
        for(auto page:pdf.getAllPages()){
            auto rotate=QPDFPageObjectHelper(page).getAttribute("/Rotate",false);
            int degrees=rotate.isInteger() ? (rotate.getIntValue()%360+360)%360 : 0;
            // One page can use several streams. The same stream can also appear on multiple pages.
            NSMutableArray *indices=[NSMutableArray array];
            [pages addObject:indices];
            for(auto stream:page.getPageContents()){
                auto [entry, inserted]=seen.emplace(stream.getObjGen(),a.count);
                [indices addObject:@(entry->second)];
                if(!inserted) continue;
                auto b=stream.getStreamData();
                total+=b->getSize();
                if(total>128*1024*1024) throw std::runtime_error("limit");
                [a addObject:[NSData dataWithBytes:b->getBuffer() length:b->getSize()]];
                [rotations addObject:@(degrees)];
                refs.push_back(stream);
            }
        }
        _streams=[a copy]; _streamRotations=[rotations copy]; _pageStreams=[pages copy];
    } catch (...) { _problem=@"Das PDF ist beschädigt, geschützt oder zu komplex."; }
    return self;
}
- (NSData *)render:(NSDictionary<NSNumber *,NSData *> *)changes {
    try {
        for(NSNumber *i in changes){
            NSData *v=changes[i];
            refs.at(i.unsignedIntegerValue).replaceStreamData(std::string((const char *)v.bytes,v.length),QPDFObjectHandle::newNull(),QPDFObjectHandle::newNull());
        }
        // Drop document properties and XMP on the new copy only. qpdf writes
        // a fresh file without the now unreferenced metadata streams.
        pdf.getTrailer().removeKey("/Info");
        for (auto obj : pdf.getAllObjects()) {
            if (obj.isStream()) obj = obj.getDict();
            if (obj.isDictionary()) obj.removeKey("/Metadata");
        }
        QPDFWriter writer(pdf);
        writer.setPreserveUnreferencedObjects(false);
        writer.setOutputMemory(); writer.write();
        auto b=writer.getBufferSharedPointer();
        return [NSData dataWithBytes:b->getBuffer() length:b->getSize()];
    } catch (...) { return nil; }
}
@end
