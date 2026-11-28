# TreeCalc — App Store jelenlét, 1.0.0

A beilleszthető áruházi szövegek és a kiadáshoz kitöltendő App Store Connect válaszok. Verzió `1.0.0`, build `1`, 2026. november 6. Az alkalmazás iPhone-ra készül, iOS 17.0-tól. iPad nem cél. Angol és magyar a készülék nyelvét követi.

A Connect angol felülete a mérvadó. A zárójelben a mező neve áll.

## Rögzített adatok

| Mező | Érték |
| --- | --- |
| Áruház | App Store, csak iOS |
| Áruházi név | TreeCalc |
| Bundle azonosító | `com.lkovari.mobile.apps.treecalc` |
| SKU | `treecalc-ios` |
| Elsődleges nyelv | English (U.S.) |
| Verzió | 1.0.0 |
| Build | 1 |
| Minimum rendszer | iOS 17.0 |
| Készülék | csak iPhone |
| Csapat | `2885GLR3V7` |
| Elsődleges kategória | Utilities |
| Másodlagos kategória | Education |
| Ár | Free |
| Korhatár | 4+ |
| Titkosítás | `ITSAppUsesNonExemptEncryption` = hamis |
| Fiók, hirdetés, követés, vásárlás | nincs |
| Fejlesztő | László Kővári |
| Támogatási e-mail | `laszlo.kovary@gmail.com` |
| Copyright a Connectben | `2026 László Kővári` |
| Copyright az alkalmazásban | `László Kővári © 2005–2026` |

A kezdőképernyő neve mindkét nyelven TreeCalc. Az áruházi név ezzel egyezzen.

## Címek

Privacy Policy URL, mindkét nyelven:

```text
https://lkovari.github.io/KLHome/assets/bigfiles/treecalc-ios-privacy-policy.html
```

Support URL: ugyanez a cím. A Connect a támogatási mezőbe `mailto` címet nem fogad. A lap angolul és magyarul is megnyílik. A forrás a repóban: `docs/treecalc-ios-privacy-policy.html`. Az About ugyanezt a címet nyitja.

Marketing URL: hagyd üresen.

A beküldés előtt a cím inkognitóban nyíljon meg, és a lap címe „TreeCalc iOS version” legyen, dátuma 2026. november 6. Ha a cím 404, a beküldéssel várj. A kiadó tölti fel a KLHome oldalra; a binárisba égetett cím nem változik.

## English (U.S.)

A verzió oldal tetején a nyelv: English (U.S.). Karakterhatár: név 30, felirat 30, promóciós szöveg 170, kulcsszavak 100, leírás 4000, What’s New 4000.

### Name

```text
TreeCalc
```

8 karakter.

### Rövid leírás (Subtitle)

```text
See the expression tree
```

23 karakter.

### Promotional text

```text
Type an expression and see the tree behind the result. Repeating decimals, number bases, and postfix playback. Nothing leaves your device.
```

138 karakter. Review nélkül később cserélhető.

### Hosszú leírás (Description)

```text
TreeCalc is a calculator that shows the expression tree behind the result.

Type an expression, press equals, and open the tree. The same calculation appears in postfix (Reverse Polish) notation. Play walks the tokens and highlights the matching branch. Tap a token to jump to that step. The tree button opens it, and a swipe also switches between the calculator and the tree. Touch and hold the result to copy it.

Addition, subtraction, multiplication, division, and integer powers stay exact while the result fits in a 64-bit integer. 1 ÷ 3 is 0.(3). 1 ÷ 6 is 0.1(6). 1 ÷ 7 is 0.(142857). 1 ÷ 8 is 0.125. A perfect cube root stays exact, including (−8)^(1/3) = −2. Tangent at 90 degrees is undefined. Other roots, trigonometry, and logarithms stay rounded, because they are not repeating rationals.

Bases 2, 8, 10, and 16 rewrite the number you are typing, the current result, and every number already in the expression. A radix point works in every base. Decimal 0.5 is hexadecimal 0.8 and binary 0.1.

Sine, cosine, and tangent use degrees or radians. Memory, parentheses, powers, factorial, and bitwise operations are on the keypad. Tst types a nested sample so the tree has something to show.

English and Hungarian follow the language of the device. The theme is automatic, light, or dark. The decimal mark is always a dot.

TreeCalc runs on the device. There is no account, no advertising, and no tracking. The only saved setting is the theme.
```

