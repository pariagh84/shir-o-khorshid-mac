import SwiftUI

/// The settings that the Android app keeps under "More options", with its defaults.
struct LionOptions: Codable, Equatable {
    var mode = "auto"
    var custom: [String] = ["OSSH", "TLS-OSSH", "FRONTED-MEEK-CDN-OSSH"]
    var edges = LionOptions.sharedEdges
    var sni = ""
    var beast = true
    var workers = 30
    var conduit = "auto"
    var patient = false

    static let modes: [(String, String, String)] = [
        ("auto", "Auto", "The app finds the best way. Good for most networks."),
        ("cdn", "CDN fronting", "Hides behind a CDN, on the addresses below."),
        ("direct", "Direct", "Straight to the servers, then through a CDN."),
        ("conduit", "Volunteer relays", "Through the devices of volunteers, called Conduit."),
        ("custom", "Custom", "Only the protocols you tick."),
    ]
    static let families: [(String, [(String, String)])] = [
        ("Direct", [("SSH", "Plain SSH"), ("OSSH", "Obfuscated SSH"), ("TLS-OSSH", "Looks like a website (TLS)"), ("QUIC-OSSH", "QUIC (over UDP)"), ("SHADOWSOCKS-OSSH", "Shadowsocks"),
                    ("UNFRONTED-MEEK-OSSH", "Web tunnel (HTTP)"), ("UNFRONTED-MEEK-HTTPS-OSSH", "Web tunnel (HTTPS)"), ("UNFRONTED-MEEK-SESSION-TICKET-OSSH", "Web tunnel (session ticket)")]),
        ("Domain fronted", [("FRONTED-MEEK-OSSH", "Over HTTPS"), ("FRONTED-MEEK-HTTP-OSSH", "Over HTTP"), ("FRONTED-MEEK-QUIC-OSSH", "Over QUIC")]),
        ("CDN fronted", [("FRONTED-MEEK-CDN-OSSH", "Over HTTPS"), ("FRONTED-MEEK-CDN-HTTP-OSSH", "Over HTTP"), ("FRONTED-MEEK-CDN-QUIC-OSSH", "Over QUIC")]),
        ("Volunteer relays", [("INPROXY-WEBRTC-OSSH", "Obfuscated SSH"), ("INPROXY-WEBRTC-TLS-OSSH", "Looks like a website (TLS)"), ("INPROXY-WEBRTC-QUIC-OSSH", "QUIC (over UDP)"), ("INPROXY-WEBRTC-SHADOWSOCKS-OSSH", "Shadowsocks")]),
    ]

    var usesCDN: Bool { mode == "custom" ? custom.isEmpty || custom.contains { $0.contains("-CDN-") } : mode != "conduit" }
    var edgeCount: Int { Set(edges.pieces.filter { $0.first?.isNumber == true && $0.contains(".") }).count }
    var summary: String {
        let name = Self.modes.first { $0.0 == mode }?.1 ?? "Auto"
        if mode == "custom" { return custom.isEmpty ? "Custom, nothing ticked" : "Custom, \(custom.count) protocol\(custom.count == 1 ? "" : "s")" }
        return usesCDN && edgeCount > 0 ? "\(name), \(edgeCount) CDN address\(edgeCount == 1 ? "" : "es")" : name
    }
    var command: [String: Any] { ["protocol": mode, "custom": custom, "edges": edges, "sni": sni, "beast": beast, "workers": workers, "conduit": conduit, "patient": patient] }

    static func load() -> LionOptions {
        UserDefaults.standard.data(forKey: "options").flatMap { try? JSONDecoder().decode(LionOptions.self, from: $0) } ?? LionOptions()
    }
    func save() {
        #if !SNAP
        UserDefaults.standard.set(try? JSONEncoder().encode(self), forKey: "options")
        #endif
    }

    /// Akamai addresses shared as tested by @Taziyanteam.
    static let sharedEdges = """
    104.64.188.5 104.64.169.82 104.64.166.188 104.64.181.109 104.64.181.102 104.64.167.213 104.64.166.190 104.64.163.21 104.64.177.36 104.64.170.42 \
    104.64.188.223 104.64.160.107 104.64.160.99 104.64.181.111 104.64.191.74 104.64.176.108 104.64.169.86 104.64.184.64 104.64.184.254 104.64.181.96 \
    104.64.169.116 104.64.169.16 104.64.184.29 104.64.184.166 104.64.169.121 104.64.190.229 104.64.189.35 104.64.184.7 104.64.174.188 104.64.185.96 \
    104.64.166.198 104.64.160.124 104.64.161.169 104.64.169.142 104.64.176.195 104.64.160.98 104.64.191.7 104.64.182.143 104.64.76.50 104.64.79.0 \
    104.64.161.107 104.64.65.184 104.64.68.35 104.64.91.126 104.64.65.53 104.64.77.11 104.64.161.83 104.64.72.25 104.64.73.146 104.64.77.94 \
    104.64.72.191 104.64.76.115 104.64.65.66 104.64.76.151 104.64.77.14 104.64.186.141 104.64.74.57 104.64.79.145 104.64.65.0 104.64.128.240 \
    104.64.43.235
    """
}

