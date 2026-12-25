# Mac App Store – megfelelés: mit követel az Apple, mit csináltunk, mi a kockázat

Kutatás dátuma: **2026. október 12.**, frissítve: **2026. december 25.** (az Apple felszólítása, 1–2. pont). A hivatkozott Apple-oldalak változhatnak; beadás előtt a
„Upcoming requirements” oldalt érdemes újra megnézni: <https://developer.apple.com/news/upcoming-requirements/>

Jelmagyarázat: ✅ megoldva a projektben · ⚠️ döntést/figyelmet igényel · ❌ nem teljesíthető/nyitott

---

## 1. ✅ Más cég neve, arculata, bejelentkezése – az Apple 2026. decemberi felszólítása (4.1, 5.6)

**Mi történt.** Az Apple 2026. december 23-án újra átnézte az élő 2.9.6 (3) verziót, és kifogásolta:
**Guideline 4.1 (Copycats)** és **5.6 (Developer Code of Conduct)** – a program más cég nevét és arculatát
használja, ezért hivatalosnak tűnhet. Hét napot adtak (határidő: **2026. december 30.**). Azt kérték, hogy
minden jogosulatlan név, arculati elem és hivatkozás kerüljön ki a programból **és** a bolti oldalról;
az átfogalmazás vagy elrejtés nem elég; ha az elemek visszakerülnek, a fejlesztői fiók megszüntethető.

**Mit csináltunk (2.9.8).**

- A név: **Usage Limit Monitor** (ugyanez a Microsoft Store-ban). `APP_DISPLAY_NAME`, `PRODUCT_NAME`,
  `AppInfo.name`.
- A felhasználónak látszó szövegekben – mind a 34 nyelven –, az ablakcímekben, a demóadatokban és az
  Info.plistben nincs más cég, termék vagy modell neve. A panel fejléce „USAGE LIMITS”, a demó modelljei
  „Model A / B / C”, a korábbi narancs téma neve és színe is megváltozott („Ember”).
- **A bejelentkezés teljesen kikerült**, a kódjával együtt (OAuth, Keychain, localhost-figyelő,
  `ASWebAuthenticationSession`, a `network.server` entitlement). A korábbi megoldás egy másik program
  nyilvános kliensazonosítójával és annak nevében jelentkezett be – egy „más szolgáltatásnak adja ki magát”
  kifogásnál ez volt a leggyengébb pont. A korábbi verzió által mentett tokent az új verzió az első
  induláskor törli (`Core/Upgrade.swift`).
- A webcímek (támogatás, feltételek, adatvédelem, forrás, űrlap) a semleges
  `https://30km.hu/usage-limit-monitor/` oldalra mutatnak, ahol a tartalom is az új nevet használja.
- **Két őr**, hogy ne kerülhessen vissza: a `tools/gen_xcstrings.py` megáll, ha bármelyik kiadott szövegben
  tiltott név van (`BANNED`), és a GitHub „Xcode build” futás a lefordított bundle szövegeit és az
  Info.plistet is átnézi.

**Ami maradt, és miért.** A bundle ID (`hu.dinorr.claudeusagemonitor`) feltöltött appnál nem módosítható.
A projekt, a target és a scheme belső neve, a napló alapértelmezett útvonala
(`~/Library/Application Support/Claude/plan-usage-history.json`, `~/.claude`), egy régi beállításkulcs és
a régi mappa-, illetve Keychain-név (a frissítéshez) a binárisban benne van, de a felhasználó nem látja.

**Amit az ellenőrnek nyíltan megírunk.** Hogy melyik program naplóját olvassa az app – ezt az App Review
megjegyzésben kell leírni (a szöveg: [APPLE-2026-12-ATNEVEZES.md](APPLE-2026-12-ATNEVEZES.md) 4. pont).
Ha elhallgatnánk, az elrejtésnek számíthatna, amit az Apple külön kifogásolt.

