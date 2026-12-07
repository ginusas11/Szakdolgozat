# PECS és Napirend

# Cél

A szülő össze tud állítani egy napirendet, amit szeretne követni. Ennek megfelelően az alkalmazás értesítést küld $X$ idővel előtte.
Minden tevékenységhez (fogmosás, ebéd, alvás) tartozik egy előre elkészített rajz, vagy a szülő tud fényképet feltölteni hozzá, hogy személyre szabottabb lehessen az élmény.
Az alkalmazás elsődlegesen magyar nyelven működik, a magyar idő- és dátumformátumokhoz, valamint a gyermekbarát, rövid magyar feliratokhoz igazítva.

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

* Az alkalmazás tartalmaz egy alapcsomagot egységes, letisztult, könnyen értelmezhető rajzokkal a leggyakoribb mindennapi rutinokhoz, magyar nyelvű alapértelmezett megnevezésekkel.

* Saját kép feltöltése esetén a rendszer levágja/illeszti a képet kártyaformátumra, hogy a nézet áttekinthető és zsúfoltságmentes maradjon.

* A kártyákhoz opcionálisan magyar nyelvű hangjelzés (felolvasás) vagy rövid felirat is társítható a jobb megértés érdekében.

## 3. Értesítések és átmenetek kezelése

* Az alkalmazás a beállított $X$ perccel korábban magyar nyelvű lokális értesítést küld, hogy a gyermek fel tudjon készülni a tevékenységváltásra.

* Az értesítésen megjelenik a következő tevékenység neve és vizuális kártyája (pl. *„10 perc múlva: Fogmosás”* vagy *„Most következik: Ebéd”*).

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

* **Napi napirend (`DailySchedule` & `DailyScheduleItem`):** Az adott napra példányosított teendők listája, amely tárolja az eredeti és a csúsztatott kezdési időt, az állapotot (*függőben*, *teljesítve*, *kihagyva*, *lejárt*), valamint a napi jutalompont jóváírását.

## 3. Alkalmazásfelépítés, lokalizáció és értesítések

* **Magyar nyelvű lokalizáció (`hu_HU`):** Az alkalmazás elsődleges nyelve a magyar (`flutter_localizations`, `intl`). Ennek megfelelően 24 órás időformátumot (`HH:mm`), hétfői hétkezdést és magyar dátumformátumokat használ.

* **Nyelvfüggetlen technikai kulcsok és fájlnévkezelés:** A beépített PECS-kártyák technikai azonosítója (`card_ref`, pl. `brush_teeth`) nyelvfüggetlen, míg a megjelenített név magyar nyelvű. A saját feltöltött képek UUID-alapú fájlnévvel mentődnek, így az ékezetes tevékenységnevek nem okoznak fájlrendszeri hibát.

* **Lokális értesítések:** A rendszer minden aktív napi tevékenységhez egyedi azonosítóval ütemezi a magyar nyelvű előjelző értesítést ($X$ perccel a kezdés előtt). Napközbeni csúszás, kihagyás vagy szerkesztés esetén az érintett értesítések azonnal újraszámolódnak.

* **Média- és PECS-kártya kezelés:** A beépített rajzok az alkalmazás erőforrásaiból töltődnek be, míg a saját képek helyben optimalizálva (kártyaméretre vágva) mentődnek, és felhőn keresztül elérhetők a többi eszközön is.

# SQLite Adatbázisterv

## 1. Tervezési alapelvek

* **Sablon és napi futás szétválasztása:** A `schedule_templates` és `template_items` táblák őrzik az alap napirendet, míg a `daily_schedules` és `daily_schedule_items` a konkrét nap állapotaival dolgozik (csúszás, kihagyás, kipipálás), így a napi módosítások nem rontják el a sablont.