### Keywords

```text
calculator,scientific,math,fraction,decimal,binary,hex,postfix,infix,algebra,radix,memory,bitwise
```

97 karakter. Szóköz a vessző után nincs. A név és a felirat szavait ez a sor nem ismétli.

### What’s New, 1.0.0

```text
First release of TreeCalc for iPhone.

- Expression tree and postfix playback for the calculation you just typed
- Repeating decimals in parentheses, such as 0.(3) and 0.1(6)
- Bases 2, 8, 10, and 16, including fractions
- Exact fractions for addition, subtraction, multiplication, division, and integer powers
- Degrees or radians, memory, and bitwise operations
- English and Hungarian follow the device language
- Automatic, light, and dark theme
- No account, no ads, and no tracking
```

Az első verziónál a What’s New mező gyakran rejtve marad. Ha a felület kéri, ezt a szöveget másold be.

### What’s New, számítási javítások

```text
Fixes for results that were wrong or easy to misread.

- Tangent at 90 degrees is undefined, and large angles reduce correctly
- Decimal remainder is exact, so 0.3 mod 0.1 is 0
- Integer powers and large whole results stay exact up to 64 bits
- Cube roots of negative numbers work, such as (−8)^(1/3) = −2
- Results too large to show are reported as overflow
```

A következő kiadás What’s New mezője. Az 1.0.0 első kiadás szövege fölötte marad.

### Copyright

```text
2026 László Kővári
```

### Support URL és Privacy Policy URL

```text
https://lkovari.github.io/KLHome/assets/bigfiles/treecalc-ios-privacy-policy.html
```

## Hungarian

A verzió oldal tetején a nyelv plusz gombja, majd Hungarian. A hiányzó magyar mező az angolra esik vissza, ezért mindkét nyelvet töltsd ki.

### Name

```text
TreeCalc
```

### Rövid leírás (Subtitle)

```text
Lásd a kifejezésfát
```

19 karakter.

### Promotional text

```text
Írd be a kifejezést, és lásd az eredmény mögötti fát. Szakaszos tizedesek, számrendszerek és postfix lejátszás. Semmi nem hagyja el a készüléket.
```

145 karakter.

### Hosszú leírás (Description)

```text
A TreeCalc olyan számológép, amely megmutatja az eredmény mögötti kifejezésfát.

Írd be a kifejezést, nyomj egyenlőt, és nyisd meg a fát. Ugyanez a számítás postfix (fordított lengyel) jelölésben is ott van. A lejátszás végigmegy a tokeneken, és kiemeli a hozzájuk tartozó ágat. Egy tokenre koppintva oda ugorhatsz. A fa gomb megnyitja, és húzással is váltasz a számológép és a fa között. Az eredményt hosszan nyomva kimásolhatod.

Az összeadás, a kivonás, a szorzás, az osztás és az egész kitevő addig pontos, amíg az eredmény belefér egy 64 bites egészbe. Az 1 ÷ 3 értéke 0.(3). Az 1 ÷ 6 értéke 0.1(6). Az 1 ÷ 7 értéke 0.(142857). Az 1 ÷ 8 értéke 0.125. A tökéletes köbgyök pontos marad, a (−8)^(1/3) eredménye −2. A tangens 90 foknál nincs értelmezve. A többi gyök, a szögfüggvény és a logaritmus kerekített marad, mert nem szakaszos racionális.

A 2-es, 8-as, 10-es és 16-os számrendszer azonnal átírja a beírt számot, a kész eredményt és a kifejezésben már bent lévő számokat. A törtjel minden számrendszerben működik. A tízes 0.5 tizenhatosban 0.8, kettesben 0.1.

A szinusz, a koszinusz és a tangens fokban vagy radiánban számol. A memóriagombok, a zárójelek, a hatvány, a faktoriális és a bitenkénti műveletek a billentyűzeten vannak. A Tst egy egymásba ágyazott mintát gépel be, hogy a fának legyen mit mutatnia.

Az angol és a magyar a készülék nyelvét követi. A téma automatikus, világos vagy sötét. A tizedesjel mindig pont.

A TreeCalc a készüléken fut. Nincs fiók, nincs hirdetés, és nincs követés. Az egyetlen mentett beállítás a téma.
```

