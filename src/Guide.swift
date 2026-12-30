import AppKit
import SwiftUI

private extension Color {
    init(rgb:Int) {
        self.init(.sRGB, red:Double(rgb >> 16)/255, green:Double((rgb >> 8) & 255)/255, blue:Double(rgb & 255)/255)
    }
    static let ink=Color(rgb:0x1d2530), muted=Color(rgb:0x5a687a), accent=Color(rgb:0x007aff)
    static let stage=Color(rgb:0xe3edf8), hint=Color(rgb:0x94a3b8), step=Color(rgb:0x2563eb)
}

private let paper=LinearGradient(colors:[Color(rgb:0xf7fcff),Color(rgb:0xeef5fc)],startPoint:.top,endPoint:.bottom)

private struct Mark: Shape {
    func path(in rect:CGRect)->Path {
        var path=Path()
        path.move(to:.init(x:4,y:16.5))
        for c:[CGFloat] in [[6.5,10.5,9.2,6.5,10.8,6.5],[12.2,6.5,9.8,14.5,11.4,15.2],
                             [12.8,15.8,14.8,11.2,16.2,11.5],[17.4,11.8,16.8,14.8,18.4,14.8],
                             [19.3,14.8,20.1,14,20.8,13.2]] {
            path.addCurve(to:.init(x:c[4],y:c[5]),control1:.init(x:c[0],y:c[1]),control2:.init(x:c[2],y:c[3]))
        }
        return path
    }
}

final class SetupState: ObservableObject {
    @Published var waiting=false
    @Published var message=""
    @Published var playing=false
    let preview=NSWorkspace.shared.urlForApplication(withBundleIdentifier:"com.apple.Preview").map {
        NSWorkspace.shared.icon(forFile:$0.path)
    }
}

struct SetupView: View {
    @ObservedObject var state:SetupState
    let open:()->Void
    let cancel:()->Void
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var appeared=false
    @State private var hover=false
    @State private var overCard=false

    private var title: some View {
        VStack(spacing:12) {
            Mark().trim(from:0,to:appeared || reduce ? 1 : 0)
                .stroke(.white,style:StrokeStyle(lineWidth:2,lineCap:.round,lineJoin:.round))
                .frame(width:24,height:24).frame(width:42,height:42)
                .background(Color(rgb:0x277bf6),in:RoundedRectangle(cornerRadius:10))
                .shadow(color:Color(rgb:0x277bf6).opacity(0.25),radius:8,y:6)
                .accessibilityHidden(true)
            Text(state.waiting ? "Signaturkarte geöffnet" : "Unterschrift einrichten")
                .font(.system(size:28,weight:.bold)).tracking(-0.84).padding(.top,2)
            if state.message.isEmpty {
                VStack(spacing:2) {
                    Text(state.waiting ? "Setze deine Unterschrift in der Apple-Vorschau-App ein." : "Öffne die Signaturkarte in der Apple-Vorschau-App,")
                    HStack(spacing:4) {
                        Text(state.waiting ? "Sichere die Karte mit" : "setze deine Unterschrift ein und sichere mit")
                        Text("⌘S").font(.system(size:13,weight:.semibold)).foregroundColor(.ink)
                            .padding(.horizontal,6).frame(height:22).background(.white,in:RoundedRectangle(cornerRadius:5))
                            .overlay(RoundedRectangle(cornerRadius:5).stroke(Color.ink.opacity(0.14)))
                    }
                }.font(.system(size:15)).foregroundColor(.muted)
            } else {
                Text(state.message).multilineTextAlignment(.center).font(.system(size:14)).foregroundColor(.muted)
                    .frame(width:480,height:48)
            }
        }
    }

    private func step(_ number:Int,_ label:String)->some View {
        HStack(spacing:6) {
            Text(String(number)).font(.system(size:11,weight:.bold)).foregroundColor(.step)
                .frame(width:18,height:18).background(.white,in:Circle())
            Text(label).font(.system(size:12.5,weight:.medium)).foregroundColor(.muted)
        }
    }