**Maradék kockázat.** Az Apple a teljes javítás után is elutasíthatja, mert a program továbbra is egy másik
cég programjának adatait olvassa. A munkamenet-naplókból kiolvasott modellnevek (a felhasználó saját
fájljaiból, a gyártó neve nélkül) megjelennek a részletek között – ha ezt is kifogásolják, a funkció
kikapcsolható. Az érintett cég írásos engedélye segítene, de rövid határidőre nem lehet rá építeni.

**Előzmény (2026-10).** A bejelentkezés korábban a `CLAUDE_SIGN_IN` fordítási feltétel mögött volt, és a
szolgáltató feltételei miatt már akkor ez volt a legnagyobb kockázat (harmadik fél nem kínálhat
bejelentkezést a saját alkalmazásában, és nem tárolhat munkamenet-tokent). Források:
<https://code.claude.com/docs/en/legal-and-compliance> ·
<https://www.anthropic.com/legal/consumer-terms> ·
<https://www.theregister.com/2026/02/20/anthropic_clarifies_ban_third_party_claude_access/>

## 2. ✅ Védjegy: név, logó, kulcsszavak (4.1, 5.2.1)

- Más cég bejegyzett védjegye **nem lehet a saját termék nevének része**, és a logója vagy annak utánzata
  nem használható. Az App Store 5.2.1 szerint védett anyag (védjegy) engedély nélkül nem használható; a
  4.1 szerint a program nem keltheti azt a látszatot, hogy más terméke.
- **Döntés (Gábor, 2026-12-25): a név Usage Limit Monitor.** A korábbi nevek („Claude Usage Monitor”,
  majd „Usage Monitor for Claude AI”) mindkét áruházban kifogást kaptak.
- ✅ Az **ikon** semleges mérőóra (`tools/make_icon.py`), nem hasonlít más cég logójára.
- Az App Store Connectben a név, az alcím, a promóciós szöveg, a **kulcsszavak**, a leírás és a
  képernyőképek sem tartalmazhatnak más cég-, termék- vagy modellnevet.

Források: <https://developer.apple.com/app-store/review/guidelines/> ·
<https://www.anthropic.com/legal/trademark-guidelines>

## 3. ✅ App Sandbox és fájlhozzáférés (2.4.5(i))

- A sandbox a Mac App Store-ban **kötelező**. Entitlements: `app-sandbox`, `network.client` (csak az
  „Üzenet a fejlesztőnek” űrlaphoz), `files.user-selected.read-only`. Más nincs.
- A `network.server` jogosultság csak a bejelentkezéshez kellett (localhost-visszahívás); a
  bejelentkezéssel együtt a 2.9.8-ban kikerült.
- A használati napló (`~/Library/Application Support/Claude/plan-usage-history.json`) és a
  munkamenet-naplók mappája (`~/.claude`) a sandboxon kívül van. Az Apple „temporary exception”
  entitlementjeit (home-relative-path) a bírálat **nem fogadja el** (Apple DTS: „very dim view”;
  más projekt tapasztalata: „never be approved”). Ezért: a felhasználó **egyszer kiválasztja** a
  fájlt/mappát az NSOpenPanelben, az app **security-scoped bookmark**-ként megjegyzi, és minden
  olvasás `startAccessingSecurityScopedResource` / `stop…` között történik (`Data/Bookmarks.swift`).
- Keychain: az app már semmit nem tárol benne. Az egyetlen Keychain-hívás a korábbi verzió által mentett
  elem törlése az első induláskor (`Core/Upgrade.swift`).
- Hardened Runtime: az App Store-hoz nem kötelező (csak a notarizáláshoz), de be van kapcsolva, nem
  zavar.

Források: <https://developer.apple.com/documentation/security/app-sandbox> ·
<https://developer.apple.com/documentation/security/accessing-files-from-the-macos-app-sandbox> ·
<https://developer.apple.com/documentation/technotes/tn3137-on-mac-keychains> ·
<https://developer.apple.com/forums/thread/663311>

## 4. ✅ Minimum funkcionalitás, demó mód (2.1(a), 4.2, 4.2.3)

- 4.2.3(i): az app **ne igényelje másik app telepítését**. A használati naplót egy másik program írja –
  ezért van a **Demóadatok** forrás (`Data/DemoSource.swift`): fájl és másik app nélkül a teljes felület
  kipróbálható. Ez egyben a 2.1(a) „built-in demo mode” megoldása.