### Keywords

```text
számológép,tört,tizedes,kettes,tizenhatos,postfix,infix,algebra,matematika,memória,hatvány,bit
```

94 karakter.

### What’s New, 1.0.0

```text
A TreeCalc első kiadása iPhone-ra.

- Kifejezésfa és postfix lejátszás a begépelt számításhoz
- Szakaszos tizedesek zárójelben, például 0.(3) és 0.1(6)
- 2-es, 8-as, 10-es és 16-os számrendszer, törtjeggyel is
- Pontos tört összeadásnál, kivonásnál, szorzásnál, osztásnál és egész kitevőnél
- Fok vagy radián, memória és bitenkénti műveletek
- Az angol és a magyar a készülék nyelvét követi
- Automatikus, világos és sötét téma
- Nincs fiók, nincs hirdetés, és nincs követés
```

### What’s New, számítási javítások

```text
Javítások a korábban hibás vagy félreolvasható eredményekhez.

- A tangens 90 foknál nincs értelmezve, a nagy szögek pedig helyesen redukálódnak
- A tizedes maradék pontos, ezért a 0,3 mod 0,1 eredménye 0
- Az egész kitevő és a nagy egész eredmény 64 bitig pontos marad
- A negatív számok köbgyöke működik, például a (−8)^(1/3) eredménye −2
- A megjeleníthetetlenül nagy eredmény túlcsordulásként jelenik meg
```

A következő kiadás magyar What’s New mezője.

### Copyright, Support URL, Privacy Policy URL

A copyright és a két URL mező lokalizációnként külön van. Mindkét nyelven ugyanaz megy, mint az angolnál: `2026 László Kővári`, és a fenti adatvédelmi cím.

## Az alkalmazásrekord

Apps → plusz → New App.

| Mező | Válasz |
| --- | --- |
| Platforms | iOS. A macOS, visionOS és tvOS jelölő üres |
| Name | TreeCalc |
| Primary language | English (U.S.) |
| Bundle ID | `com.lkovari.mobile.apps.treecalc` |
| SKU | `treecalc-ios` |
| User Access | Full Access |

A név és a bundle azonosító a létrehozás után nem cserélhető. Ha a Connect a nevet foglaltnak jelzi, a mentés hibája dönt.

## App Information

| Mező | Válasz |
| --- | --- |
| Primary category | Utilities |
| Secondary category | Education |
| Content Rights | Nem. Az alkalmazás saját számológép. Harmadik fél tartalmát nem jeleníti meg |
| License Agreement | Az Apple szokásos EULA-ja. Saját szöveg nem kell |
| Age Rating | A következő szakasz. Az eredmény 4+ |

A bináris kategóriája `public.app-category.utilities`. Az elsődleges kategória ezzel egyezzen. A másodlagos Education a kifejezésfa bemutató szerepe miatt való.

A Content Rights kérdés azt kérdezi, hogy az app tartalmaz, mutat vagy elér-e olyan tartalmat, amelyhez harmadik féltől jog kell. A Névjegy linkjei a Safariban nyílnak, a saját tárolóra és a saját korábbi oldalra. A válasz: Nem.