    private var stage:some View {
        VStack(spacing:18) {
            VStack(spacing:0) {
                HStack(spacing:10) {
                    Text("Signaturkarte.pdf").font(.system(size:11,weight:.medium))
                    Spacer()
                    Image(systemName:"pencil.tip.crop.circle")
                    Image(systemName:"signature")
                }.font(.system(size:12)).foregroundColor(Color(rgb:0x2f6fd6))
                    .padding(.horizontal,12).frame(height:32).background(Color(rgb:0xdbe7f7))
                VStack(alignment:.leading,spacing:10) {
                    Text("Deine Signaturkarte").font(.system(size:13,weight:.bold))
                    Text(state.waiting ? "Warte auf die gespeicherte Karte …" : "Noch keine Unterschrift")
                        .font(.system(size:12,weight:.medium)).foregroundColor(.hint)
                        .frame(maxWidth:.infinity).frame(height:76)
                        .overlay(RoundedRectangle(cornerRadius:7).strokeBorder(Color(rgb:0x3b82f6),lineWidth:2))
                }.padding(.horizontal,20).padding(.top,16).padding(.bottom,18)
            }.frame(width:340).background(.white).clipShape(RoundedRectangle(cornerRadius:10))
                .overlay(RoundedRectangle(cornerRadius:10).strokeBorder(Color(rgb:0x2f6fd6).opacity(0.12)))
                .shadow(color:Color.ink.opacity(0.06),radius:12,y:8)
                .overlay(alignment:.bottomTrailing) {
                    if let icon=state.preview {
                        Image(nsImage:icon).resizable().frame(width:62,height:62)
                            .shadow(color:Color.ink.opacity(0.15),radius:10,y:5)
                            .offset(x:20,y:overCard && !reduce ? 10 : 14)
                            .accessibilityLabel("Apple Vorschau")
                    }
                }
            HStack(spacing:10) {
                step(1,"Öffnen")
                Text("→")
                step(2,"Unterschreiben")
                Text("→")
                step(3,"Mit ⌘S sichern")
            }.font(.system(size:11)).foregroundColor(.hint)
        }.padding(.top,24).padding(.bottom,22).frame(maxWidth:.infinity)
            .background(Color.stage,in:RoundedRectangle(cornerRadius:16))
            .onHover { overCard=$0 }.animation(.easeOut(duration:0.15),value:overCard)
    }

    var body:some View {
        VStack(spacing:0) {
            title
            Spacer(minLength:6)
            stage
            Spacer(minLength:6)
            Button(action:open) {
                Text(state.waiting ? "Zurück zur Signaturkarte" : "Signaturkarte in Vorschau öffnen")
                    .font(.system(size:15.5,weight:.medium)).foregroundColor(.white)
                    .frame(maxWidth:.infinity).frame(height:48)
                    .background(hover ? Color(rgb:0x0066d6) : Color.accent,in:Capsule())
                    .shadow(color:Color.accent.opacity(0.24),radius:6,y:4)
            }.keyboardShortcut(.defaultAction).onHover {hover=$0}
            HStack(spacing:22) {
                Button {state.playing=true} label:{
                    HStack(spacing:6) {
                        Image(systemName:"play.circle").font(.system(size:15))
                        Text("Kurzen Anleitungsfilm ansehen")
                    }
                }
                if state.waiting {Button("Abbrechen",action:cancel).keyboardShortcut(.cancelAction)}
            }.font(.system(size:13.5,weight:.medium)).foregroundColor(.muted).frame(height:28).padding(.top,12)
        }.padding(.horizontal,45).padding(.top,28).padding(.bottom,30)
            .foregroundColor(.ink).background(paper).buttonStyle(.plain)
            .onAppear {withAnimation(reduce ? nil : .easeOut(duration:0.65)){appeared=true}}
            .sheet(isPresented:$state.playing) {MovieView {state.playing=false}}
    }
}

