# Színpárosító játék

---

# A feladat célja

Összepárosítani az alakot egy ugyanolyan színű körrel.
Több fajta alak lesz pl. piros -- alma, csillag -- citrom, narancs -- narancs, hold -- fehér, stb...

# Működés

Ehhez kell egy univerzális kód, ahol meghívja az alakot (Shape), és a kört (ColorCircle) kitölti a megfelelő színnel.
Ha sikerült, meghívja a "vége" oldalt, ahol a ház ikonnal vissza lehet lépni a kezdőlapra (a "Házikó" lapra), az újra ikonnal pedig egy új feladatot hív meg véletlenszerűen kiválasztott alakkal, és a hozzá tartozó színnel.

Az alak összehúzása a színnel kattintással/ujjmozdulattal (drag) történik.
Amikor az alak rajta van/hozzáér a körhöz, akkor sikeres a játék.

## Tárolás -- Dictionary-ben (?)

Key : Shape
Value : Color (vagy ColorCircle ?)
Ez azért kell, hogy tudjuk, hogy melyik alakhoz melyik szín tartozik.

# Mindegyik alak (Shape) rendelkezik tulajdonságokkal:

## Shape object

.name (str)
.icon (str, the path to the icon, most likely: app/assets/icons/name\_icon)
.colorName
.color (rgb color)

## ColorCircle object

.colorName (str)
.color (rgb)
.circle
constructor ColorCircle(color)

# Összekötés

A két objektum között található egy szaggatott szürke nyíl, hogy mutassa az utat.

