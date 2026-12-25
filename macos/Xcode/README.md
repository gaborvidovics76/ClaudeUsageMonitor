# Usage Limit Monitor – natív macOS app (Xcode, Mac App Store)

> **2026-12: az Apple felszólítására a Mac App Store-os program neve Usage Limit Monitor, és semmilyen
> más cég nevét, arculatát vagy bejelentkezését nem tartalmazza.** A teendők Leventének:
> [docs/APPLE-2026-12-ATNEVEZES.md](docs/APPLE-2026-12-ATNEVEZES.md)

Ez a mappa a program **natív Swift/AppKit/SwiftUI változata**, Xcode-projektként, a **Mac App Store-ba
szánva**. A Windows-verzió (Python + PySide6) forrásából készült, ugyanazzal a panellel, ugyanazokkal a
fordításokkal (34 nyelv), de az Apple elvárásai szerint: App Sandbox, SMAppService,
UserNotifications, String Catalog, privacy manifest, nincs önfrissítés, nincs bejelentkezés.

> **English:** [docs/START-HERE-XCODE.md](docs/START-HERE-XCODE.md)
> **A kollégának, aki fordít és beadja:** [docs/APP-STORE-BEADAS.md](docs/APP-STORE-BEADAS.md) (lépésről lépésre)
> **Mit követel az Apple és mi a kockázat:** [docs/MEGFELELES.md](docs/MEGFELELES.md)
> **Bemásolható Claude Code prompt Macre:** [docs/KOLLEGA-PROMPT-XCODE.md](docs/KOLLEGA-PROMPT-XCODE.md)

A régi, PyInstalleres macOS-csomag (`macos/build.sh`, `macos/release.sh`) továbbra is itt van a `macos/`
mappában – az a weboldalról letölthető, **nem** App Store-os változat. A kettő egymástól független.

---

## Mi hol van

| Útvonal | Mi ez |
|---|---|
| `ClaudeUsageMonitor.xcodeproj` | az Xcode-projekt (Xcode 16+; szinkronizált mappa, nem kell fájlokat kézzel hozzáadni) |
| `ClaudeUsageMonitor/App/` | belépési pont (`AppDelegate`), vezérlő (`MonitorController`: időzítők, menü, értesítések, ablakok) |
| `ClaudeUsageMonitor/Core/` | fordítás (`Localization`), beállítások (`Settings` – UserDefaults), adatmodell, témák, napló, frissítés régi verzióról (`Upgrade`) |
| `ClaudeUsageMonitor/Data/` | adatforrások: a használati napló (`LocalLogReader`), a munkamenet-naplók (`LocalModelUsage`), demó (`DemoSource`); sandbox-könyvjelzők, üzenetküldés |
| `ClaudeUsageMonitor/UI/` | a lebegő panel (`PanelView`, `PanelWindow`), menüsor-ikon, Beállítások / Előzmények / Súgó / Üzenet ablakok |
| `ClaudeUsageMonitor/Resources/Localizable.xcstrings` | **generált** – a 34 nyelv (lásd lent) |
| `ClaudeUsageMonitor/Resources/Assets.xcassets` | app-ikon (generált), accent szín |
| `ClaudeUsageMonitor/Resources/PrivacyInfo.xcprivacy` | privacy manifest |
| `ClaudeUsageMonitor/Info.plist`, `ClaudeUsageMonitor.entitlements` | bundle-adatok, sandbox-jogosultságok |
| `tools/gen_xcstrings.py` | a Windows-fordításokból String Catalogot készít; megáll, ha egy szövegben harmadik fél neve marad |
| `tools/extra_strings.json` | a Mac/App Store változat saját szövegei: a csak ott létező kulcsok és a közös kulcsok semleges, Mac-szövege |
| `tools/make_icon.py` | az ikonkészlet (PNG-k) rajzolása |
| `../../.github/workflows/xcode-build.yml` | GitHub Actions: fordítás a GitHub Macjén (Mac nélkül ellenőrizhető, hogy lefordul-e), és a kész bundle szövegeinek átnézése harmadik fél neve után |

## Fordítás Macen (röviden)

1. Xcode 26 (vagy újabb) a Mac App Store-ból; `xcode-select --install` nem kell külön.
2. `git clone https://github.com/gaborvidovics76/ClaudeUsageMonitor.git`
3. Nyisd meg: `macos/Xcode/ClaudeUsageMonitor.xcodeproj`
4. **Signing & Capabilities** → Team: válaszd ki a saját Apple Developer csapatod (ez az egyetlen kötelező
   kézi beállítás; a `DEVELOPMENT_TEAM` szándékosan üres a repóban).
5. ⌘R – fut. Első indításkor a Beállítások ablak nyílik meg: ott kell **engedélyezni** a használati napló
   olvasását (sandbox: a fájlt egyszer ki kell választani), vagy **Demóadatok** forrást választani.

