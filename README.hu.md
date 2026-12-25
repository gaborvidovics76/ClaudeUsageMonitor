# Claude Usage Monitor

**Ez a dokumentum más nyelven:** [English](README.md)

Mindig felül lévő, designos használatfigyelő panel Windows 11-re. A Claude előfizetésed
**5 órás ablakának** és **heti keretének** kihasználtságát mutatja, folyamatosan frissítve.

## Honnan jönnek az adatok? – két forrás

A programnak két mérési forrása van, a menüben és a Beállítások → Adatforrás lapon
váltható:

### 1. Helyi napló (alapértelmezett, nem kell bejelentkezés)

A **Claude Desktop** saját használati naplójából olvas:

```
%APPDATA%\Claude\plan-usage-history.json
```

- Nem kell bejelentkezni, jelszó vagy kulcs; semmit nem küld sehova.
- **Csak ezt a gépet méri.**
- Csak olyan gyakran frissül, amilyen gyakran a Claude Desktop a naplót írja – ez ritka: induláskor,
  és egy ideig azután, hogy megnyitottad a tálcamenüjét (jobb klikk a Claude ikonján). A becsült
  reset-idők közelítők. Folyamatosan friss számokhoz a claude.ai forrást használd.
- A Windows-csomagként telepített Claude Desktop a saját mappájában tartja a naplót
  (`%LOCALAPPDATA%\Packages\Claude_…\LocalCache\Roaming\Claude\`); a program mindkét helyen keresi,
  és a frissebbet olvassa.

### 2. claude.ai (OAuth bejelentkezés, minden eszköz)

Ugyanaz a folyamat, amit a **Claude Code** használ – a **rendszerböngésződben** lépsz be
(ahol a jelszavaid és passkey-d már működnek), nincs beágyazott böngésző:

1. A program megnyitja a bejelentkezést a böngésződben.
2. Belépsz és engedélyezed a hozzáférést; a végén kapsz egy kódot.
3. A kódot bemásolod a programba – kész.

- **Minden eszközöd** használatát mutatja (böngésző, másik gép, telefon).
- **Pontos reset-időbélyegek** a szerverről, nem becslés.
- Kb. 2 percenként kérdez le. A szerver a sűrűbb lekérdezést korlátozza (HTTP 429), ezért a
  program igazodik hozzá, magától újrapróbál, és **mutatja, mit csinál**: forgó gyűrű és
  „frissítés…” felirat, amíg a kérés fut, visszaszámlálás az újrapróbálásig, ha a szerver
  visszautasította. A **Frissítés most** addig próbálkozik, amíg választ nem kap.
- **Nincs szükség fejlesztői vagy rendszergazdai tudásra**, és nincs beágyazott böngésző
  (ezért a csomag ~90 MB, nem több száz).
- A kapott token (access + refresh) a Windows-fiókodhoz kötve, **DPAPI-val titkosítva**
  tárolódik; lejáratkor magától frissül. Kijelentkezni a menüből lehet.
- A lekérdezés a `https://api.anthropic.com/api/oauth/usage` végpont felé megy, csak a
  saját fiókod adataiért.

## Telepítés / indítás

1. Töltsd le a legfrissebb csomagot innen: **<https://claudeusagemonitor.com/>**
2. **Csomagold ki a teljes zipet**, majd kattints duplán a `TELEPITES.bat` fájlra.
3. Válaszolj két kérdésre (asztali parancsikon, indulás a Windowszal). A program magától elindul.

Nem kell Python és rendszergazdai jog sem. A telepítő a programot a
`%LOCALAPPDATA%\Programs\ClaudeUsageMonitor` mappába másolja, Start menü parancsikont készít, és
rendes bejegyzést (eltávolítóval) tesz a *Gépház → Alkalmazások → Telepített alkalmazások* közé.
Régebbi verzióra telepítve frissítésként működik – a beállítások és a claude.ai-belépés megmarad.

### Frissítés

A program indulás után és 6 óránként megnézi a kiadási manifestet. Ha van újabb verzió, szól
(tálcaértesítés, a panelen kis `↑ verzió` jelzés, és a jobb gombos menü). A **Telepítés most**
letölti a csomagot, ellenőrzi az **SHA-256** lenyomatát, kicsomagolja a telepített mappa mellé,
a program kilépése után kicseréli a mappákat és újraindít – hiba esetén a régi verzió visszakerül.
Csak HTTPS, és a letöltés csak a manifesttel azonos gépről jöhet. Kikapcsolható:
*Beállítások → Rendszer*.

**Indulás a Windowsszal**: a jobb gombos menüben vagy a **Beállítások → Rendszer** lapon
kapcsolható. **Ütemezett feladatot** hoz létre `ClaudeUsageMonitor` néven (Feladatütemező),
bejelentkezési eseményre, 20 másodperc késleltetéssel, hibánál 3 újrapróbálkozással.
Ez megbízhatóbb, mint a `Run` registry kulcs (az utóbbi tartalékként marad, ha a feladat
létrehozása nem sikerül). Ha áthelyezed a mappát, a program a következő indításkor
magától frissíti a bejegyzést.

Parancssorból is állítható:

```
ClaudeUsageMonitor.exe --enable-autostart
ClaudeUsageMonitor.exe --disable-autostart
```

**Indítási napló** (ha valaha nem indulna): `%APPDATA%\ClaudeUsageMonitor\startup.log`

> A Windows 11 az új tálcaikonokat először a rejtett túlcsordulás-területre teszi
> (a `^` nyíl mögé). Ha állandóan látni akarod, húzd ki onnan a tálcára, vagy:
> Beállítások → Személyre szabás → Tálca → Egyéb tálcaikonok.

Forrásból:

```bash
pip install -r requirements.txt
python main.py
```

Újrafordítás:

```bash
powershell -ExecutionPolicy Bypass -File build.ps1
```

## Mentések állapota (opcionális)

Aki kétlépcsős mentőszkriptet futtat (vault + fájlok → OneDrive, majd rclone-nal → Nextcloud),
annak a panel alján diszkrét állapotsor mutat három színes lámpát – **OneDrive**, **Nextcloud**,
**Obsidian**. **Alapból ki van kapcsolva, amíg be nem állítod**: a programba semmi nincs
beleégetve egyetlen gépről sem. A mentések helye a saját
`%APPDATA%\ClaudeUsageMonitor\backup_profile.json` fájlodból jön (minta:
[docs/backup_profile.example.json](docs/backup_profile.example.json)), vagy a
*Beállítások → Mentések* lapról.

- **zöld** – az utolsó sikeres mentés legfeljebb 24 órás,
- **sárga** – 24 óránál régebbi, de legfeljebb 48 órás,
- **piros** – 48 óránál régebbi, vagy nincs mentés. A lámpa körüli piros gyűrű azt jelzi,
  hogy a legutóbbi futás hibával zárult vagy félbemaradt.

Csak az a futás számít, amelynek naplója a szkript saját „KESZ" sorával zárul; a hibás, korán
kilépő és a próbafutás (dry run) nem. **Egy lámpára kattintva** látszik, mi van elmentve:
összetevőnként forrás, cél és méret, a Nextcloudra feltöltött fájlok, az Obsidian-pillanatkép
mappái és legutóbb szerkesztett jegyzetei, a távoli tárhely, a hibák, az ütemezett feladatok és a
napló. Minden a **Beállítások → Mentések** lapon állítható (lámpák, felirat, óraküszöbök, mappák,
a részletező ablak szakaszai). Az ellenőrzés háttérszálon, 5 percenként fut, csak olvas, és a
OneDrive csak online elérhető fájljait nem nyitja meg.

## Kezelés

| Művelet | Hatás |
|---|---|
| Bal gomb + húzás | panel mozgatása (a képernyő széléhez tapad) |
| Jobb gomb | menü (elrendezés, téma, méret, beállítások, kilépés) |
| Dupla kattintás | előzmények és statisztika ablak |
| Ctrl + görgő | méretezés |
| Tálcaikon: 1 kattintás | panel elrejtése / megjelenítése |
| Tálcaikon: dupla kattintás | előzmények |
| Tálcaikon: jobb gomb | ugyanaz a menü (itt is kapcsolható az indulás a Windowsszal) |

## Áttérés a claude.ai (minden eszköz) mérésre

1. Jobb gomb a panelen → **Adatforrás → claude.ai (minden eszköz)**, vagy
   **Bejelentkezés a claude.ai-ra…**
2. A megnyíló ablakban lépj be a szokásos módon (e-mail vagy Google).
3. A program automatikusan átvált, és onnantól a szerverről kérdez le. A bejelentkezés
   megmarad újraindítás után is; kijelentkezni a menüből lehet.

## Mit mutat?

**Panel**

- **5 órás ablak**: aktuális %, visszaszámlálás a resetig, fogyási ütem (%/óra) és
  becslés, mikor telne be az adott tempóval.
- **Modell-szintű heti keret** (claude.ai forrásnál): harmadik mérő az 5 órás és a heti
  között a figyelt modellhez (alapból **Fable**; Beállítások → Tartalom). Csak akkor
  látszik, ha a szerver modell-bontású limitet küld. Önállóan ki-be kapcsolható, a **mérete**
  külön állítható (0,5×–2×), és a három mérő **sorrendje** is megválasztható – a jobb gombos
  menü „FABLE mérő" almenüjéből vagy a Beállítások → Tartalom lapon. A trendgörbe szintén
  a menüből kapcsolható.
- **Csomagjelvény** (claude.ai forrásnál): kis színátmenetes pirula a fejlécben – PRO, MAX 5×,
  MAX 20×, TEAM vagy ENTERPRISE; fölé vitt egérrel csomagkártya. A neved csak kérésre látszik.
- **Minden további keret kis felsorolásként** a mérők alatt: a többi modell heti kerete, a
  felületenkénti keretek (Claude Code, külső alkalmazások…), a név szerint még nem ismert keretek,
  és az **extra használat** (be/ki, havi limit, elköltött összeg). Kategóriánként *és soronként*
  kikapcsolható: Beállítások → Részletek, vagy a jobb gombos menü.
- **Heti keret**: aktuális %, hátralévő idő a heti resetig, napi ütem, és a **tempó**:
  mennyivel vagy előrébb/hátrébb az egyenletes heti fogyasztáshoz képest
  (`+12% a tempóhoz` = túl gyorsan égeted a keretet).
- Trendgörbe az utóbbi időszakról.
- A színek a küszöbök szerint váltanak: zöld → sárga → piros.

**Előzmények ablak** (dupla kattintás)

- 6 óra / 24 óra / 7 nap / teljes idővonal mindkét kerettel, küszöbvonalakkal.
  A mérési szünetek (amikor a Claude Desktop nem futott) megszakadt vonalként látszanak.
- Statisztikák: jelenlegi heti, heti csúcs, napi átlagfogyás, 5 órás ablakok száma,
  és a **hét végére vetített előrejelzés** – ha ez 100% fölé menne, pirosan világít.

**Tálcaikon**: a választott mutató %-a körgyűrűvel, az egérrel fölé állva minden részlet.

## Beállítások

- **Megjelenés**: 6 téma (Éjkék üveg, Claude meleg sötét, Grafit, Neon, Világos papír,
  Post-it sárga), egyedi kiemelőszín, 3 elrendezés (Post-it kártya / Vékony sáv /
  Körgyűrűk), méret, átlátszatlanság, mindig felül, pozíció rögzítése, széphez tapadás,
  tálcán ablakként, kattintás-átengedés (csak dísz üzemmód).
- **Tartalom**: melyik keret, figyelt modell, a modell-mérő mérete, a mérők sorrendje,
  trendgörbe, ütem, visszaszámlálás, frissesség; a tálcaikon melyik értéket mutassa.
- **Riasztások**: figyelmeztető és vészküszöb (alap 70% / 90%), értesítés küszöbátlépéskor,
  keret-resetkor és elavult adat esetén; emlékeztető az elmentett limit-visszaállításra
  (ha betelt egy keret, és mielőtt beváltatlanul lejárna).
- **Elmentett visszaállítás** (claude.ai forrás): ha az Anthropic ad egy későbbre eltehető
  limit-visszaállítást, a panel mutatja, hány van és mikor jár le. Beváltani a claude.ai-on
  tudod; a program soha nem váltja be helyetted.
- **Ami most korlátoz**: egy kis ▸ jel a mérő neve előtt mutatja, melyik limit fog éppen.
- **E heti megoszlás termékenként** (claude.ai forrás, kérésre): hogyan oszlik meg a heti használat
  a Claude Code, a csevegések, a Cowork és a többi között, az összes eszközödön, külön kis csoportban.
- **Adatforrás**: profil (ha több fiókod van), frissítési gyakoriság, egyedi adatfájl.
- **Rendszer**: automatikus indítás, beállítások mappa, alapértelmezések visszaállítása.

A beállítások helye: `%APPDATA%\ClaudeUsageMonitor\settings.json` (kézzel is szerkeszthető).

## Ha nem jelenik meg adat

1. Írt már naplót a Claude Desktop? Indítsd el, és kattints egyszer jobb gombbal a tálcaikonjára:
   ettől kérdezi le a használatot és írja meg a naplót. Az, hogy be vagy lépve a Claude Desktopba,
   önmagában nem elég.
2. Létezik a `plan-usage-history.json` – a `%APPDATA%\Claude\` mappában, vagy (Windows-csomagként
   telepített Claude Desktopnál) a `%LOCALAPPDATA%\Packages\Claude_…\LocalCache\Roaming\Claude\`
   mappában? Ha máshol van, add meg a Beállítások → Adatforrás lapon.
3. Több fiókod van? Válaszd ki a megfelelő profilt ugyanott.
4. Régi számok? A helyi napló csak annyira friss, amennyire a Claude Desktop utoljára írta. A magától
   frissülő számokhoz jelentkezz be a claude.ai fiókoddal (jobb klikk a panelen → Bejelentkezés).

## Nyelvek

A felület **34 nyelven** elérhető (a panel, a menü, a tálca, az értesítések, a beállítások, az előzmények,
a bejelentkezés és az „Üzenet a fejlesztőnek” ablak): angol, magyar, német, francia, spanyol (spanyolországi és latin-amerikai), olasz, portugál (európai és brazil), lengyel, holland, orosz, cseh, török, japán, koreai, kínai (egyszerűsített és hagyományos), indonéz, vietnámi, román, görög, bolgár, szlovák, horvát, svéd, finn, dán, litván, szlovén, lett, észt, máltai és ír — az EU minden hivatalos nyelve.
Induláskor a **rendszer nyelvét** veszi fel (a teljes Windows-nyelvkód alapján, így a brazil és az európai
portugál, a kétféle spanyol és a kétféle kínai is szétválik), különben angol. Kézzel a **jobb gomb → Nyelv** menüből váltható; a választás megmarad.

Minden nyelv saját modulban van a [claude_usage/langs/](claude_usage/langs/) mappában (`ja.py`, `pt_BR.py`, …),
szójegyzékkel és lektori jegyzettel a [docs/i18n/](docs/i18n/) alatt. A `python tools/check_i18n.py <kód>` ellenőrzi a
helyőrzőket, a sortöréseket, az írásrendszer szabályait és a teljességet. Ami hiányzik, a testérváltozat
(pt-BR ↔ pt-PT, es-ES ↔ es-419), majd az angol jelenik meg.

## Fejlesztés / forrás

```bash
pip install -r requirements.txt
python main.py
```

Exe készítése (a `dist\ClaudeUsageMonitor` mappa lesz a kimenet):

```bash
powershell -ExecutionPolicy Bypass -File build.ps1
```

A build leállítja a futó példányokat, kizárja a felesleges Qt-modulokat, és a végén
ellenőrzi a csomag épségét. A `dist/` és `build/` a `.gitignore`-ban van — a repo csak
a forrást tartalmazza.

## macOS

Ugyanez a program macOS-en is fut (tálcaikon helyett menüsor-ikon, a belépési token a
Kulcskarikában, indulás bejelentkezéskor LaunchAgenttel). Letölthető ugyanarról az oldalról, vagy
Macen egy paranccsal lefordítható – lásd [macos/KEZDD-ITT.md](macos/KEZDD-ITT.md). A Windows-kiadás a
projekt alapja; a macOS-csomag ugyanabból a forrásból készül, és külön jelenik meg, így a kettő sosem
zavarja egymást.