// The same artwork is used for playback and the standalone MP4.
private final class FrameView:NSView {
    override var isFlipped:Bool {true}
    var step=0
    var progress:CGFloat=0
    override func draw(_ dirtyRect:NSRect) {
        let transform=NSAffineTransform()
        transform.scale(by:bounds.width/560)
        transform.concat()
        Film.draw(step,progress,step,Film.scenes.count)
    }
}
private struct Frame: NSViewRepresentable {
    let index:Int
    let progress:CGFloat
    func makeNSView(context:Context)->FrameView {FrameView()}
    func updateNSView(_ view:FrameView,context:Context) {
        view.step=index;view.progress=progress;view.needsDisplay=true
    }
}

struct MovieView: View {
    let close:()->Void
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var index=0
    @State private var running=false
    @State private var fraction:CGFloat=0
    @State private var started=Date()
    private var duration:Double {Double(Film.scenes[index].seconds)}
    private func seek(_ step:Int) {
        guard Film.scenes.indices.contains(step) else {return}
        index=step;fraction=running ? 0 : 0.94;started=Date()
    }
    private func toggle() {
        if !running {
            if fraction>=1 {index=0;fraction=0}
            else if fraction==0.94 {fraction=0}
            started=Date().addingTimeInterval(-Double(fraction)*duration)
        }
        running.toggle()
    }
    private func control(_ label:String,disabled:Bool=false,action:@escaping ()->Void)->some View {
        Button(action:action) {
            Text(label).font(.system(size:13.5,weight:.medium)).frame(maxWidth:.infinity).frame(height:38)
                .background(Color(rgb:0xe8ecef),in:Capsule())
        }.disabled(disabled).opacity(disabled ? 0.48 : 1)
    }
    var body: some View {
        VStack(alignment:.leading,spacing:16) {
            HStack {
                Text("BEISPIEL   /   \(index+1) VON \(Film.scenes.count)").font(.system(size:11,weight:.bold)).foregroundColor(.step)
                Spacer()
                Button(action:close) {
                    Image(systemName:"xmark").frame(width:28,height:28).background(Color(rgb:0xe8ecef),in:Circle())
                }.accessibilityLabel("Film schließen").keyboardShortcut(.cancelAction)
            }
            Frame(index:index,progress:fraction).frame(width:472,height:187)
                .clipShape(RoundedRectangle(cornerRadius:12)).accessibilityHidden(true)
            VStack(alignment:.leading,spacing:4) {
                Text(Film.scenes[index].title).font(.system(size:18,weight:.bold))
                Text(Film.scenes[index].caption).font(.system(size:14)).lineSpacing(3)
                    .foregroundColor(.muted).fixedSize(horizontal:false,vertical:true)
            }.frame(height:92,alignment:.top)
            HStack(spacing:10) {
                control("‹  Zurück",disabled:index==0){seek(index-1)}
                control(running ? "Pause" : fraction>=1 ? "Wiederholen" : "Abspielen",action:toggle).keyboardShortcut(.space,modifiers:[])
                control("Weiter  ›",disabled:index==Film.scenes.count-1){seek(index+1)}
            }
        }.padding(.horizontal,24).padding(.vertical,22).frame(width:520)
            .foregroundColor(.ink).buttonStyle(.plain).background(paper)
            .onAppear {running = !reduce;fraction=reduce ? 0.94 : 0;started=Date()}
            .onReceive(Timer.publish(every:1/30,on:.main,in:.common).autoconnect()) {now in
                guard running else {return}
                fraction=min(1,max(0,now.timeIntervalSince(started)/duration))
                if fraction>=1 {
                    if index+1<Film.scenes.count {seek(index+1)} else {running=false}
                }
            }
    }
}