* **Offline-first + felhőszinkron:** Minden rekord UUID azonosítót, `updated_at` időbélyeget és `sync_status` állapotot (`synced`, `pending_upload`, `pending_delete`) kap, hogy hálózat nélkül is működjön, és visszakapcsolódáskor ütközésmentesen szinkronizálódjon.

* **Időtárolás percben:** A kezdési időpontok és az $X$ perces értesítési eltolások éjféltől számított percekben (`0`–`1439`) szerepelnek, ami megkönnyíti a csúsztatást (`+10`, `+15` perc) és az értesítési időpont kiszámítását.

* **Kártya- és képbiztonság:** A PECS-kártyák `card_type` (`preset`, `custom_photo`, `fallback`) és `card_ref` mezőkkel hivatkoznak a beépített rajzra vagy helyi fájlra, kiegészítve a `cloud_image_url` mezővel a többeszközös eléréshez.

## 2. Táblák és mezők áttekintése

| Tábla | Feladata | Kulcsmezők / különlegességek | 
| ----- | ----- | ----- | 
| `schedule_templates` | Mentett napirendek (*Hétköznapi*, *Hétvégi*, *Speciális*) | `id` (PK, UUID), `name`, `is_active` (0/1), `created_at`, `updated_at`, `sync_status` | 
| `template_items` | Sablonhoz tartozó tevékenységek és alap PECS-beállítások | `id` (PK), `template_id` (FK -> `schedule_templates`), `start_minutes`, `notify_before_minutes`, `card_type`, `card_ref`, `cloud_image_url`, `audio_ref` | 
| `daily_schedules` | Egy adott nap (`YYYY-MM-DD`) napirendi példánya | `id` (PK), `schedule_date` (UNIQUE), `source_template_id` (FK), `reward_point_awarded` (0/1), `sync_status` | 
| `daily_schedule_items` | Az adott nap teendői (csúszás, állapot, értesítés ID) | `planned_start_minutes`, `effective_start_minutes`, `status` (`pending`, `completed`, `skipped`, `expired`), `notification_id`, `completed_at` | 
| `reward_ledger` | Jutalompontok nyilvántartása a napi teljesítésekhez | `id` (PK), `schedule_date` (UNIQUE), `points`, `reason`, `awarded_at`, `sync_status` | 

## 3. Teljes SQLite DDL séma