## Korhatár

Az űrlap az App Information → Age Rating alatt van. Minden gyakoriság None. Minden igen/nem képesség Nem. Az Apple a kérdéseket néha átnevezi; a tartalom szerint válaszolj. A várható globális eredmény 4+. Régebbi rendszeren is 4+. Brazília önminősítése AL, Korea All, Vietnam 00+. Unrated eredménnyel az app az App Store-ba nem tehető ki.

### In-App Controls

| Kérdés | Válasz |
| --- | --- |
| Parental Controls | Nem |
| Age Assurance | Nem |

### Capabilities

| Kérdés | Válasz |
| --- | --- |
| Unrestricted Web Access | Nem |
| User-Generated Content | Nem |
| Social Media | Nem |
| Messaging and Chat | Nem |
| Advertising | Nem |

A Névjegy a tájékoztatót, a GitHub-tárolót és a korábbi iOS oldalt a Safarinak adja, a támogatást a Mailnek. Beépített böngésző, címmező és tetszőleges weboldal nincs, ezért a webes hozzáférés válasza Nem. Egy Igen ide 16+-ra emelné a korhatárt.

### Mature Themes

| Kérdés | Válasz |
| --- | --- |
| Profanity or Crude Humor | None |
| Horror/Fear Themes | None |
| Alcohol, Tobacco, or Drug Use or References | None |

### Medical or Wellness

| Kérdés | Válasz |
| --- | --- |
| Medical or Treatment Information | None |
| Health or Wellness Topics | None |

### Sexuality or Nudity

| Kérdés | Válasz |
| --- | --- |
| Mature or Suggestive Themes | None |
| Sexual Content or Nudity | None |
| Graphic Sexual Content and Nudity | None |

### Violence

| Kérdés | Válasz |
| --- | --- |
| Cartoon or Fantasy Violence | None |
| Realistic Violence | None |
| Prolonged Graphic or Sadistic Realistic Violence | None |
| Guns or Other Weapons | None |

### Chance-Based Activities

| Kérdés | Válasz |
| --- | --- |
| Gambling | Nem |
| Simulated Gambling | None |
| Contests | None |
| Loot Boxes | Nem |

### Gyerek kategória

A Kids kategóriát hagyd ki. A 4+ korhatár és a Kids kategória két külön dolog. A tájékoztató általános közönségnek szóló számológépnek írja az appot, és kimondja, hogy 13 év alatti gyermekeknek szánt szolgáltatás nincs. Kids kategóriába tenni ezt az appot nem kell.

Mentsd a kérdőívet. Ha az eredmény magasabb, mint 4+, nézd meg, melyik sor kapott gyakoriságot vagy Igen választ, és állítsd vissza a fenti értékre.

## Ár és elérhetőség

Pricing and Availability.

| Mező | Válasz |
| --- | --- |
| Price | Free |
| Availability | Minden ország és régió |
| Pre-order | Ki |
| App Store distribution | Be |

Ingyenes apphoz ársávot nem választasz. Alkalmazáson belüli vásárlás nincs, ezért a Paid Apps szerződés, bankszámla és adóűrlap az ár miatt nem kell. Magyarországra szűkíteni lehet; az angol lokalizáció ettől megmarad. Az alapbeállítás a teljes elérhetőség.

A Business → Agreements, Tax, and Banking oldalon a Free Apps szerződés állapota Active legyen. Függő szerződésnél a beküldés nem végezhető el. A gomb az Account Holdernek aktív.

## Európai uniós kereskedői státusz

A Digital Services Act miatt a státuszt minden fióknak meg kell adnia. Enélkül az app az EU-ban, így Magyarországon sem maradhat kint. A helye: Business → Agreements → Compliance → Digital Services Act → Complete Compliance Requirements. Szerep: Account Holder vagy Admin.

