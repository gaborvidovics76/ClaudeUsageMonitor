# Apple-felszólítás (2026. december): átnevezés **Usage Limit Monitor**-ra – 2.9.8

**Határidő: 2026. december 30.** Biztonságból **december 29-ig** legyen beküldve.

Az Apple újra átnézte az élő 2.9.6 (3) verziót, és kifogásolta (Guideline **4.1 Copycats** és
**5.6 Developer Code of Conduct**): a program más cég nevét és arculatát használja. Azt kérik, hogy
minden ilyen név, arculati elem és hivatkozás kerüljön ki **a programból és a bolti oldalról is**.
Az átfogalmazás vagy az elrejtés nem elég; ha a kifogásolt elemek később visszakerülnek, a fejlesztői
fiókot is megszüntethetik.

Ez a leírás Leventének szól: mi változott a forrásban (kész), és mit kell a Macen és az App Store
Connectben megcsinálni.

---

## 1. Ami a forrásban elkészült (ág: `macos/usage-limit-monitor`)

| Mi | Hogyan |
|---|---|
| A program neve | **Usage Limit Monitor** – `APP_DISPLAY_NAME`, `PRODUCT_NAME` (az Applications mappában `Usage Limit Monitor.app`), `AppInfo.name` (ablakcímek, menü, értesítések) |
| Verzió | `MARKETING_VERSION = 2.9.8` (a build-számot te állítod, lásd 2. pont) |
| Bejelentkezés | **teljesen kikerült**, a kódja is: `OAuth.swift`, `ApiSource.swift`, `LoopbackServer.swift`, `Keychain.swift`, `SignInView.swift` törölve; a `CLAUDE_SIGN_IN` feltétel megszűnt |
| Jogosultságok | a `com.apple.security.network.server` kikerült. Maradt: App Sandbox, Outgoing Connections (Client) – csak az „Üzenet a fejlesztőnek” űrlaphoz –, User Selected File: Read Only |
| Adatforrások | **használati napló** (egy fájl, amelyet a felhasználó kiválaszt) és **demóadatok**. A csak szerverről jövő részek (mentett visszaállítások, termékenkénti bontás, modellszűrő) kikerültek |
| Szövegek | mind a 34 nyelven semlegesek. A `tools/gen_xcstrings.py` **megáll**, ha bármelyik szövegben harmadik fél neve marad (`BANNED` lista) |
| Demóadatok | „Model A / B / C”, „Demo User” |
| Panel fejléce | „USAGE LIMITS” |
| Téma | a `claude` kulcsú téma neve **Ember** (`ember`), új színnel; a régi beállítás magától átáll |
| Webcímek | `https://30km.hu/usage-limit-monitor/` (támogatás, feltételek, adatvédelem, forrás); az űrlap a `…/feedback.php` címre megy |
| Copyright | `© 2026 Vidovics Gábor. MIT licence.` |
| Frissítés régi verzióról | az első induláskor törli a korábbi verzió Keychain-elemét és a megszűnt forrás fájljait (`Core/Upgrade.swift`); a beállítások és a kiválasztott napló megmaradnak (a bundle ID nem változott) |
| CI | a GitHub „Xcode build” futás a lefordított bundle minden szövegét és az Info.plistet is átnézi, és hibával megáll, ha harmadik fél neve van benne |

**Ami szándékosan maradt** (a felhasználó nem látja, és a működéshez kell):

- a bundle ID: `hu.dinorr.claudeusagemonitor` (feltöltött appnál nem módosítható);
- az Xcode-projekt, a target és a scheme belső neve (`ClaudeUsageMonitor`);
- a napló alapértelmezett helye, ahol a megnyitó ablak nyílik: `~/Library/Application Support/Claude/plan-usage-history.json`,
  és a munkamenet-naplók mappája: `~/.claude`;
- a régi beállításkulcs (`bookmark_claude_code`), a régi mappanév és a régi Keychain-elem neve – csak azért,
  hogy a frissítés megtalálja és átvigye, illetve törölje őket.

Ezeket a `strings` parancs megmutatja a binárisban – ez rendben van, lásd a 3. pont végét.

## 2. Fordítás

```bash
git fetch origin
git checkout macos/usage-limit-monitor      # a merge után: git checkout main && git pull
open macos/Xcode/ClaudeUsageMonitor.xcodeproj
```

- Scheme: **ClaudeUsageMonitor** (a belső név nem változott), Team: a szokásos.
- **Signing & Capabilities:** az *Incoming Connections (Server)* pipa már nincs ott – **ne tedd vissza**.
- **Build-szám:** a 2.9.6 a **3**-as builddel ment ki. macOS-en a build-szám nem ismétlődhet, ezért
  General → Build: **4** (vagy nagyobb).
