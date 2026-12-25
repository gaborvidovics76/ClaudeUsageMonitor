// Help window: the guide and the author card.

import AppKit
import SwiftUI

struct HelpView: View {
    @State private var tab = 0

    var body: some View {
        VStack(spacing: 10) {
            TabView(selection: $tab) {
                GuideTab().tabItem { Text(tr("help.tab_guide")) }.tag(0)
                AuthorTab().tabItem { Text(tr("help.tab_author")) }.tag(1)
            }
        }
        .padding(14)
        .frame(minWidth: 640, minHeight: 600)
        .preferredColorScheme(.dark)
    }
}

/// The guide of the Mac app: one HTML text per language (help.guide_mac), with the website link
/// and the settings folder filled in.
func helpGuideHTML() -> String {
    var html = tr("help.guide_mac")
    let site = AppInfo.siteURL().absoluteString
    html = html.replacingOccurrences(of: "{site}", with: "<a href=\"\(site)\" style=\"color:#8fb0ff;\">\(AppInfo.siteLabel)</a>")
    html = html.replacingOccurrences(of: "{cfg}", with: AppInfo.supportDirectory.path)
    let style = "<style>body{font-family:-apple-system,system-ui;font-size:13px;color:#d6dbe8;background:#1b1e25;}"
        + "h2{color:#f0f3fa;font-size:15px;margin:14px 0 4px 0;} li{margin:3px 0;} code{color:#c9d6f3;} a{color:#8fb0ff;}</style>"
    return "<html><head><meta charset=\"utf-8\">\(style)</head><body>\(html)</body></html>"
}

private struct GuideTab: View {
    var body: some View {
        HTMLText(html: helpGuideHTML())
            .background(UI.cardBG)
            .cornerRadius(8)
            .padding(6)
    }
}

/// Renders simple HTML in a read-only NSTextView (links open in the browser).
struct HTMLText: NSViewRepresentable {
    let html: String

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSTextView.scrollableTextView()
        let tv = scroll.documentView as! NSTextView
        tv.isEditable = false
        tv.isSelectable = true
        tv.drawsBackground = true
        tv.backgroundColor = NSColor(red: 0x1b / 255, green: 0x1e / 255, blue: 0x25 / 255, alpha: 1)
        tv.textContainerInset = NSSize(width: 10, height: 10)
        tv.linkTextAttributes = [.foregroundColor: NSColor(red: 0x8f / 255, green: 0xb0 / 255, blue: 1, alpha: 1), .underlineStyle: 0]
        scroll.hasVerticalScroller = true
        scroll.drawsBackground = false
        update(tv)
        return scroll
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        if let tv = nsView.documentView as? NSTextView { update(tv) }
    }

    private func update(_ tv: NSTextView) {
        guard let data = html.data(using: .utf8),
              let attr = try? NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html,
                                                                       .characterEncoding: String.Encoding.utf8.rawValue],
                                                 documentAttributes: nil) else {
            tv.string = html
            return
        }
        if tv.attributedString() != attr { tv.textStorage?.setAttributedString(attr) }
    }
}

private struct AuthorTab: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(tr("help.official")).font(.system(size: 11, weight: .bold)).kerning(2).foregroundColor(UI.accent)
                Button { openURL(AppInfo.siteURL()) } label: {
                    Text(AppInfo.siteLabel).font(.system(size: 22, weight: .heavy)).foregroundColor(.white)
                }.buttonStyle(.plain)
                Text(tr("help.site_what")).foregroundColor(UI.text).fixedSize(horizontal: false, vertical: true)
                Button(tr("help.open_site")) { openURL(AppInfo.siteURL()) }
                    .buttonStyle(.borderedProminent).tint(UI.accent).padding(.top, 6)
            }
            .padding(EdgeInsets(top: 16, leading: 20, bottom: 18, trailing: 20))
            .background(LinearGradient(colors: [Color(red: 0x18 / 255, green: 0x20 / 255, blue: 0x33 / 255),
                                                Color(red: 0x1f / 255, green: 0x22 / 255, blue: 0x30 / 255)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(UI.accent, lineWidth: 2))
            .cornerRadius(14)

            Text("\(AppInfo.name) \u{b7} \(tr("help.version")) \(AppInfo.version)").font(.system(size: 16, weight: .bold)).foregroundColor(UI.bright)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) { Text(tr("help.made_by") + ":"); Text(AppInfo.author).bold() }
                Text(tr("help.free"))
                HStack(spacing: 8) {
                    Link(tr("help.source_code"), destination: AppInfo.siteURL(fragment: "source"))
                    Text("\u{b7}")
                    Link(tr("help.terms"), destination: AppInfo.siteURL(fragment: "terms"))
                    Text("\u{b7}")
                    Link(tr("help.privacy"), destination: AppInfo.siteURL(fragment: "privacy"))
                }.padding(.top, 6)
            }.foregroundColor(UI.text)

            HintText(tr("help.disclaimer"))
            Spacer()
        }
        .padding(16)
    }
}