A döntés a kiadóé. Az Apple nem minősít. Kereskedőnek számít, aki az appot szakmája, vállalkozása vagy foglalkozása körében teszi elérhetővé az EU áruházában. Hobbifejlesztő, kereskedelmi szándék nélkül, választhatja a „This is not a trader account” sort. Több, már kint lévő alkalmazásnál a fiók státusza gyakran már kész: ellenőrizd, mielőtt újra kitöltöd. Ennél az appnál a státusz külön is kikapcsolható, ha a fiók kereskedő, ez az app pedig nem az.

Ha a válasz kereskedő:

- egyéni tagságnál cím vagy postafiók, telefonszám és e-mail kell, és ezek megjelennek az uniós termékoldalon
- az e-mail `laszlo.kovary@gmail.com` lehet
- a címet és a telefonszámot a fiókban kell megadni; ebben a repóban nincsenek
- a telefonszámot és az e-mailt kóddal kell igazolni
- a névhez és a címhez friss igazolást kér a varázsló
- fizetési számlaadatot is kérhet, akkor is, ha az app ingyenes
- a záró nyilatkozat azt kéri, hogy a kínált termék megfelel az uniós jognak

## App Privacy

Az űrlap és a `TreeCalc/PrivacyInfo.xcprivacy` ugyanazt mondja. A manifestben a követés hamis, a gyűjtött adattípusok tömbje üres. A UserDefaults hozzáférés oka `CA92.1`: a téma (automatikus, világos, sötét) csak az app saját tárolójában van, a fejlesztőhöz nem kerül.

| Kérdés | Válasz |
| --- | --- |
| Data used to track you | Nem |
| Data collected | Nem. A címke szövege: Data Not Collected |

Precise Location, Contacts, Identifiers és a többi adattípus sor jelöletlen marad. A kifejezés, az eredmény, a memória és a fa csak használat közben létezik a készüléken. Publish után a termékoldal címkéje Data Not Collected.

## Titkosítás, reklámazonosító, képességek

| Kérdés | Válasz |
| --- | --- |
| Export compliance, ha a feltöltés mégis megkérdezi | Nem. Az app saját titkosítást nem valósít meg |
| `ITSAppUsesNonExemptEncryption` | A projektben már hamis, ezért a kérdés a feltöltéskor gyakran ki sem jön |
| Advertising Identifier (IDFA) | Nem |
| Contains ads | Nem |
| Sign in with Apple, Game Center, iCloud, push, háttérmód | Nincs, és a portálon capability-t se kapcsolj be |
| App Tracking Transparency | Nincs párbeszéd, a követés válasza Nem |

A tájékoztató titkosítás szakasza ugyanezt írja. A Safari HTTPS-e a böngésző kapcsolata, az app szolgáltatása nem.

## Képernyőképek

Előnézeti videó nem kell. Az ikont a Connect külön nem kéri: a build `AppIcon` készletéből jön. A 1024×1024 másolat alfa nélkül itt van: `docs/images/icon/AppIcon-1024.png`. A `docs/images/feature-graphics` montázs az App Store űrlapján nem szerepel.

### iPhone, kötelező

A Media Manager kötelező sora: **iPhone with Dynamic Island (medium display)**. Elfogadott álló méret: 1206×2622 vagy 1179×2556. A 1320×2868-as 6,9 hüvelykes kép ide érvénytelen, a feltöltő „File dimensions are invalid” hibát ad.

A 6,9 hüvelykes eredetik megmaradtak a `docs/images/screenshots/` mappában. A kötelező sorba a belőlük készült 1206×2622-es másolat kerül, alfa nélkül, angol felülettel. A magyar lokalizáció ugyanezt a sort használhatja.

Sorrend:

1. `docs/images/screenshots/iphone-medium/iphone-medium-calculator.png`
2. `docs/images/screenshots/iphone-medium/iphone-medium-expression-tree.png`
3. `docs/images/screenshots/iphone-medium/iphone-medium-help.png`
4. `docs/images/screenshots/iphone-medium/iphone-medium-about.png`