- Az App Review Notes-ban ezt le kell írni (sablon az APP-STORE-BEADAS.md 6. pontjában).

## 5. ✅ Önfrissítés tilos (2.4.5(vii)), telepítő, kód-letöltés

- A Windows-app önfrissítője (manifest, SHA-256, csere) **kimaradt**: a frissítés az App Store-on át
  jön. A Súgó a Mac saját szövegét mutatja (`help.guide_mac`), amelyben nincs frissítő és mentés.
- Csak Xcode-dal csomagolt .pkg kerül feltöltésre (nincs harmadik fél telepítő) – ez az Organizer
  alapértelmezése.

## 6. ✅ Indítás bejelentkezéskor (2.4.5(iii))

- `SMAppService.mainApp` (macOS 13+), **alapból kikapcsolva**, csak a felhasználó kérésére
  regisztrál; ha a rendszer jóváhagyást kér, megnyitja a System Settings → Login Items panelt. Az app
  nem regisztrál újra magától (a felhasználó kikapcsolását tiszteletben tartja).
- `LSUIElement = true` (menüsor-app Dock-ikon nélkül) – bevett, nincs rá tiltás. Opcionálisan
  Dock-ikon kapcsolható (activation policy).

Forrás: <https://developer.apple.com/documentation/servicemanagement/smappservice>

## 7. ✅ Értesítések

`UNUserNotificationCenter`; az engedélyt **nem indításkor**, hanem az első esedékes értesítésnél
kéri (ez a jobb gyakorlat, és nem bosszantja az ellenőrt).

## 8. ✅ Privacy manifest, App Privacy címke (5.1.1)

- `Resources/PrivacyInfo.xcprivacy`: nincs tracking, nincs gyűjtött adat; „required reason” API-k:
  UserDefaults **CA92.1**, fájl-időbélyeg **C617.1 + 3B52.1** (saját konténer + felhasználó által
  kiválasztott fájl). Az Apple szövege szerint a required-reason követelmény az iOS-családra
  vonatkozik, macOS-re nem kötelező – a manifest így is benne van (ártalmatlan, jövőbiztos).
- App Privacy a Connectben: **Data Not Collected**. A „gyűjtés” az Apple definíciója szerint az
  eszközről kifelé továbbítás a fejlesztőhöz/harmadik félhez. A használati adatok csak megjelennek. Az
  „Üzenet a fejlesztőnek” űrlap önkéntes, ritka, nem elsődleges funkció, kifejezett hozzájárulással –
  ez az Apple „optional disclosure” kivétele.
- Adatvédelmi irányelv linkje **kötelező** az ASC-ben és az appban is:
  `https://30km.hu/usage-limit-monitor/#privacy` (Súgó → Szerző fül, és az üzenetküldő ablak). ✅

Források: <https://developer.apple.com/documentation/bundleresources/privacy-manifest-files> ·
<https://developer.apple.com/app-store/app-privacy-details/>

## 9. ✅ Export compliance (titkosítás)

`ITSAppUsesNonExemptEncryption = NO` az Info.plist-ben: csak az OS beépített HTTPS-ét (URLSession)
használja → mentes, dokumentáció nem kell, francia nyilatkozat sem.
Forrás: <https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations>

## 10. ✅ Lokalizáció (2.4.5(ix))

- Mind a 34 nyelv **egy bundle-ben**, String Catalogból (`Localizable.xcstrings`) fordított
  `<nyelv>.lproj` mappákként. Az App Store „Languages” listája ezekből az lproj-mappákból áll össze
  (nem a CFBundleLocalizations-ból, nem az ASC-metaadatokból).
- A nyelvet futás közben is lehet váltani (a menüből), ezért a szövegeket az app a kiválasztott
  `.lproj` bundle-ből olvassa (`Core/Localization.swift`), a Windows-app visszaesési láncával
  (variáns → testvérváltozat → angol).
- ASC-metaadat (leírás, kulcsszavak) külön lokalizálható az ASC 50 nyelvén (magyar is van).

