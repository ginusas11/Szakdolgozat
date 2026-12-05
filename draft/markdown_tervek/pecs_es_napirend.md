# PECS és Napirend
---
# Célkitűzés
A szülő össze tud állítani egy napirendet, amit szeretne követni. Ennek megfelelően az alkalmazás értesítést küld $X$ idővel előtte.
Minden tevékenységhez (fogmosás, ebéd, alvás) tartozik egy előre elkészített rajz, vagy a szülő tud fényképet feltölteni hozzá, hogy személyre szabottabb lehessen az élmény.

# Működés

## 1. Napirend összeállítása (Szülői nézet)
* A szülő új napirendi elemet vehet fel, szerkeszthet vagy törölhet, illetve módosíthatja az elemek sorrendjét.
* Minden tevékenységhez beállítható:
  * **Megnevezés** (pl. *Fogmosás*, *Ebéd*, *Alvás*, *Játékidő*).
  * **Időpont / időtartam** (mikor kezdődjön a tevékenység).
  * **Értesítési időeltolás ($X$ perc)** – hány perccel a kezdés előtt küldjön előjelző értesítést az alkalmazás.
  * **Vizuális elem (PECS-kártya)** – választás az előre elkészített ikonok/rajzok közül, vagy saját fotó feltöltése/készítése a kamerával.
* Több napirend is menthető (pl. *Hétköznapi*, *Hétvégi*, *Speciális*), és a szülő kiválaszthatja, éppen melyik legyen aktív.

## 2. Vizuális kártyák (PECS) és személyre szabás
* Az alkalmazás tartalmaz egy alapcsomagot egységes, letisztult, könnyen értelmezhető rajzokkal a leggyakoribb mindennapi rutinokhoz.
* Saját kép feltöltése esetén a rendszer levágja/illeszti a képet kártyaformátumra, hogy a nézet áttekinthető és zsúfoltságmentes maradjon.
* A kártyákhoz opcionálisan hangjelzés vagy rövid felirat is társítható a jobb megértés érdekében.

## 3. Értesítések és átmenetek kezelése
* Az alkalmazás a beállított $X$ perccel korábban lokális értesítést küld, hogy a gyermek fel tudjon készülni a tevékenységváltásra.
* Az értesítésen megjelenik a következő tevékenység neve és vizuális kártyája (pl. *„10 perc múlva: Fogmosás”*).

## 4. Napi követés és visszajelzés (Gyermek / Napi nézet)
* A napi nézet egyszerű, átlátható kártyákban mutatja az aktuális és a következő teendőket, elkerülve a túlzsúfolt felületet.
* Az elvégzett tevékenységek kipipálhatók vagy megjelölhetők (például teljesített állapotra váltanak), így a gyermek is látja, mi történt már meg és mi következik.
* A nap végén a napirend alaphelyzetbe állítható vagy új napként indul, és ha minden tevékenységet sikerült megcsinálni, akkor a gyermek kap egy jutalompontot.

## 5. Élőhelyzetek, csúszások és napközbeni módosítások
* **Csúszás és késleltetés:** Ha egy tevékenység elhúzódik vagy később kezdődik a tervezettnél, a szülő eltolhatja az adott elemet (pl. *+10 perc* vagy *+15 perc*), illetve igény esetén a későbbi elemeket is hozzáigazíthatja.
* **Kihagyás és sorrendváltás:** Egy adott napra bármelyik elem ideiglenesen kihagyható vagy átsorolható anélkül, hogy az alap napirend sablonja (pl. *Hétköznapi*) véglegesen elromlana.
* **Napközbeni szerkesztés és azonnali hatás:** Ha a szülő nap közben módosít egy tevékenység időpontját, értesítési idejét ($X$ perc) vagy vizuális kártyáját, a rendszer frissíti az ütemezett értesítéseket, hogy ne maradjon el vagy ne szóljon rosszkor a jelzés.
* **Lejárt vagy elmulasztott elemek:** Ha egy tevékenység időpontja értesítés vagy lezárás nélkül eltelik, az elem egyértelmű, de nem nyomasztó jelzést kap (pl. *Átugrott* / *Lejárt* vagy kézi lezárásra vár), hogy a szülő eldönthesse, bepótolják-e vagy továbblépnek.
* **Átmeneti „most történik / hamarosan” fókusz:** A tevékenységváltás közeledtével a nézet kiemelheti a soron következő PECS-kártyát, csökkentve a hirtelen váltásból fakadó bizonytalanságot.