- Ha a fordítás hibával áll meg, küldd el Gábornak a hiba teljes szövegét (⌘9). A GitHub „Xcode build”
  futás ugyanezt a forrást fordítja; ha ott zöld, a különbség a gépeden van.

## 3. Amit Macen ki kell próbálni

Gábor Mac nélkül írta, a GitHub csak azt ellenőrizte, hogy lefordul. Kérlek, menj végig ezen:

- [ ] Finder / Launchpad: az app neve **Usage Limit Monitor**; a menüsor-ikon súgószövege, az ablakcímek
      (Beállítások, Előzmények, Súgó), a Kilépés menüpont és az értesítések is ezt a nevet írják
- [ ] a panel fejléce **USAGE LIMITS**
- [ ] Beállítások › Adatforrás: **két** lehetőség van (használati napló, demóadatok); bejelentkezés sehol
- [ ] *Grant access…* → a megnyitó ablak a szokott mappában nyílik → a fájl kiválasztása után a panel adatot
      mutat, és újraindítás után is
- [ ] Demóadatok: panel, részletek, előzmények; a modellek neve „Model A / B / C”
- [ ] Beállítások › Részletek: a munkamenet-naplók mappájának kiválasztása után megjelenik a modellek
      közötti megoszlás (a csoport felirata „munkamenet-naplók”)
- [ ] **Frissítés a 2.9.6-ról** (ha van telepítve): a beállítások megmaradnak, a kiválasztott napló tovább
      működik, a régi narancs téma helyett „Ember” látszik; ha korábban be voltál jelentkezve, az app a
      használati naplóra vált, és a Kulcskarika-elem törlődik
- [ ] Súgó › Szerző: a hivatkozások a `30km.hu/usage-limit-monitor` oldalt nyitják
- [ ] Üzenet a fejlesztőnek: az elküldés működik (az oldal és az űrlap továbbítója 2026-12-25 óta él a
      `30km.hu/usage-limit-monitor` címen; óránként legfeljebb 3 üzenet megy át, tesztnél írd bele, hogy teszt)
- [ ] nyelvváltás 2–3 nyelvre (pl. Deutsch, 日本語): a szövegek rendben vannak
- [ ] **maradék nevek keresése** a kész appban:

```bash
APP="/Applications/Usage Limit Monitor.app"     # vagy az Xcode Products mappájából
# a felhasználónak látszó szövegek: itt NEM lehet találat
find "$APP/Contents/Resources" -name '*.strings' -exec plutil -p {} \; | grep -i -E 'claude|anthropic|sonnet|opus|haiku'
plutil -p "$APP/Contents/Info.plist" | grep -i -E 'claude|anthropic' | grep -v 'hu.dinorr'
# a bináris: itt csak az 1. pont végén felsorolt belső nevek lehetnek
strings -a "$APP/Contents/MacOS/Usage Limit Monitor" | grep -i -E 'claude|anthropic'
```

Ha a harmadik parancs mást is talál, mint a bundle ID, a két alapértelmezett útvonal, a
`bookmark_claude_code` kulcs, a régi mappa- és Kulcskarika-név (`ClaudeUsageMonitor`, `claude.ai-oauth`),
a `claude` témakulcs és a szűrőszavak (`claude`, `anthropic`), szólj Gábornak.

## 4. App Store Connect – a bolti oldal

Új verzió: **2.9.8**. Mindent cserélni kell, amiben a régi név, más cég vagy modell neve szerepel.

| Mező | Új érték |
|---|---|
| **Name** | `Usage Limit Monitor` |
| **Subtitle** (30 karakter) | `Session & weekly limits, live` |
| **Promotional Text** | `See your session and weekly usage limits at a glance, with alerts before you run out.` |
| **Keywords** | `usage,limit,monitor,quota,session,weekly,menu bar,panel,tokens,rate limit,alerts` |
| **Support URL** | `https://30km.hu/usage-limit-monitor/` |
| **Marketing URL** | `https://30km.hu/usage-limit-monitor/` |
| **Privacy Policy URL** | `https://30km.hu/usage-limit-monitor/#privacy` |
| **Copyright** | `2026 Vidovics Gábor` |

Az oldal 2026-12-25 óta él a `https://30km.hu/usage-limit-monitor/` címen (az ellenőr megnyitja), a három
webcím beírható. Beküldés előtt nyisd meg mind a hármat böngészőben: ha bármelyik nem jön be, szólj Gábornak.