Forrás: <https://developer.apple.com/forums/thread/813504>

## 11. ✅ Xcode-verzió, SDK, architektúra

- 2026. április 28. óta az ASC **Xcode 26**-ot kér (az iOS-családra kimondva; macOS-re nincs külön
  szabály). Jelenleg Xcode 26.x és 27.x is elfogadott; az Xcode 27 macOS 26.6+-t igényel.
- Deployment target: **macOS 13 Ventura** (SMAppService és a használt SwiftUI API-k miatt);
  univerzális (Apple Silicon + Intel) build.
- Feltöltés előtt a bundle-ben ne legyen `com.apple.quarantine` attribútum (az Xcode saját archívuma
  rendben van; idegen gépről másolt .app nem).

Források: <https://developer.apple.com/news/upcoming-requirements/> ·
<https://developer.apple.com/help/app-store-connect/release-notes/>

## 12. ✅ App Store Connect metaadatok, képernyőképek, korhatár

Részletesen az APP-STORE-BEADAS.md 5–7. pontjában. Röviden: képernyőkép 16:10 (2880×1800 stb.,
alfa nélkül); ikon 1024×1024 (asset catalogban, kész); Support URL valódi elérhetőséggel; az új
korhatár-kérdőív (2026. január 31. óta kötelező) → 4+; kulcsszavakban más cég neve tilos.

## 13. ⚠️ EU DSA „trader” nyilatkozat

2025. február 17. óta az EU-ban csak az az app elérhető, amelynek fejlesztője nyilatkozott.
Ingyenes, bevétel nélküli hobbi app → **„nem kereskedő”** választható (az EU-s boltokban megjegyzés
jelenik meg); ha „kereskedő”, a cím/telefon/e-mail nyilvános. Az **Account Holder** nyilatkozik.
Forrás: <https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements>

## 14. ℹ️ Egyéb 2025–26-os változások

- Accessibility Nutrition Labels: egyelőre önkéntes, később kötelező lesz – az app sötét felületet
  és nagy kontrasztot ad; VoiceOver-feliratok a panelen nincsenek (rajzolt nézet), ez később teendő.
- Apple Intelligence-nyilatkozat: nem találtunk ilyen követelményt; az app nem használ ilyet.
- macOS 27 csak Apple Silicon; 2026. június óta elhagyható az Intel, de a projekt univerzális marad.

## 15. ⚠️ Nyitott pontok

1. **Az Apple válasza a 2.9.8-ra** (1. pont, „Maradék kockázat”).
2. **A semleges oldal** (`https://30km.hu/usage-limit-monitor/`) 2026-12-25 óta él, és élnie kell a 2.9.8
   beküldésekor is: az ellenőr megnyitja a támogatási és az adatvédelmi linket, és kipróbálhatja az
   üzenetküldő űrlapot.
3. **App Store ID:** `6820559262` – beírva az `AppInfo.appStoreID`-be, így megjelenik az „Értékelés az
   App Store-ban” menüpont.

## Várható elutasítási okok és a válasz

| Guideline | Mit ír az Apple | Mit tegyünk |
|---|---|---|
| 2.1 – nem tudták tesztelni | „We were unable to sign in / the app shows no data” | Resolution Centerben: a demó mód leírása (Settings → Data source → Demo data), képernyőképpel. |
| 2.4.5 – sandbox/entitlement | „uses entitlement X” | Nincs kivétel-entitlement; a user-selected read-only + bookmark a szabályos út – leírni. |
| 4.2 – minimális funkcionalitás | „limited functionality” | A használati napló, az előzmények, riasztások, 34 nyelv – leírás + a demó. |
| 5.1.1 – adatvédelem | privacy policy link / adatgyűjtés | A link az appban és az ASC-ben; Data Not Collected indoklása. |
| 4.1 / 5.6 / 5.2.1 – más cég neve, arculata | „uses another company's name or branding” | 2.9.8: semleges név, szövegek, képek, linkek; a bejelentkezés törölve (1–2. pont). Ha újabb kifogás jön, a szövegét szó szerint Gábornak. |
