#import "Bridge.h"
#include <qpdf/QPDF.hh>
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
    _problem=@""; _streams=@[]; source=[data copy];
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
        std::set<QPDFObjGen> seen;
        size_t total=0;
        for(auto page:pdf.getAllPages()){
            for(auto stream:page.getPageContents()){
                if(!seen.insert(stream.getObjGen()).second) continue;
                auto b=stream.getStreamData();
                total+=b->getSize();
                if(total>128*1024*1024) throw std::runtime_error("limit");
                [a addObject:[NSData dataWithBytes:b->getBuffer() length:b->getSize()]];
                refs.push_back(stream);
            }
        }
        _streams=[a copy];
    } catch (...) { _problem=@"Das PDF ist beschädigt, geschützt oder zu komplex."; }
    return self;
}
- (NSData *)render:(NSDictionary<NSNumber *,NSData *> *)changes {
    try {
        for(NSNumber *i in changes){
            NSData *v=changes[i];
            refs.at(i.unsignedIntegerValue).replaceStreamData(std::string((const char *)v.bytes,v.length),QPDFObjectHandle::newNull(),QPDFObjectHandle::newNull());
        }
        QPDFWriter writer(pdf);
        writer.setOutputMemory(); writer.write();
        auto b=writer.getBufferSharedPointer();
        return [NSData dataWithBytes:b->getBuffer() length:b->getSize()];
    } catch (...) { return nil; }
}
@end