Nézd át a többi nyelvű (lokalizált) bolti oldalt is, ha van: név, alcím, leírás, kulcsszavak ott se
tartalmazzanak régi nevet.

**Description:**

```
Know where you stand before you hit a usage limit.

Usage Limit Monitor shows your usage limits in a small always-on-top panel and in the menu bar.

WHAT YOU SEE
• Session and weekly limits
• Pace, burn rate and projected time to 100%
• Reset countdowns
• History charts for 6 hours, 24 hours and 7 days

ALERTS
• Notifications at your own thresholds
• Reset notices

DATA SOURCES
• A usage log file on this Mac that you choose yourself
• Demo data, to try everything right away
• Optional: how this week's work is split between models, from a folder of session logs that you choose

MAKE IT YOURS
• Three layouts, six themes, adjustable size and opacity
• Menu bar icon, optional Dock icon, start at login
• 34 interface languages

PRIVACY
• No telemetry, no analytics, no ads, no account
• The app only reads the files you choose

Free and open source under the MIT licence.
```

**What's New in This Version:**

```
The app has a new name: Usage Limit Monitor.
It now works only with files on your Mac: the usage log you choose, and the demo data. The sign-in to an online account has been removed.
```

**Képernyőképek – mind az 5-öt cserélni kell:**

- az új buildből, **Demóadatok** forrással (így a modellek „Model A / B / C”);
- egyiken se legyen régi név, „CLAUDE USAGE” fejléc vagy valódi modellnév;
- a **menüsorban ne látsszon más program ikonja** (a legegyszerűbb egy új, üres macOS-felhasználóval
  készíteni, vagy a képet úgy vágni, hogy a menüsorból csak a saját ikon látszódjon);
- méret: 2880 × 1800 (vagy a többi megengedett 16:10 méret), alfa nélkül.

**Korhatár-kérdőív:** két új kérdés jött (helymegosztás, társkeresés) – mindkettőre **No**.

**App Privacy:** marad **Data Not Collected**.

**App Review Information → Notes** (a régit töröld, ezt másold be):

```
We have removed all third-party names and branding from the app and from its App Store listing:
- new name: Usage Limit Monitor (app name, bundle name, window titles, menus, notifications)
- new description, screenshots, keywords, support, marketing and privacy links
- all in-app texts in all 34 languages; the demo data uses neutral names
- the sign-in to a third-party account has been removed entirely, together with all of its code
- the Incoming Connections (Server) entitlement has been removed; the only network request left is
  the optional "Message to the developer" form, sent to our own server when the user presses Send

For full transparency: the app reads usage data that the Claude desktop app and the Claude Code tool
write on the Mac: (1) one local usage log file, and (2) optionally, a folder of local session logs,
from which only the time, the model identifier and the token counts are read. Each is read only after
the user has selected it in the Open panel. The app is not affiliated with Anthropic. This is mentioned
only here, for your review, not in the app or the listing.

To review without those files: Settings > Data source > Demo data. Every part of the app works with the
demo data, and nothing is fetched or sent in demo mode.
```

Csak akkor küldd el, ha minden állítása igaz a beküldött buildre (a 3. pont listája ezt ellenőrzi).

**Válasz az Apple levelére** (App Store Connect → az ügy üzenete / Resolution Center), a beküldés után:

```
Hello,

Thank you for the notice. We have submitted version 2.9.8, which removes all third-party names,
branding and references from the app and from its App Store listing:

- The app has a new name: Usage Limit Monitor.
- The description, subtitle, keywords, screenshots and the support, marketing and privacy links are new.
- All in-app texts were rewritten in all 34 languages.
- The sign-in to a third-party account was removed entirely, including its code and its entitlement.

Details for the reviewer are in the App Review notes of the submission.

Kind regards
```

## 5. Feltöltés és beküldés

Product → **Archive** → Distribute App → App Store Connect → Upload, majd a 2.9.8 oldalán a build
kiválasztása → **Add for Review** → **Submit**. A részletek változatlanok: [APP-STORE-BEADAS.md](APP-STORE-BEADAS.md) 8–10. pont.

## 6. Ami bizonytalan

- Az Apple a teljes javítás után is elutasíthatja, mert a program továbbra is egy másik cég programjának
  adatait olvassa. Ha újabb kifogás jön, küldd el Gábornak **szó szerint**.
- A munkamenet-naplókból kiolvasott **modellnevek** (a felhasználó saját fájljaiból) megjelennek a
  részletek között, a gyártó neve nélkül. Ha az Apple ezt is kifogásolja, a funkció egy sorral
  kikapcsolható – szólj Gábornak.