```sql
PRAGMA foreign_keys = ON;

-- 1. Napirend sablonok (Hétköznapi, Hétvégi, Speciális)
CREATE TABLE IF NOT EXISTS schedule_templates (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 0 CHECK (is_active IN (0, 1)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'pending_upload'
    CHECK (sync_status IN ('synced', 'pending_upload', 'pending_delete'))
);

-- 2. Sablon tevékenységek
CREATE TABLE IF NOT EXISTS template_items (
  id TEXT PRIMARY KEY,
  template_id TEXT NOT NULL,
  title TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  start_minutes INTEGER NOT NULL CHECK (start_minutes >= 0 AND start_minutes < 1440),
  notify_before_minutes INTEGER NOT NULL DEFAULT 10 CHECK (notify_before_minutes >= 0),
  card_type TEXT NOT NULL DEFAULT 'preset'
    CHECK (card_type IN ('preset', 'custom_photo', 'fallback')),
  card_ref TEXT NOT NULL,
  cloud_image_url TEXT,
  audio_ref TEXT,
  updated_at INTEGER NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'pending_upload'
    CHECK (sync_status IN ('synced', 'pending_upload', 'pending_delete')),
  FOREIGN KEY (template_id) REFERENCES schedule_templates(id) ON DELETE CASCADE
);

-- 3. Napi napirend példányok (adott napra generálva)
CREATE TABLE IF NOT EXISTS daily_schedules (
  id TEXT PRIMARY KEY,
  schedule_date TEXT NOT NULL UNIQUE, -- formátum: 'YYYY-MM-DD'
  source_template_id TEXT,
  reward_point_awarded INTEGER NOT NULL DEFAULT 0 CHECK (reward_point_awarded IN (0, 1)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'pending_upload'
    CHECK (sync_status IN ('synced', 'pending_upload', 'pending_delete')),
  FOREIGN KEY (source_template_id) REFERENCES schedule_templates(id) ON DELETE SET NULL
);

-- 4. Napi tevékenység-példányok (élőhelyzetek, csúszások, állapotok)
CREATE TABLE IF NOT EXISTS daily_schedule_items (
  id TEXT PRIMARY KEY,
  daily_schedule_id TEXT NOT NULL,
  template_item_id TEXT,
  title TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  planned_start_minutes INTEGER NOT NULL CHECK (planned_start_minutes >= 0 AND planned_start_minutes < 1440),
  effective_start_minutes INTEGER NOT NULL CHECK (effective_start_minutes >= 0 AND effective_start_minutes < 1440),
  notify_before_minutes INTEGER NOT NULL DEFAULT 10 CHECK (notify_before_minutes >= 0),
  card_type TEXT NOT NULL DEFAULT 'preset'
    CHECK (card_type IN ('preset', 'custom_photo', 'fallback')),
  card_ref TEXT NOT NULL,
  cloud_image_url TEXT,
  audio_ref TEXT,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'completed', 'skipped', 'expired')),
  notification_id INTEGER NOT NULL,
  completed_at INTEGER,
  updated_at INTEGER NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'pending_upload'
    CHECK (sync_status IN ('synced', 'pending_upload', 'pending_delete')),
  FOREIGN KEY (daily_schedule_id) REFERENCES daily_schedules(id) ON DELETE CASCADE,
  FOREIGN KEY (template_item_id) REFERENCES template_items(id) ON DELETE SET NULL
);

-- 5. Jutalompont napló (napi sikeres teljesítéshez kötve)
CREATE TABLE IF NOT EXISTS reward_ledger (
  id TEXT PRIMARY KEY,
  schedule_date TEXT NOT NULL UNIQUE,
  points INTEGER NOT NULL DEFAULT 1 CHECK (points > 0),
  reason TEXT NOT NULL DEFAULT 'Napi napirend teljesítve',
  awarded_at INTEGER NOT NULL,
  sync_status TEXT NOT NULL DEFAULT 'pending_upload'
    CHECK (sync_status IN ('synced', 'pending_upload', 'pending_delete'))
);

-- Indexek a gyors lekérdezésekhez és szinkronizáláshoz
CREATE INDEX IF NOT EXISTS idx_template_items_template_order
  ON template_items(template_id, sort_order);

CREATE INDEX IF NOT EXISTS idx_daily_items_schedule_order
  ON daily_schedule_items(daily_schedule_id, sort_order);

CREATE INDEX IF NOT EXISTS idx_daily_items_status
  ON daily_schedule_items(daily_schedule_id, status);

CREATE INDEX IF NOT EXISTS idx_templates_sync_status
  ON schedule_templates(sync_status);

CREATE INDEX IF NOT EXISTS idx_daily_items_sync_status
  ON daily_schedule_items(sync_status);
```

## 4. Gyakori műveletek lekérdezési mintái

* **Aktív sablon lekérése:**
  `SELECT * FROM schedule_templates WHERE is_active = 1 LIMIT 1;`

* **Adott nap teendői sorrendben:**
  `SELECT * FROM daily_schedule_items WHERE daily_schedule_id = ? AND sync_status != 'pending_delete' ORDER BY sort_order ASC, effective_start_minutes ASC;`

* **Jutalompont-feltétel ellenőrzése (nincs `pending` vagy `expired` elem):**
  `SELECT COUNT(*) FROM daily_schedule_items WHERE daily_schedule_id = ? AND status NOT IN ('completed', 'skipped') AND sync_status != 'pending_delete';`

* **Szinkronizálásra váró elemek összegyűjtése:**
  `SELECT * FROM daily_schedule_items WHERE sync_status != 'synced';`