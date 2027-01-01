import SwiftUI

@main struct ShirOKhorshidApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject var tunnel = Tunnel(AppInfo(name: "Shir o Khorshid", port: 20810, arguments: psiphonArguments))
    var body: some Scene { MainWindow(title: "Shir o Khorshid", tunnel: tunnel) { LionHome(tunnel: tunnel) } }
}

let psiphonArguments = ["-psiphon", AppInfo.helper("psiphon-core"), "-psiphon-config", AppInfo.resource("psiphon-config.json"), "-psiphon-servers", AppInfo.resource("servers.txt")]

/// The colours of the Android app.
let lionLook = Look(bg: Color(0x111214), surface: Color(0x1B1D20), raised: Color(0x25282C), line: Color(0x2C2F34), text: Color(0xECEBE7), muted: Color(0x9D9B96),
                    accent: Color(0xE3B23C), onAccent: Color(0x2A1F05), good: Color(0x6FD08F), bad: Color(0xEF8A80), corner: 28)

/// The Android app's home screen: state on top, the emblem, the server card.
struct LionHome: View {
    @ObservedObject var tunnel: Tunnel
    @AppStorage("region") private var region = ""
    @State private var choosing = false
    @State private var sharing = false
    @State private var options = LionOptions.load()
    @State private var showOptions = false
    private let look = lionLook

    var body: some View {
        VStack(spacing: 0) {
            stateBlock.padding(.top, 52)
            Emblem(state: tunnel.state).frame(maxHeight: .infinity)
            card.padding(14)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(wash)
        .sheet(isPresented: $choosing) { RegionSheet(tunnel: tunnel, region: $region) { if tunnel.isOn { connect() } }.environment(\.look, look) }
        .sheet(isPresented: $sharing) { ShareSheet(tunnel: tunnel).environment(\.look, look) }
        .sheet(isPresented: $showOptions) { LionOptionsSheet(tunnel: tunnel, o: $options, reconnect: connect).environment(\.look, look) }
        .onAppear { tunnel.connectNow = connect }
        .modifier(Shell(tunnel: tunnel, look: look, width: 400, height: 790))
        .preferredColorScheme(.dark)
    }

    private func connect() { tunnel.connect(["mode": "psiphon", "region": region, "options": options.command]) }

    private var wash: some View {
        ZStack {
            look.bg
            RadialGradient(colors: [(tunnel.state == .connected ? look.good : look.accent).opacity(tunnel.state == .connected ? 0.20 : 0.13), .clear], center: UnitPoint(x: 0.5, y: 0.40), startRadius: 10, endRadius: 330)
        }
    }

    private var stateBlock: some View {
        VStack(spacing: 8) {
            HStack(spacing: 9) {
                Image(systemName: tunnel.state == .connected ? "lock.fill" : tunnel.state == .failed ? "exclamationmark.triangle.fill" : "lock.open.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(tunnel.state == .connected ? look.good : tunnel.state == .connecting ? look.accent : tunnel.state == .failed ? look.bad : look.muted)
                Text(tunnel.title).font(.system(size: 26, weight: .medium)).foregroundStyle(look.text)
            }
            Group {
                switch tunnel.state {
                case .connected: LiveStats(tunnel: tunnel)
                case .connecting: Text(tunnel.progress.isEmpty ? "Trying servers. This can take a few minutes" : tunnel.progress)
                case .failed: Text(tunnel.detail)
                case .off: Text("Your Mac is using its normal connection")
                }
            }
            .font(.system(size: 14)).foregroundStyle(look.muted).multilineTextAlignment(.center).frame(minHeight: 20).padding(.horizontal, 30)
        }.environment(\.look, look)
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(tunnel.state == .connected ? "Connected through" : tunnel.state == .connecting ? "Connecting to" : "Connect to").font(.system(size: 13)).foregroundStyle(look.muted).padding(.leading, 4)
            Button { choosing = true } label: {
                HStack(spacing: 12) {
                    Group {
                        if shown.isEmpty { Image(systemName: "bolt.fill").font(.system(size: 15, weight: .bold)).foregroundStyle(look.accent) } else { Text(shown.flag).font(.system(size: 22)) }
                    }.frame(width: 38, height: 30).background(RoundedRectangle(cornerRadius: 8).fill(shown.isEmpty ? look.accent.opacity(0.16) : .clear))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(shown.isEmpty ? "Best performance" : shown.countryName).font(.system(size: 17, weight: .medium)).foregroundStyle(look.text)
                        if tunnel.state == .connected { Text("Answers in \(tunnel.ping) ms").font(.system(size: 12)).foregroundStyle(look.muted) }
                    }
                    Spacer()
                    Text("Change").font(.system(size: 13, weight: .medium)).foregroundStyle(look.accent)
                }
            }.buttonStyle(RowButton())
            Tools(tunnel: tunnel, options: $showOptions)
            Choices(tunnel: tunnel, sharing: $sharing)
            ProgressLine(active: tunnel.state == .connecting, color: look.accent, track: look.line)
            Button(tunnel.state == .connected ? "Disconnect" : tunnel.state == .connecting ? "Cancel" : "Connect") { tunnel.isOn ? tunnel.disconnect() : connect() }
                .buttonStyle(MainButton(filled: !tunnel.isOn)).keyboardShortcut(.defaultAction)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: look.corner, style: .continuous).fill(look.surface))
        .overlay(RoundedRectangle(cornerRadius: look.corner, style: .continuous).strokeBorder(.white.opacity(0.06)))
        .environment(\.look, look)
    }
    private var shown: String { tunnel.state == .connected ? tunnel.country : region }
}