## 6. Peremhelyzetek és adatkezelési alapelvek
* **Hiányzó vagy sérült saját kép:** Ha egy feltöltött fénykép törlődik vagy nem elérhető, a rendszer automatikusan visszaáll az alapértelmezett PECS-rajzra vagy egy semleges helyettesítő kártyára, hogy a napirend ne törjön el.
* **Értesítési engedélyek és némítás:** Ha a rendszerértesítések le vannak tiltva az eszközön, az alkalmazás finom figyelmeztetést jelez a szülői nézetben, hogy az $X$ perces előjelzések nem fognak megjelenni.
* **Tiszta, zavaró elemektől mentes felület:** A gyermek számára megjelenő felületen nincsenek felesleges gombok, beállítások vagy zsúfolt menük; a szerkesztés és a finomhangolás szülői jogosultsághoz vagy külön szülői nézethez kötött.

# Megvalósítás

## 1. Adattárolás és szinkronizáció (Offline-first + Felhő)
* **Helyi adatbázis (SQLite):** A napirendi sablonok, a napi példányok, az állapotváltozások (teljesített, kihagyott, csúsztatott elemek) és a megszerzett jutalompontok elsődlegesen lokálisan, SQLite adatbázisban tárolódnak. Ennek köszönhetően az alkalmazás internetkapcsolat nélkül is azonnal és megbízhatóan működik.
* **Felhőalapú szinkronizáció:** A szülői fiókhoz kapcsolva a módosítások (új napirend, egyedi PECS-fotók, napi előrehaladás és jutalompontok) a felhőbe is szinkronizálódnak, így több eszköz (pl. szülői telefon és a gyermek tabletje) között is naprakész marad az állapot.
* **Ütközéskezelés:** Offline módosítások után a visszakapcsolódáskor az utolsó módosítás időbélyege (`updated_at`) alapján frissülnek az adatok.

## 2. Adatmodell (Fő entitások)
* **Napirend sablon (`ScheduleTemplate`):** A mentett alapbeállítások (pl. *Hétköznapi*, *Hétvégi*, *Speciális*), amelyek nem sérülnek a napi csúszásoktól.
* **Sablon tevékenység (`TemplateItem`):** Megnevezés, kezdési időpont, értesítési eltolás ($X$ perc), PECS-kártya típusa és hivatkozása (beépített rajz vagy saját fotó), opcionális hangjelzés.
* **Napi napirend (`DailySchedule` & `DailyScheduleItem`):** Az adott napra példányosított teendők listája, amely tárolja az eredeti és a csúsztatott kezdési időt, az állapotot (*függőben*, *teljesítve*, *kihagyva*, *lejárt*), valamint a napi teljesítéshez kötött jutalompont jóváírását.

## 3. Alkalmazásfelépítés és értesítések
* **Lokális értesítések:** A rendszer minden aktív napi tevékenységhez egyedi azonosítóval ütemezi az előjelző értesítést ($X$ perccel a kezdés előtt). Napközbeni csúszás, kihagyás vagy szerkesztés esetén az érintett értesítések azonnal újraszámolódnak.
* **Média- és PECS-kártya kezelés:** A beépített rajzok az alkalmazás erőforrásaiból töltődnek be, míg a saját képek helyben optimalizálva (kártyaméretre vágva) mentődnek, és felhőn keresztül elérhetők a többi eszközön is.
* **Adatvédelem és jogosultságok:** A szülői mód és a saját fotók / értesítések kezelése átláthatóan elkülönül a gyermek nézettől, a személyes adatok és saját képek kezelése pedig a vonatkozó adatvédelmi követelményekhez igazodik.

