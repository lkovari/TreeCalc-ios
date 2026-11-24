# TreeCalc iOS 1.0.0 – kódáttekintés

Dátum: 2026. november 7. Vizsgált állapot: `main`, `57d4ad3`.

## Mit néztem meg, és hogyan

- Átolvastam az összes forrásfájlt (`TreeCalc/Engine`, `TreeCalc/UI`), a projektbeállításokat (`project.pbxproj`, `Info.plist`, `PrivacyInfo.xcprivacy`, asset katalógus, `LaunchScreen.storyboard`), a teszteket és a dokumentációt (`README.md`, `CHANGELOG.md`, `docs/store-presence.md`, adatvédelmi tájékoztató).
- Build: a Release build eszközre (`generic/platform=iOS`) figyelmeztetés nélkül lefut.
- Tesztek: az iPhone 17 szimulátoron mind a 26 teszt átmegy (24 unit, 2 UI). A UI teszteknél vannak Swift 6 konkurenciafigyelmeztetések (lásd A8).
- Az összeomlásokat nem csak a kódból következtettem ki. Az `Engine` mappát külön futtatható programmá fordítottam, és a gyanús billentyűsorokat lefuttattam. Ahol a leírásban „**ellenőrizve**” áll, ott a hibát ténylegesen előidéztem.
- A magyar nyelvet szimulátoron, `-AppleLanguages (hu) -AppleLocale hu_HU` indítással ellenőriztem.
- Az alkalmazásban szereplő három külső link (adatvédelmi tájékoztató, GitHub, korábbi iOS oldal) HTTP 200-zal válaszol. A tájékoztató címe „TreeCalc iOS version”.

## Összesítő

> **Állapot 2026-11-07:** az 1. és a 2. blokk javítva (K1–K3, M1–M5, Kö4, Kö5), ✅ jelöli őket. A teljes tesztcsomag (28 egységteszt, 3 UI teszt) átmegy az iPhone 17 szimulátoron. Nyitott: Kö1–Kö3, Kö6, Kö7, A1–A13.

| # | Súlyosság | Rövid leírás | App Store hatás |
|---|---|---|---|
| ✅ K1 | Kritikus | Összeomlás 2^63 eredménynél | Elutasítás (2.1), ha a reviewer előidézi |
| ✅ K2 | Kritikus | Összeomlás nagy egész számnál 2-es/8-as/16-os számrendszerben | Elutasítás (2.1), ha a reviewer előidézi |
| ✅ K3 | Kritikus | Összeomlás nagy szám faktoriálisánál | Elutasítás (2.1), ha a reviewer előidézi |
| ✅ M1 | Magas | A magyar nyelv soha nem jelenik meg | Elutasítási kockázat (2.3, pontatlan metaadat) |
| ✅ M2 | Magas | Nagy eredmény helyett „NaN” jelenik meg (pl. 170!) | Hibás működés |
| ✅ M3 | Magas | Hosszú eredmény levágva jelenik meg | Hibás működés |
| ✅ M4 | Magas | 19 jegynél hosszabb szám nem számolható tovább | Hibás működés |
| ✅ M5 | Magas | A képernyőképek alfa csatornásak, és a nyitóképernyő is a javasolt képek között van | Feltöltés vagy review (2.3.3) |
| Kö1 | Közepes | Az eredmény a kerekített szövegből folytatódik, a kis értékek 0-ra esnek | – |
| Kö2 | Közepes | A sin/cos/tan/ln/log/exp precedenciája következetlen | – |
| Kö3 | Közepes | Számrendszerváltás után szakaszos szám nem gépelhető tovább | – |
| ✅ Kö4 | Közepes | A +/− az `=` után régi kifejezést és fát hagy | – |
| ✅ Kö5 | Közepes | iPhone-on a fa csak rejtett húzással érhető el | Kis kockázat (reviewer nem találja) |
| Kö6 | Közepes | Kicsi érintési felületek | – |
| Kö7 | Közepes | VoiceOver és Dynamic Type hiányosságok | – |
| A1–A13 | Alacsony | Pontosság, teljesítmény, design, kódtisztaság, tesztek, dokumentáció | – |

---

## KRITIKUS

### K1 – Összeomlás, ha az eredmény pontosan 2^63 – ✅ JAVÍTVA (2026-11-07)

> **Javítva:** A `NumericText.format` `Int64(exactly:)`-t használ. A `2^63` eredménye `9.22337203685e18`. Teszt: `testReviewCrashesAndOverflow`.