/// The lion and sun, with light turning behind it while connecting.
struct Emblem: View {
    let state: ConnectionState
    @Environment(\.accessibilityReduceMotion) private var still
    var body: some View {
        ZStack {
            TimelineView(.animation(minimumInterval: 1 / 30, paused: still || state != .connecting)) { t in
                Canvas { c, size in
                    let mid = CGPoint(x: size.width / 2 + 18, y: size.height / 2 - 4)
                    let turn = t.date.timeIntervalSinceReferenceDate * 0.35
                    for i in 0..<24 {
                        let a = Double(i) / 24 * 2 * .pi + turn, w = i.isMultiple(of: 2) ? 0.055 : 0.03
                        var ray = Path()
                        for (r, d) in [(112.0, -w), (172.0, -w * 0.35), (172.0, w * 0.35), (112.0, w)] {
                            let p = CGPoint(x: mid.x + r * cos(a + d), y: mid.y + r * sin(a + d))
                            ray.isEmpty ? ray.move(to: p) : ray.addLine(to: p)
                        }
                        ray.closeSubpath()
                        let pulse = state == .connecting ? 0.35 + 0.65 * max(0, sin(turn * 7 - Double(i) * 0.52)) : 1
                        c.fill(ray, with: .radialGradient(Gradient(colors: [Color(0xE3B23C, 0.55 * pulse), Color(0xE3B23C, 0)]), center: mid, startRadius: 108, endRadius: 172))
                    }
                }
            }
            .opacity(state == .connecting ? 1 : state == .connected ? 0.55 : 0.22)
            .animation(.easeInOut(duration: 0.8), value: state)
            Image(nsImage: NSImage(named: "lion") ?? NSImage()).resizable().scaledToFit().frame(width: 196)
                .saturation(state == .off || state == .failed ? 0.55 : 1).brightness(state == .off || state == .failed ? -0.12 : 0)
                .shadow(color: Color(0xE3B23C, state == .connected ? 0.35 : 0), radius: 26)
                .animation(.easeInOut(duration: 0.6), value: state)
        }.accessibilityHidden(true)
    }
}

/// A thin line that runs while connecting.
struct ProgressLine: View {
    let active: Bool
    let color, track: Color
    var body: some View {
        GeometryReader { g in
            TimelineView(.animation(paused: !active)) { t in
                let x = CGFloat(t.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1.5) / 1.5)
                ZStack(alignment: .leading) {
                    Capsule().fill(track)
                    Capsule().fill(color).frame(width: g.size.width * 0.3).offset(x: x * g.size.width * 1.3 - g.size.width * 0.3)
                }.clipShape(Capsule())
            }
        }.frame(height: 4).opacity(active ? 1 : 0).accessibilityHidden(true)
    }
}
