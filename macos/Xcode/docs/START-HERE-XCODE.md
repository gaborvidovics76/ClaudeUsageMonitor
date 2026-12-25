# Usage Limit Monitor – native macOS app (Xcode) for the Mac App Store

> **December 2026:** after a notice from App Review (Guidelines 4.1 and 5.6) the Mac App Store app is
> called **Usage Limit Monitor** and carries no other company's name, branding or sign-in.
> What to do for version 2.9.8: [APPLE-2026-12-ATNEVEZES.md](APPLE-2026-12-ATNEVEZES.md) (Hungarian).

This folder (`macos/Xcode/`) holds the native Swift/AppKit/SwiftUI version of the app as an Xcode
project, built for the Mac App Store. It mirrors the panel of the Windows (Python/PySide6) app in
the same 34 languages (the translations are generated from the shared source, with the Mac's own wording).

Hungarian, more detailed: [../README.md](../README.md), [APP-STORE-BEADAS.md](APP-STORE-BEADAS.md)
(submission, step by step), [MEGFELELES.md](MEGFELELES.md) (compliance research and risks).

## Build

1. Xcode 26 or newer (Mac App Store).
2. `git clone https://github.com/gaborvidovics76/ClaudeUsageMonitor.git`
3. `open macos/Xcode/ClaudeUsageMonitor.xcodeproj`
4. Target → Signing & Capabilities → pick your **Team** (the only manual setting; `DEVELOPMENT_TEAM`
   is deliberately empty in the repository). Automatic signing stays on.
5. ⌘R. The app is a menu bar item plus a floating panel. On first launch the Settings window opens on
   the *Data source* tab: grant access to the usage log (sandbox: pick the file once), or pick
   **Demo data**.

The GitHub Actions workflow "Xcode build" compiles the same project on GitHub's Mac runner, so a
broken build is visible without a Mac.

## Versions

- `MARKETING_VERSION` = the Windows version (`claude_usage/__init__.py`, now 2.9.8) – the maintainer sets it.
- `CURRENT_PROJECT_VERSION` = build number, +1 for every App Store upload – you set it (General → Build).

## No third-party names, branding or sign-in

The App Store app shows no other company's, product's or model's name in any text, window title or
demo data, in any of the 34 languages, and it has no sign-in: the `CLAUDE_SIGN_IN` condition and the
code behind it (OAuth, Keychain, the loopback listener, the `network.server` entitlement) are deleted.
Do not bring them back - App Review warned that the developer account can be terminated if the
elements return. Data sources: the usage log file the user picks, the demo data and, optionally, a
folder of session logs the user picks.

Two guards: `tools/gen_xcstrings.py` stops when a text contains a banned name (`BANNED`), and the
"Xcode build" workflow scans the texts of the built bundle. A shared (Windows) text with such a name
gets its own Mac wording in `tools/extra_strings.json` - in all 34 languages.

## Regenerating

```bash
python macos/Xcode/tools/gen_xcstrings.py   # Localizable.xcstrings from the shared translations
python macos/Xcode/tools/make_icon.py       # the icon set (needs PySide6)
```

Both outputs are committed, so nothing has to be run on the Mac.

## What is intentionally missing compared with Windows

Self-update (App Store rule 2.4.5(vii)), the sign-in and the server data behind it, the backup status bar (Windows-only scripts), Start menu /
taskbar items, free-text file paths (sandbox: files are chosen in the Open panel).

## App Store submission – the short list

Developer Program membership (paid) · App record in App Store Connect (name, bundle id
`hu.dinorr.claudeusagemonitor`) · metadata (no other company's or product's name anywhere; support and privacy
URLs: `https://dinorr.hu/usage-limit-monitor/`) · age rating questionnaire (4+) · App Privacy: Data Not Collected ·
screenshots 16:10 (e.g. 2880×1800, no alpha) · App Review notes describing the **demo mode** · EU DSA
trader declaration by the account holder · Product → Archive → Distribute → App Store Connect → Upload.
Full checklist with the review-notes template: APP-STORE-BEADAS.md.