Részletesen, az App Store Connect beadással együtt: [docs/APP-STORE-BEADAS.md](docs/APP-STORE-BEADAS.md).

## Verziószám

- `MARKETING_VERSION` (= `CFBundleShortVersionString`) a Windows-verzióval **azonos** legyen
  (`claude_usage/__init__.py`). Jelenleg 2.9.8. Ezt Gábor állítja.
- `CURRENT_PROJECT_VERSION` (= `CFBundleVersion`, build-szám) **minden App Store-feltöltésnél nő**
  (1, 2, 3…). Ezt a kolléga állítja az Xcode-ban (General → Build) vagy a `project.pbxproj`-ban.

## Nincs benne más cég neve, arculata vagy bejelentkezése (fontos)

Az Apple 2026 decemberében kifogásolta (Guideline 4.1 és 5.6), hogy a program más cég nevét és arculatát
használja; ha a kifogásolt elemek visszakerülnek, a fejlesztői fiókot is megszüntethetik. Ezért a
Mac App Store-os appban:

- a név **Usage Limit Monitor**; a felhasználónak látszó szövegben, ablakcímben, demóadatban sehol nincs
  más cég, termék vagy modell neve – **egyik nyelven sem**;
- **nincs bejelentkezés** semmilyen külső fiókba: a `CLAUDE_SIGN_IN` kapcsoló és a mögötte lévő kód
  (OAuth, Keychain, localhost-figyelő, a `network.server` entitlement) törölve. Ne kerüljön vissza;
- adatforrás: a felhasználó által kiválasztott használati napló, a demóadatok, és (nem kötelezően) a
  munkamenet-naplók kiválasztott mappája;
- a webcímek a semleges `https://dinorr.hu/usage-limit-monitor/` oldalra mutatnak.

Két dolog őrzi ezt: a `tools/gen_xcstrings.py` megáll, ha egy szövegben tiltott név van (`BANNED`), és a
GitHub „Xcode build” futás a kész bundle szövegeit is átnézi. Ha egy közös (Windows) szövegben ilyen név
van, a Mac-változat kapjon saját szöveget a `tools/extra_strings.json`-ban – **mind a 34 nyelven**, mert
amelyik nyelv kimarad, az a közös szöveget kapja.

Ami maradhat, mert a felhasználó nem látja: a bundle ID (`hu.dinorr.claudeusagemonitor`), a projekt és
a target belső neve, a napló alapértelmezett útvonala. Részletek: [docs/MEGFELELES.md](docs/MEGFELELES.md) 1–2. pont.

## Fordítások frissítése

A szövegek forrása a Windows-app `claude_usage/i18n*.py` + `claude_usage/langs/*.py`. Ha ott változik
valami, vagy új kulcs kerül a Swift-forrásba:

```bash
python macos/Xcode/tools/gen_xcstrings.py
```

A csak Macen létező kulcsok (`set.dock`, `set.tip_mac`, …) és a közös kulcsok Mac-szövege a
`tools/extra_strings.json`-ban van. Csak Macen létező kulcsnál amelyik nyelvre nincs fordítás, az az
angolra esik vissza (a script kiírja, melyek); közös kulcs felülírásánál viszont mind a 34 nyelv kell.
A generált `Localizable.xcstrings` commitolva van, hogy a Macen semmit ne kelljen futtatni.

## Ikon

```bash
python macos/Xcode/tools/make_icon.py
```

Szándékosan **nem** a Windows-app narancs csillagikonja: az más cég logójának formájára emlékeztet, amit
az App Store szabályzat (4.1, 5.2.1) tilt.
Az új ikon egy semleges mérőóra (sötét négyzet, háromnegyed gyűrű, %-jel).

## Mi NINCS benne a Windows-verzióhoz képest (szándékosan)

- **Önfrissítés** – az App Store nem engedi; frissítés az App Store-on át.
- **Bejelentkezés és szerveradat** – az összes eszközt összesítő adat csak bejelentkezéssel érhető el, az pedig kikerült (lásd fent).
- **Mentési állapotsor** (OneDrive/Nextcloud/Obsidian) – Windows-os mentőszkriptekre épül.
- **Start menü / tálca** – helyette menüsor-ikon és (opcionálisan) Dock-ikon.
- **Kézi fájlútvonal** – a sandbox miatt a fájlt a rendszer Megnyitás panelével kell egyszer kiválasztani.

## Szabályok (ugyanazok, mint eddig)

1. A verziószám Gáboré. 2. `main`-re nem a macOS-oldal tol: javítás `macos/<téma>` ágon, Pull Request.
3. A `macos/Xcode/` mappa teljes egészében a macOS-oldalé – itt bátran lehet javítani.