struct LionOptionsSheet: View {
    @ObservedObject var tunnel: Tunnel
    @Binding var o: LionOptions
    let reconnect: () -> Void
    @State private var before = LionOptions()
    @Environment(\.look) var look
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetHeader(title: "More options").padding([.horizontal, .top], 20).padding(.bottom, 14)
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    OptionGroup(title: "Connection protocol") {
                        VStack(spacing: 6) { ForEach(LionOptions.modes, id: \.0) { m in ChoiceRow(title: m.1, note: m.2, picked: o.mode == m.0) { withAnimation(.easeOut(duration: 0.2)) { o.mode = m.0 } } } }
                    }
                    if o.mode == "custom" { protocols }
                    if o.mode == "conduit" {
                        OptionGroup(title: "Which relays", note: "Auto tries the relays of Shir o Khorshid for two minutes, then public ones.") {
                            Tabs(choice: $o.conduit, names: [("auto", "Auto"), ("dedicated", "Shir o Khorshid"), ("public", "Public")])
                        }
                    }
                    if o.usesCDN { edges }
                    OptionGroup(title: "Speed") {
                        VStack(spacing: 6) {
                            SwitchRow(title: "Beast Mode", note: "Tries every protocol on every server at once.", on: $o.beast)
                            if o.beast { NumberRow(title: "Attempts at once", note: "30 is normal. More uses more data.", value: $o.workers, range: 5...100, step: 5) }
                            SwitchRow(title: "Slow network", note: "Waits much longer for every answer.", on: $o.patient)
                        }
                    }
                }.padding(.horizontal, 20).padding(.bottom, 20)
            }
            if tunnel.isOn && o != before {
                Button("Connect again with these options") { dismiss(); reconnect() }.buttonStyle(MainButton()).padding(16).background(look.surface)
            }
        }
        .frame(width: 440, height: 720).background(look.surface)
        .onAppear { before = o }
        .onChange(of: o) { $0.save() }
        .onDisappear { tunnel.send(["cmd": "stopTest"]) }
    }

    private var protocols: some View {
        ForEach(LionOptions.families, id: \.0) { title, list in
            OptionGroup(title: title) {
                VStack(alignment: .leading, spacing: 7) {
                    ForEach(list, id: \.0) { id, name in
                        Toggle(name, isOn: Binding(get: { o.custom.contains(id) }, set: { on in if on { o.custom.append(id) } else { o.custom.removeAll { $0 == id } } }))
                            .toggleStyle(.checkbox).tint(look.accent).font(.system(size: 13)).foregroundStyle(look.text)
                    }
                }.padding(12).frame(maxWidth: .infinity, alignment: .leading).background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(look.raised))
            }
        }
    }

    private var working: [String] { tunnel.test?.kind == "edges" && tunnel.test?.running == false ? (tunnel.test?.results ?? []).filter(\.ok).map(\.name) : [] }

    private var edges: some View {
        OptionGroup(title: "CDN edge IPs", note: "Paste addresses or ranges, even a whole message. They are tried before the built-in list, and dead ones are skipped.") {
            TextEditor(text: $o.edges).font(.system(size: 12.5, design: .monospaced)).foregroundStyle(look.text).scrollContentBackground(.hidden)
                .padding(8).frame(height: 116).background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(look.raised)).accessibilityLabel("CDN edge IPs")
            HStack(spacing: 8) {
                Button("Paste") { o.edges = NSPasteboard.general.string(forType: .string) ?? o.edges }
                if o.edges != LionOptions.sharedEdges { Button("Shared list") { o.edges = LionOptions.sharedEdges } }
                if !o.edges.isEmpty { Button("Clear") { o.edges = "" } }
                Spacer()
                Button(tunnel.test?.running == true ? "Stop" : "Test \(o.edgeCount)") {
                    tunnel.send(tunnel.test?.running == true ? ["cmd": "stopTest"] : ["cmd": "testEdges", "options": o.command])
                }.buttonStyle(SmallButton(strong: true)).disabled(o.edgeCount == 0)
            }.buttonStyle(SmallButton())
            if let t = tunnel.test, t.kind == "edges" {
                TestView(test: t, what: "addresses")
                if !working.isEmpty && working.count < o.edgeCount {
                    Button("Keep only the \(working.count) that work") { o.edges = working.joined(separator: " ") }.buttonStyle(SmallButton())
                }
            }
            Field(label: "SNI hostnames, optional", text: $o.sni, hint: "Empty: no name is sent", mono: true)
        }
    }
}