- **Hol:** [NumericText.swift:25](TreeCalc/Engine/NumericText.swift#L25) és [NumericText.swift:30](TreeCalc/Engine/NumericText.swift#L30)
- **Mi a probléma:** A feltétel `abs(value) <= Double(Int64.max)`. Az `Int64.max` (9 223 372 036 854 775 807) `Double`-ként nem ábrázolható, ezért felfelé kerekedik 9 223 372 036 854 775 808-ra, ami 2^63. Ezért a 2^63 átmegy a feltételen, és az `Int64(value.rounded())` hívás trap-pel leáll. **Ellenőrizve:** `2 xʸ 63 =` → SIGTRAP (kilépési kód 133).
- **Miért probléma:** Néhány billentyűnyomással azonnal összeomlik az app. Az App Review 2.1-es pontja (App Completeness) szerint az összeomlás elutasítási ok.
- **Legjobb javítás:** Szigorú határ, vagy hibát nem dobó konverzió:
  ```swift
  if isWhole(value), let whole = Int64(exactly: value.rounded()) {
      return String(whole)
  }
  ```
  Ugyanígy a 30. sorban, a `radix:` változatnál.
- **Miért oldja meg:** Az `Int64(exactly:)` `nil`-t ad vissza, ha az érték nem fér el, ezért nincs trap. A program a meglévő `plainScale12` / `approximate` ágra esik vissza.

### K2 – Összeomlás nagy egész számnál nem tízes számrendszerben – ✅ JAVÍTVA (2026-11-07)

> **Javítva:** Új `ErrorKind.overflow` („A szám túl nagy ebben a számrendszerben.”). A 2-es, 8-as és 16-os számrendszer 2^63 alatti egészrészt fogad. Ennél nagyobb eredménynél, illetve ha a váltáshoz ilyen kellene, hibaüzenet jelenik meg, és a számrendszer nem vált. Az MR ugyanígy jelez. A fa címkéje átváltási hibánál `—`-t mutat, nem `0`-t. Teszt: `testReviewCrashesAndOverflow`.

- **Hol:** [NumericText.swift:30-39](TreeCalc/Engine/NumericText.swift#L30-L39), `approximate()`: `Int64(magnitude.rounded(.towardZero))`
- **Mi a probléma:** Ha egy egész érték nagyobb az `Int64` tartományánál, az `approximate()` hívódik, és az is `Int64`-re konvertál ellenőrzés nélkül. **Ellenőrizve:** 16-os módban `10 xʸ 10 =` (= 16^16 = 2^64) → SIGTRAP. Ugyanez történik, ha tízesben kiszámolsz egy nagy eredményt (pl. 2^70), és utána 16-osra váltasz.
- **Miért probléma:** Összeomlás, ugyanúgy 2.1-es elutasítási ok. A számrendszerváltás reklámozott funkció, ezért a reviewer valószínűleg kipróbálja.
- **Legjobb javítás:** A nem tízes ábrázolás bevezetése előtt legyen határ, és fölötte hiba:
  ```swift
  guard abs(value) < 0x1p63 else { throw CalculatorException(kind: .domain) }
  ```
  Az `approximate()` elejére, vagy a `format` nem tízes ágába. Ha új hibaüzenet kell, vegyél fel egy `.overflow` `ErrorKind`-ot („Túl nagy szám ebben a számrendszerben”). A `setBase` a `displayText` / `convertLiteral` hívásokon keresztül szintén ide fut, ezért ott is hibaállapotot kell mutatni összeomlás helyett.
- **Miért oldja meg:** Az `Int64` konverzió csak olyan értéket kap, amely biztosan elfér benne. A túl nagy érték hibaüzenetet kap, nem trap-et.

### K3 – Összeomlás nagy szám faktoriálisánál – ✅ JAVÍTVA (2026-11-07)

> **Javítva:** A `value > 170` ellenőrzés az `Int` konverzió elé került. Teszt: `testReviewCrashesAndOverflow`.

- **Hol:** [Operations.swift:119-126](TreeCalc/Engine/Operations.swift#L119-L126)
- **Mi a probléma:** A kód először `Int(value.rounded())`-ot hív, és csak utána ellenőrzi az `n > 170` feltételt. Egy 9,2·10^18-nál nagyobb egész érték már a konverziónál trap-et okoz. **Ellenőrizve:** `9 xʸ 99 n! =` → SIGTRAP.
- **Miért probléma:** Összeomlás, 2.1.
- **Legjobb javítás:** A tartományellenőrzés kerüljön a konverzió elé:
  ```swift
  if value < 0 || !NumericText.isWhole(value) { throw CalculatorException(kind: .invalidFactorial) }
  if value > 170 { throw CalculatorException(kind: .domain) }
  let n = Int(value.rounded())
  ```
- **Miért oldja meg:** Az `Int` konverzió csak 0 és 170 közötti értéket kap, a nagyobb értékből a meglévő tartományhiba lesz.

> Mindhárom összeomláshoz írj unit tesztet (`2^63`, hex `10^10`, `9^99!`, és tízesben `2^70`, majd 16-os váltás), hogy a javítás ne romoljon el újra.

---

## MAGAS

### M1 – A magyar nyelv nem jelenik meg magyar nyelvű készüléken – ✅ JAVÍTVA (2026-11-07)

> **Javítva:** A gyors utat választottam: `CFBundleLocalizations` (`en`, `hu`) az `Info.plist`-ben, `en.lproj` és `hu.lproj` (`InfoPlist.strings`), az `L10n` pedig a `Bundle.main.preferredLocalizations`-t olvassa. Magyar indítással a gombok „És / Fok”. Tesztek: `testHungarianLanguageAndTreeButton` (UI) és `testReviewLocalizationIsDeclared`. A String Catalogra váltás későbbi feladat.

- **Hol:** [Theme.swift:3-11](TreeCalc/UI/Theme.swift#L3-L11) (`L10n`), és a bundle: nincs benne `hu.lproj`, nincs String Catalog és nincs `CFBundleLocalizations`.
- **Mi a probléma:** Az `L10n.hungarian` a `Locale.current.language.languageCode` értéket vizsgálja. Az iOS a `Locale.current` nyelvét az app által ténylegesen támogatott lokalizációkhoz igazítja. Mivel a bundle-ben csak a fejlesztési nyelv (en) van, a nyelvkód magyar készüléken is `en`. **Ellenőrizve:** magyar nyelvvel és régióval indítva a gombok „And / Or / Not / Deg”, nem „És / Vagy / Nem / Fok”. A `knownRegions` listában szereplő `hu` önmagában nem hoz létre lokalizációt.
- **Miért probléma:**
  - A leírás, a promóciós szöveg és a magyar metaadat azt ígéri, hogy „Az angol és a magyar a készülék nyelvét követi”. Ez nem igaz, ami a 2.3-as pont (Accurate Metadata) szerint elutasítási kockázat.
  - Az App Store termékoldalán a Languages sor csak „English”-t mutat, mert ezt a bundle `.lproj` mappáiból számolja.
  - A teljes kézzel írt magyar szöveg (súgó, hibaüzenetek) gyakorlatilag halott kód.
- **Legjobb javítás:** Térj át szabványos lokalizációra. Vegyél fel egy `Localizable.xcstrings` String Catalogot angol és magyar nyelvvel, és cseréld az `L10n.text(en, hu)` hívásokat `String(localized:)` hívásra (SwiftUI `Text`-ben `LocalizedStringKey`-re). A magyar szövegek a katalógusba kerülnek.
  - Gyors, átmeneti javítás: a projekthez hozz létre egy valódi `hu.lproj`-t (akár egyetlen `InfoPlist.strings`-szel, `CFBundleDisplayName = "TreeCalc"`), vagy add meg az `INFOPLIST_KEY_CFBundleLocalizations` értékét (`en`, `hu`). Ekkor a `Locale.current` már `hu` lesz, és a meglévő `L10n` működik.
- **Miért oldja meg:** Az iOS csak akkor futtatja magyarul az alkalmazást (a rendszer elemeit is, pl. a navigációs „Vissza” gombot), ha a bundle hirdeti a magyar lokalizációt. A String Catalog ezt automatikusan előállítja, és a fordítások is ellenőrizhetők (hiányzó vagy elavult kulcsok).
- **Teszt:** UI teszt `app.launchArguments = ["-AppleLanguages", "(hu)", "-AppleLocale", "hu_HU"]` indítással, amely a „Súgó” menüpontra vár. A mostani tesztek mindkét nyelvet elfogadják, ezért nem vették észre a hibát.

### M2 – „NaN” jelenik meg nagy eredménynél – ✅ JAVÍTVA (2026-11-07)

> **Javítva:** Tízesben 1e15-től felfelé és 1e−9 alatt 12 értékes jegyű tudományos alak jelenik meg (`170!` = `7.25741561531e306`, `exp(−30)` = `9.35762296884e-14`). A 0-hoz 1e−12-nél közelebbi szinusz, koszinusz és tangens 0 lesz, ezért a `sin 180°` 0 marad. Teszt: `testReviewScientificDisplayAndLongLiterals`.

- **Hol:** [NumericText.swift:89-105](TreeCalc/Engine/NumericText.swift#L89-L105) (`plainScale12`)
- **Mi a probléma:** A `Decimal(value)` körülbelül 10^165 fölött nem ábrázolható, ezért a formázó „NaN”-t ad vissza. **Ellenőrizve:** `170 n! =` → a kijelzőn `NaN`, és nincs hibaüzenet. A tesztek a 170!-t csak a `Double` értéken ellenőrzik, a kijelzett szövegen nem.
- **Miért probléma:** Egy számológép szemmel láthatóan hibás eredményt mutat. A NaN-ból továbbszámolni sem lehet.
- **Legjobb javítás:** A `format` használjon tudományos jelölést, ha `|value| ≥ 1e15` vagy `0 < |value| < 1e-9`, például `value.formatted(.number.notation(.scientific).precision(.significantDigits(12)))` POSIX locale-lal. A literál-elemzőt (`NumericText.parse`) bővítsd az `e`-kitevő elfogadásával, hogy a tudományos alakból tovább lehessen számolni.
- **Miért oldja meg:** A `Double` teljes tartománya (≈1,8·10^308-ig) olvasható, véges szöveg lesz, és nem kell a `Decimal` korlátozott tartományán átmenni.

### M3 – A hosszú eredmény levágva jelenik meg – ✅ JAVÍTVA (2026-11-07)

> **Javítva:** A kijelző legfeljebb 3 sort tördel, és a szöveg 30%-ig zsugorodik (`minimumScaleFactor(0.3)`). Hosszan nyomva „Másolás” menü jelenik meg. Szimulátoron ellenőrizve: a 63 jegyű bináris `2^62` teljesen látszik.

- **Hol:** [CalculatorScreen.swift:45-50](TreeCalc/UI/CalculatorScreen.swift#L45-L50), és a betűméret: [Theme.swift:193-206](TreeCalc/UI/Theme.swift#L193-L206)
- **Mi a probléma:** A kijelzőn `lineLimit(1)` van, de nincs `minimumScaleFactor`. A betűméret legalább 26 pt. A 20 karakternél hosszabb eredmény (pl. `10^20`, egy 64 jegyű bináris szám, vagy egy hosszú szakaszos tizedes) „…”-ra végződik.
- **Miért probléma:** A felhasználó nem látja a teljes eredményt, és nem is tudja kimásolni, ezért az eredmény valójában olvashatatlan.
- **Legjobb javítás:** `.minimumScaleFactor(0.4)` a kijelző `Text`-re. Ha a szöveg még így sem fér ki, legyen vízszintesen görgethető (ugyanúgy, mint a kifejezés sora). Adj hozzá `.textSelection(.enabled)`-et vagy egy hosszú nyomásos „Másolás” `contextMenu`-t. M2 tudományos jelölése az extrém eseteket eleve rövidíti.
- **Miért oldja meg:** A szöveg vagy összemegy, vagy görgethető, így minden jegy elérhető, és az eredmény átvihető más alkalmazásba.

### M4 – 19 jegynél hosszabb szám nem számolható tovább – ✅ JAVÍTVA (2026-11-07)

> **Javítva:** Ha a literál nem fér `Int64` törtbe, a `NumericText.parse` `Double`-ként olvassa (tízesben tudományos alakot is). A `convertLiteral` ugyanígy esik vissza. A `10^20 = + 1 =` és egy 20 jegyű szám is működik. Teszt: `testReviewScientificDisplayAndLongLiterals`.

- **Hol:** [NumericText.swift:6-17](TreeCalc/Engine/NumericText.swift#L6-L17) → `Fraction.fromLiteral` → [FractionDisplay.swift:228-240](TreeCalc/Engine/FractionDisplay.swift#L228-L240) (`parseDigits` túlcsordulásnál `nil`)
- **Mi a probléma:** Minden literál csak `Int64` számlálójú törtként elemezhető. Ha a számjegyek nem férnek el `Int64`-ben (több mint 18-19 jegy, vagy sok tizedesjegy), az elemzés sikertelen, és a kifejezés „nem teljes”. **Ellenőrizve:**
  - `10 xʸ 20 =`, majd `+ 1 =` → „A kifejezés nem teljes.”
  - húsz darab `9`, majd `+ 1 =` → ugyanez.
- **Miért probléma:** A korábbi eredmény a saját alkalmazásban nem használható tovább, és a hibaüzenet félrevezető (a kifejezés teljes).
- **Legjobb javítás:**
  1. A `NumericText.parse` essen vissza `Double`-alapú elemzésre, ha a `Fraction` elemzés túlcsordul: tízesben `Double(text)`, más alapnál számjegyenként `Double`-ban akkumulálva.
  2. Lásd Kö1: az eredményt ne szövegként tedd vissza a kifejezésbe.
- **Miért oldja meg:** A pontos tört megmarad, ahol lehet, de a túl nagy szám közelítő `Double`-ként mindig kiértékelhető, ahogy egy számológéptől elvárható.

### M5 – A képernyőképek alfa csatornásak, és a nyitóképernyő is javasolt kép – ✅ JAVÍTVA (2026-11-07)

> **Javítva:** Mind az öt PNG RGB, alfa nélkül, 1320×2868. A `store-presence.md` már nem javasolja a nyitóképernyő feltöltését. Megjegyzés: a számológépről szóló kép még a fa gomb nélküli felületet mutatja; ez elfogadható, de új kép készítése javasolt.

- **Hol:** `docs/images/screenshots/*.png` (`hasAlpha: yes`, ellenőrizve `sips`-szel), [store-presence.md:371-373](docs/store-presence.md#L371-L373)
- **Mi a probléma:**
  1. Mind az öt képernyőkép alfa csatornát tartalmaz. Az Apple előírása szerint a képernyőkép „flattened, no transparency”.
  2. A dokumentum azt javasolja, hogy az `iphone-6.9-splash.png` (nyitóképernyő) ötödik képként felkerülhet.
- **Miért probléma:** Az alfa csatornás képet a feltöltő visszadobhatja. A 2.3.3-as pont kimondja, hogy a képernyőkép az appot használat közben mutassa, ne csak címképet vagy nyitóképernyőt. A splash kép ezért elutasítási ok lehet.
- **Legjobb javítás:** Lapítsd a képeket RGB-re (pl. `sips -s format jpeg` vagy `magick in.png -background white -alpha remove -alpha off out.png`). A splash képet ne töltsd fel, és töröld a javaslatot a `store-presence.md`-ből.
- **Miért oldja meg:** Megfelel a feltöltési formátumnak és a 2.3.3-nak.

---

## KÖZEPES

### Kö1 – Az eredmény a kerekített szövegéből folytatódik, a kis értékek 0-ra esnek

- **Hol:** [CalculatorEngine.swift:229-238](TreeCalc/Engine/CalculatorEngine.swift#L229-L238) és [255-265](TreeCalc/Engine/CalculatorEngine.swift#L255-L265) (`addNumberToken(displayText(...))`), [NumericText.swift:85-105](TreeCalc/Engine/NumericText.swift#L85-L105)
- **Mi a probléma:**
  - `=` után a következő művelet a *kijelzett* szöveget teszi vissza literálként. Irracionális eredménynél ez a 12 tizedesre kerekített érték, így a hiba láncolt számításban halmozódik.
  - A 12 tizedesre kerekítés és az `isWhole` abszolút 1e-9-es tűrése miatt a kis, de nem nulla eredmény `0`. **Ellenőrizve:** `30 +/− exp =` → `0` (a helyes érték 9,36·10⁻¹⁴). Ha ezt továbbszorzod, végig 0 marad.
- **Miért probléma:** Csendesen hibás számértékek, és a felhasználó semmilyen jelzést nem kap.
- **Legjobb javítás:** Vegyél fel egy belső `Token.result(Double, Fraction?, display: String)` esetet, és az előző eredmény ezzel kerüljön a kifejezésbe. A fa és a postfix a `display` szöveget mutatja, de a kiértékelés a teljes pontosságú értéket használja. A kis értékekre M2 tudományos jelölése kell.
- **Miért oldja meg:** A megjelenítés és a számolás szétválik. A kerekítés csak a kijelzést érinti, a további számítást nem.

### Kö2 – A sin/cos/tan/ln/log/exp precedenciája következetlen

- **Hol:** [Types.swift:151](TreeCalc/Engine/Types.swift#L151) (precedencia 12, mint a szorzásé), és az `InfixToPostfix.shouldPop`
- **Mi a probléma:** Ezek a függvények utótagként a beírt operandus *után* jönnek, de a precedenciájuk a szorzáséval egyenlő. Ezért **ellenőrizve:**
  - `2 + 30 sin =` → 2,5, vagyis 2 + sin 30°.
  - `2 × 30 sin =` → 0,866, vagyis sin(2·30°), nem 2·sin 30° = 1.

  Ugyanaz a billentyűsor operátortól függően más szerkezetet ad. Az `x²`, `√`, `n!` precedenciája 99, ezért azoknál ez nem fordul elő.
- **Miért probléma:** Matematikailag meglepő eredmény, és egy oktatási célú, a fát bemutató appban különösen zavaró.
- **Legjobb javítás:** Az utótagos egyoperandusú függvények kapják a többi utótagos művelet precedenciáját (99), vagy az `InfixToPostfix` minden utótagos unáris operátort azonnal tegyen a kimenetre. Ha az eredeti asztali program viselkedését tudatosan meg akarod tartani, írd le a súgóban, és legyen rá teszt.
- **Miért oldja meg:** Az utótagos függvény mindig közvetlenül az előtte álló operandusra hat, a környező operátortól függetlenül.

### Kö3 – Számrendszerváltás után szakaszos szám nem gépelhető tovább

- **Hol:** [CalculatorEngine.swift:48-50](TreeCalc/Engine/CalculatorEngine.swift#L48-L50), és `enterDigit` / `enterDot` / `backspace`
- **Mi a probléma:** A gépelés közbeni `0.1` 16-osra váltva `0.1(9)` lesz, és **szerkeszthető** bemenetként marad a `currentInput`-ban. Ha további jegyet gépelsz, `0.1(9)5` keletkezik, ami érvénytelen literál. **Ellenőrizve:** egy `5 + 1 =` sorozat után „A kifejezés nem teljes.” Ugyanígy a ⌫ csak a `)`-t törli.
- **Miért probléma:** Váratlan hibaüzenet egy reklámozott funkció után.
- **Legjobb javítás:** Ha az átváltott szöveg zárójeles (szakaszos) lett, a `setBase` tegye lezárt számtokenné (`flushInput`), és a következő jegy új számot kezdjen. Ugyanígy a ⌫ az egész tokent törölje.
- **Miért oldja meg:** Szakaszos alak csak kész értékként létezik, gépelés közben soha nem kell kiegészíteni.

### Kö4 – A +/− az `=` után régi kifejezést és fát hagy – ✅ JAVÍTVA (2026-11-07)

> **Javítva:** A negálás a fát `.unary(.neg, …)`-ba csomagolja, a postfixhez hozzáad egy `−` tokent, a kifejezés pedig `− ( 9 + 7 )` lesz. Teszt: `testReviewNegateAfterEqualsKeepsTree`.

- **Hol:** [CalculatorEngine.swift:282-294](TreeCalc/Engine/CalculatorEngine.swift#L282-L294)
- **Mi a probléma:** Az eredmény negálása csak a `lastResult`-ot és a kijelzőt módosítja. A kifejezés sora, a postfix és a fa változatlan marad. **Ellenőrizve:** `9 + 7 = +/−` → a kijelzőn `-16`, a kifejezésben `9 + 7`, a fa gyökere `+ = 16`.
- **Miért probléma:** Egy olyan appban, amelynek a lényege az eredmény és a fa összhangja, a kettő ellentmond egymásnak.
- **Legjobb javítás:** Negáláskor a fa legyen `.unary(.neg, lastTree)`, a postfixhez kerüljön `−`, a kifejezés legyen `− ( 9 + 7 )`. Vagy egyszerűbben: a fa és a postfix ürüljön ki, és a kifejezés mutassa az új értéket.
- **Miért oldja meg:** A kijelző, a kifejezés és a fa ugyanazt a számítást írja le.

### Kö5 – iPhone-on a fa csak rejtett húzással érhető el – ✅ JAVÍTVA (2026-11-07)

> **Javítva:** A számológép eszköztárán bal felül fa gomb van (`tree.open`, felirata „Expression tree” / „Kifejezésfa”). A húzás megmaradt. A súgó, az áruházi leírás és a reviewernek szóló megjegyzés is említi. Teszt: `testHungarianLanguageAndTreeButton`.

- **Hol:** [TreeCalcRoot.swift:41-52](TreeCalc/UI/TreeCalcRoot.swift#L41-L52) és [95-116](TreeCalc/UI/TreeCalcRoot.swift#L95-L116)
- **Mi a probléma:** A számológépről a fára csak vízszintes húzással lehet átmenni, látható vezérlő nincs. A húzás a teljes tartalomra van téve, ezért ütközik a kifejezés sorának, a postfixnek és a fának a vízszintes görgetésével. A súgó ezt el is ismeri.
- **Miért probléma:** Az app fő funkciója rejtett. Ha a reviewer nem olvassa el a megjegyzést, csak egy „sima számológépet” lát, ami 4.2-es (Minimum Functionality) vagy 4.3-as (Spam, telített kategória) kifogást kockáztat. A felhasználónak is nehéz megtalálni.
- **Legjobb javítás:** A számológép eszköztárán legyen egy látható „fa” gomb (pl. SF Symbol `point.3.connected.trianglepath.dotted` vagy `list.bullet.indent`), amely a `showTree`-t kapcsolja. A húzás maradhat kiegészítőként, vagy cseréld `TabView` + `.tabViewStyle(.page)` megoldásra, amely lapjelzőt is ad, és a görgetéssel nem ütközik.
- **Miért oldja meg:** A fő funkció egy koppintással felfedezhető, a gesztusütközés megszűnik.

### Kö6 – Kicsi érintési felületek

- **Hol:** [CalculatorScreen.swift:104-113](TreeCalc/UI/CalculatorScreen.swift#L104-L113) (`compactBand`), [TreeScreen.swift:214-233](TreeCalc/UI/TreeScreen.swift#L214-L233) (16×16 pt kinyitás/becsukás gomb)
- **Mi a probléma:** Kis iPhone-on (SE, 375×667 pt) a 7 kompakt sor magassága számítás szerint kb. 25 pt. A fa kinyitás/becsukás gombja 16 pt. A HIG minimuma 44×44 pt. Hibaüzenet megjelenésekor a kijelző megnő, és a billentyűzet összemegy és elugrik.
- **Miért probléma:** Félrenyomások, rosszabb akadálymentesség. Az elugró elrendezés zavaró.
- **Legjobb javítás:** A billentyűk magassága legyen legalább 36-44 pt. Ha nem fér ki, kisebb képernyőn a ritkán használt sorok (logikai műveletek, memória) kerüljenek váltható panelre. A fa gombja kapjon `.frame(minWidth: 44, minHeight: 44)` + `.contentShape(Rectangle())` beállítást. A hibaüzenetnek legyen fenntartott, fix magasságú helye.
- **Miért oldja meg:** Megfelelő méretű érintési célok, stabil elrendezés.

### Kö7 – VoiceOver és Dynamic Type hiányosságok

- **Hol:** [GlossKey.swift:24](TreeCalc/UI/GlossKey.swift#L24) (`accessibilityLabel(title)`), fix betűméretek: [GlossKey.swift:15](TreeCalc/UI/GlossKey.swift#L15), [CalculatorScreen.swift:46](TreeCalc/UI/CalculatorScreen.swift#L46)
- **Mi a probléma:**
  - A VoiceOver a gombfeliratokat olvassa fel: „⌫”, „+/−”, „xʸ”, „Tst”, „M−”, „1/x”. Ezek felolvasva értelmetlenek.
  - Az eredmény változását a VoiceOver nem jelenti be.
  - A `0.(3)` alakot betűről betűre olvassa fel.
  - A billentyűzet és a kijelző nem követi a Dynamic Type beállítást.
- **Miért probléma:** Vak és gyengénlátó felhasználóknak az app gyakorlatilag nem használható. Az Accessibility Nutrition Label várhatóan kötelezővé válik.
- **Legjobb javítás:**
  - A `KeySpec` kapjon külön lokalizált `accessibilityLabel` mezőt („törlés”, „előjelváltás”, „hatvány”, „mintakifejezés betöltése”, „memóriából kivonás”…).
  - `=` után `AccessibilityNotification.Announcement(eredmény).post()`.
  - A kijelző `accessibilityValue`-ja legyen szöveges („nulla egész, három ismétlődik”).
  - A betűméretek `@ScaledMetric`-kel skálázódjanak (a billentyűzetnél felső korláttal).
- **Miért oldja meg:** Értelmes felolvasás, visszajelzés az eredményről, és a rendszer szövegméretének követése.

---

## ALACSONY

### A1 – tan(90°) hatalmas véges számot ad, nem „nem definiált”-at
- **Hol:** [Operations.swift:70-71](TreeCalc/Engine/Operations.swift#L70-L71)
- **Mi a probléma:** A π/2 lebegőpontosan nem pontos, ezért a tan 1,6·10^16 lesz.
- **Miért probléma:** Matematikailag hibás, egy oktatási appban különösen az.
- **Javítás:** Fok módban, ha a szög 90 + k·180, dobj `.undefined` hibát. Általánosan: ha `abs(cos) < 1e-12`, akkor is.
- **Miért oldja meg:** A pólusokon helyes hibaüzenet jelenik meg.

### A2 – Az `isWhole` abszolút 1e-9-es tűrése
- **Hol:** [NumericText.swift:85-87](TreeCalc/Engine/NumericText.swift#L85-L87)
- **Mi a probléma:** A `3.0000000001` egésznek számít (faktoriális, bitműveletek), az `1e-10` pedig `0`-ként jelenik meg.
- **Javítás:** A számlálásnál (faktoriális, bitművelet) használj pontos törtet, ha van. A tűrés legyen relatív (`abs(v - v.rounded()) <= max(1e-9, abs(v) * 1e-12)`), és a megjelenítés ne használja a tűrést (M2).
- **Miért oldja meg:** Nem egész bemenet nem kerül csendben egészként feldolgozásra.

### A3 – Négyzetes futásidő a fa megjelenítésekor
- **Hol:** [ExpressionNode.swift:62-74](TreeCalc/Engine/ExpressionNode.swift#L62-L74), [TreeScreen.swift:172-175](TreeCalc/UI/TreeScreen.swift#L172-L175)
- **Mi a probléma:** Minden csomópont minden rendereléskor újraértékeli a teljes részfáját és a pontos törtjét. A kiemelt útvonalat is minden renderelés újraszámolja. A lejátszás 700 ms-onként újrarajzol.
- **Javítás:** Az engine az `=`-nél egyszer állítson elő annotált fát (címke, érték, útvonal csomópontonként), és ezt kapja a felület.
- **Miért oldja meg:** O(n) előfeldolgozás, a renderelés csak kiolvas.

### A4 – Rekurzió korlát nélkül
- **Hol:** `ExpressionNode.evaluate` / `exactFraction` / `TreeNodeRow`
- **Mi a probléma:** Nagyon mély zárójelezés (több ezer szint) veremtúlcsordulást okozhat.
- **Javítás:** Korlátozd a zárójelmélységet (pl. 200), és felette `malformedExpression` legyen.
- **Miért oldja meg:** A mélység fölső korlátja kizárja a veremtúlcsordulást.

### A5 – A nyitóképernyőnek nincs sötét változata
- **Hol:** [LaunchBackground.colorset](TreeCalc/Assets.xcassets/LaunchBackground.colorset/Contents.json), [LaunchScreen.storyboard](TreeCalc/LaunchScreen.storyboard)
- **Mi a probléma:** Sötét módban világos villanással indul az app.
- **Javítás:** A colorset kapjon `appearances: luminosity dark` változatot.
- **Miért oldja meg:** Az indítás a rendszer témáját követi.

### A6 – Az alkalmazásikonnak nincs sötét és színezett változata
- **Hol:** [AppIcon.appiconset](TreeCalc/Assets.xcassets/AppIcon.appiconset/Contents.json)
- **Mi a probléma:** iOS 18 óta a kezdőképernyő sötét és színezett ikont is kér. Enélkül az ikont a rendszer maga állítja elő, gyakran gyenge minőségben.
- **Javítás:** Vegyél fel `dark` és `tinted` változatot (vagy az Icon Composerben készült ikont).
- **Miért oldja meg:** Szabályos megjelenés minden ikonstílusban.

### A7 – A kifejezésfa panelje sötét módban is világos
- **Hol:** [TreeScreen.swift:94](TreeCalc/UI/TreeScreen.swift#L94) és [135](TreeCalc/UI/TreeScreen.swift#L135); `CalcColor.displayFill`, és a postfix színek fixek.
- **Javítás:** Sémafüggő színek, ahogy a súgóban már megvannak.
- **Miért oldja meg:** Egységes sötét téma, és nem vakít.

### A8 – Swift 6 konkurenciafigyelmeztetések a UI tesztekben
- **Hol:** [TreeCalcUITests.swift:3](TreeCalcUITests/TreeCalcUITests.swift#L3)
- **Mi a probléma:** Több tucat „main actor-isolated … from a nonisolated context” figyelmeztetés. Egy későbbi Xcode-ban ezek hibák lehetnek.
- **Javítás:** `@MainActor final class TreeCalcUITests: XCTestCase`.
- **Miért oldja meg:** Az XCUI hívások a main actoron futnak, ahogy az API megköveteli.

### A9 – Halott kód és csendes alapértékek
- **Hol:**
  - `Pastel.nav/link/card`, `PastelBackdrop` ([Theme.swift:138-155](TreeCalc/UI/Theme.swift#L138-L155)) – nincs használva.
  - `NumericBase.integerOnly` mindig `false` ([Types.swift:39-41](TreeCalc/Engine/Types.swift#L39-L41)).
  - `Fraction.fromDecimalLiteral` csak tesztből hívódik.
  - `digitChar` `default: "0"` és `operatorKind` `default: .add` ([CalculatorEngine.swift:494](TreeCalc/Engine/CalculatorEngine.swift#L494), [522](TreeCalc/Engine/CalculatorEngine.swift#L522)).
- **Mi a probléma:** Félrevezető kód. Egy rossz billentyű-hozzárendelés csendben összeadás lenne.
- **Javítás:** Töröld a nem használt elemeket. A leképezéseket tedd a `CalculatorKey` opcionális tulajdonságaivá (`var operatorKind: OperatorKind?`), és a hívó kezelje a `nil`-t.
- **Miért oldja meg:** A fordító kiszűri a hiányzó esetet, nincs rejtett alapérték.

### A10 – Kisebb build-beállítási következetlenségek
- **Hol:**
  - Az `ITSAppUsesNonExemptEncryption` kétszer szerepel: [Info.plist:5-6](TreeCalc/Info.plist#L5-L6) és `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption`.
  - A Release targetben `COPY_PHASE_STRIP = YES`, a projektben `NO`.
  - `CURRENT_PROJECT_VERSION = 1` fixen.
- **Javítás:** Egy helyen legyen a kulcs. A `COPY_PHASE_STRIP` legyen az Xcode alapértéke. A build szám minden feltöltésnél nőjön (pl. `agvtool next-version -all` vagy CI).
- **Miért oldja meg:** Nincs ellentmondó forrás. Újrafeltöltéskor nem kapsz „duplicate build” hibát.

### A11 – A Support URL az adatvédelmi tájékoztató
- **Hol:** [store-presence.md:42](docs/store-presence.md#L42)
- **Mi a probléma:** Elfogadható, mert a lapon van e-mail cím, de az 1.5-ös pont könnyen elérhető támogatási kapcsolatot vár. Egy külön támogatási oldal egyértelműbb.
- **Javítás:** Egy rövid `treecalc-ios-support.html` (GYIK + e-mail), és ez legyen a Support URL.
- **Miért oldja meg:** A reviewer és a felhasználó egyértelműen a támogatási oldalra jut.

### A12 – A „T-Mobile magenta” említése
- **Hol:** [CHANGELOG.md:36](CHANGELOG.md#L36)
- **Mi a probléma:** A magenta szín bizonyos jogrendszerekben a Deutsche Telekom védjegyeként van bejegyezve. Az alkalmazásban nem szerepel, csak a changelogban. Kicsi a kockázat, de felesleges.
- **Javítás:** A szöveg csak a hex kódot írja (`#E20074`), márkanév nélkül.
- **Miért oldja meg:** Nem kapcsolja össze a dokumentáció az appot egy harmadik fél márkájával.

### A13 – Tesztstruktúra
- **Hol:** `TreeCalcTests/*.swift` (24 nagy, sokcélú tesztmetódus), a `topic.\(title)` lokalizált azonosítók ([SecondaryScreens.swift:219](TreeCalc/UI/SecondaryScreens.swift#L219))
- **Mi a probléma:**
  - Egy hibás állítás egy egész témakör többi ellenőrzését is elrejti.
  - Az összeomlásokra (K1–K3) és M1-re nincs teszt.
  - A UI tesztek nyelvfüggő azonosítókra építenek, ezért kettős ágakat tartalmaznak.
- **Javítás:** Kisebb, egy viselkedést ellenőrző tesztek, vagy Swift Testing `@Test(arguments:)`. Nyelvfüggetlen azonosítók (`topic.swipe`). Regressziós tesztek a fenti hibákhoz.
- **Miért oldja meg:** Pontosabb hibajelzés, és a fenti hibák nem jöhetnek vissza.

---

## App Store review: mi blokkol, mi vezethet elutasításhoz

> **Állapot 2026-11-07:** az alábbi tételek mind javítva (✅). Az App Store szempontjából ismert blokkoló vagy elutasítási ok nem maradt nyitva. A táblázatok a javítás előtti állapotot rögzítik.

### Beküldést blokkol (nem is lehet review-ra küldeni)

| # | Ok |
|---|---|
| **M5** (1. rész) | Az alfa csatornás képernyőképeket a feltöltő visszadobhatja. |

### Valószínű vagy lehetséges elutasítás

| # | Irányelv | Ok | Kockázat |
|---|---|---|---|
| **K1, K2, K3** | 2.1 App Completeness | Összeomlás néhány billentyűnyomással (`2^63`, 16-os módban `10^10`, `9^99 n!`). A számrendszerváltás reklámozott funkció, ezért K2-t különösen könnyű elérni. | Közepes (a reviewer nem mindig próbál nagy számot, de ha igen, biztos az elutasítás) |
| **M1** | 2.3 Accurate Metadata | A leírás azt állítja, hogy a magyar nyelv a készülék nyelvét követi, de a magyar felület soha nem jelenik meg. A magyar áruházi metaadat magyar appot ígér. | Közepes |
| **M5** (2. rész) | 2.3.3 | A nyitóképernyő mint képernyőkép nem mutatja használat közben az appot. | Magas, ha feltöltöd; nulla, ha kihagyod |
| **Kö5** | 4.2 / 4.3 | iPhone-on a fő funkció (a fa) csak rejtett húzással érhető el, és a számológép önmagában telített kategória. A Review Notes ezt enyhíti. | Alacsony |

A többi pont (M2–M4, Kö1–Kö4, Kö6–Kö7, A1–A13) nem elutasítási ok, de a minőséget és a felhasználói értékelést rontja.

### Javaslat: mit javíts, és milyen sorrendben

**Beküldés előtt kötelező:**
1. **K1, K2, K3** – a három összeomlás. Kis, pár soros javítások, mindegyikhez regressziós teszttel.
2. **M1** – valódi magyar lokalizáció (String Catalog, vagy legalább `hu.lproj` / `CFBundleLocalizations`). Utána ellenőrizd magyar szimulátoron. Ha erre most nincs idő, a leírásból és a magyar metaadatból vedd ki a magyar nyelv ígéretét.
3. **M5** – lapított (alfa nélküli) képernyőképek, a splash kép nélkül.

**Erősen javasolt ugyanebbe a kiadásba (kicsi munka, látható hiba):**
5. **M2 + M3** – tudományos jelölés a nagyon nagy és kicsi értékekre, `minimumScaleFactor` és másolás a kijelzőn. Ez megszünteti a „NaN”-t, a levágott eredményt és a 0-ra eső kis értékeket.
6. **M4** – `Double`-ra visszaeső literál-elemzés, hogy a nagy eredményből tovább lehessen számolni.
7. **Kö5** – látható „fa” gomb iPhone-on. Ez csökkenti a review-kockázatot és javítja a felfedezhetőséget.
8. **Kö4** – a negálás után a kifejezés és a fa legyen összhangban.

**Következő verzióba (1.0.1 / 1.1):**
9. **Kö1** – az eredmény teljes pontossággal folytatódjon (`Token.result`).
10. **Kö2, Kö3** – a függvények precedenciája és a szakaszos szám szerkesztése.
11. **Kö6, Kö7** – érintési felületek, VoiceOver címkék, Dynamic Type.
12. **A1–A13** – ahogy időd engedi. Az A8 (`@MainActor` a UI teszteken) és az A9 (halott kód) egy-egy perc.