Az első kép a számológép. A nyitóképernyőt (`iphone-6.9-splash.png`) ne töltsd fel. Az iPad fület hagyd üresen.

### iPad

Nem kell. A target csak iPhone (`TARGETED_DEVICE_FAMILY` = 1), ezért a Connect iPad képet nem kér.

## App Review Information

| Mező | Válasz |
| --- | --- |
| Sign-in required | Ki |
| Felhasználónév, jelszó | üres |
| Contact first name | László |
| Contact last name | Kővári |
| Email | `laszlo.kovary@gmail.com` |
| Phone | A saját számod. A Connect kéri, a repó nem tartalmazza |
| Attachment | nincs |

Notes:

```text
TreeCalc is a calculator. There is no account and no sign-in.

The tree button at the top left of the calculator opens the expression tree; the back button returns. A horizontal swipe also switches between them.

Press Tst, then =, to load a nested sample and open the tree. Press 2, 8, 10, or 16 to rewrite the current value in that base. 1 ÷ 3 = shows 0.(3).

Help and About are in the menu at the top right. About opens the privacy policy in Safari:

https://lkovari.github.io/KLHome/assets/bigfiles/treecalc-ios-privacy-policy.html

The app requests no permissions. The only saved setting is the theme, stored in UserDefaults. ITSAppUsesNonExemptEncryption is false. There is no advertising and no tracking.
```

## Akadálymentesség

Az Accessibility Nutrition Labels a beküldéshez még nem kötelező. Ha a varázsló nyitva van, csak azt jelöld, amit végigpróbáltál. A sötét téma a számológépen, a fán, a súgóban és a névjegyben megvan. A lejátszás a Mozgás csökkentése mellett koppintásonként egy lépést ugrik. A VoiceOver, a Voice Control, a nagyobb szöveg, a felirat és a hangos leírás jelölőjét hagyd üresen, amíg ezekkel a teljes használatot végig nem nézted. Accessibility URL nem kell.

## Kiadás

A verzió oldal alján, Version Release:

| Mező | Válasz |
| --- | --- |
| Release | Automatically release this version |
| Phased release | Ki. Az első verziónál ez a kapcsoló nincs |

Jóváhagyás után az app a választott országokban megjelenik. Ha a jóváhagyás után előbb meg akarod nézni az oldalt, válaszd a kézi kiadást. Ilyenkor az állapot Pending Developer Release, és a Release This Version gomb teszi közzé.

A build sorban a feldolgozott 1.0.0 (1) build legyen kiválasztva. Processing állapotú build nem választható.

## Beküldés előtt

A verzió oldalon az Add for Review, majd a Submit for Review küldi el. A piszkozat önmagában nem megy review-ra.

- [ ] A Free Apps szerződés Active
- [ ] A DSA kereskedői státusz megvan, ha az app az EU-ban, így Magyarországon is elérhető
- [ ] Az adatvédelmi cím él, angolul és magyarul, iOS szöveget mutat
- [ ] Név, felirat, promóciós szöveg, leírás, kulcsszavak és copyright angolul és magyarul
- [ ] Support URL és Privacy Policy URL mindkét nyelven a fenti cím
- [ ] Kategória: Utilities, másodlagos Education. Content Rights: Nem. Licenc: szabványos EULA
- [ ] Korhatár mentve, eredmény 4+. Kids kategória nincs
- [ ] Ár: Free. Elérhetőség beállítva. Pre-order ki
- [ ] App Privacy publikálva: Data Not Collected, követés nincs
- [ ] iPhone Dynamic Island medium képek, 1206×2622, az első a számológép
- [ ] Build 1.0.0 (1) kiválasztva
- [ ] Review kapcsolattartó, telefonszám és a fenti jegyzet
- [ ] Kiadás: automatikus, vagy kézi, ha előbb meg akarod nézni az oldalt
