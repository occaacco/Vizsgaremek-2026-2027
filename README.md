# Horgászegyesület kezelő és segítő webprogram – Horgászegyesületi ügyviteli és közösségi REST API

> **Projektterv:** horgászegyesületek tagnyilvántartása, horgászversenyek és közösségi tevékenységek kezelése, valamint a kötelező tagdíjak befizetési állapotának követése MySQL, Node.js, Express és React segítségével.

![MySQL](https://img.shields.io/badge/MySQL-adatbázis-4479A1?logo=mysql&logoColor=white) ![Node.js](https://img.shields.io/badge/Node.js-backend-339933?logo=nodedotjs&logoColor=white) ![React](https://img.shields.io/badge/React-frontend-149ECA?logo=react&logoColor=white) ![Állapot](https://img.shields.io/badge/%C3%A1llapot-tervez%C3%A9s_alatt-orange)

## 📑 Tartalomjegyzék

1. [A projekt célja](#a-projekt-célja)
2. [Funkcionális követelmények](#funkcionális-követelmények)
3. [Rendszerarchitektúra](#rendszerarchitektúra)
4. [Adatmodell](#adatmodell)
5. [Egyed–kapcsolat diagram](#egyedkapcsolat-diagram)
6. [Adatbázistáblák](#adatbázistáblák)
7. [REST API terv](#rest-api-terv)
8. [React felület](#react-felület)
9. [Projektstruktúra](#projektstruktúra)
10. [Fejlesztési ütemterv](#fejlesztési-ütemterv)
11. [Üzleti szabályok](#üzleti-szabályok)
12. [Tesztelési terv](#tesztelési-terv)
13. [Dokumentáció és források](#dokumentáció-és-források)
14. [Projektcsapat és feladatmegosztás](#projektcsapat-és-feladatmegosztás)
15. [Telepítés és futtatás](#telepítés-és-futtatás)
16. [Átadási feltételek](#átadási-feltételek)

---

## A projekt célja

A **HorgászEgyesület Pro** egy horgászegyesületek belső ügyviteli és tagportál webalkalmazásának **tervezett** megoldása. Támogatja az egyesületi tagok nyilvántartását, a horgászversenyek és közösségi tevékenységek (például parttakarítás, telepítés, közgyűlés) meghirdetését, a jelentkezések kezelését, valamint a kötelező tagdíjak befizetési státuszának átlátható nyomon követését. A React a felhasználói felületet, a Node.js + Express a REST API-t, a MySQL pedig az adatok tartós tárolását biztosítja.

### Célcsoport és oktatási célok

Az alkalmazás tervezett felhasználói az egyesület vezetői / adminisztrátorai, valamint a nyilvántartott horgásztagok. A szoftverfejlesztő és -tesztelő vizsgaremek gyakoroltatja a relációs adatbázis-tervezést, az SQL-lekérdezések és tranzakciók írását, a REST API fejlesztését, a React komponensek kialakítását, a funkcionális és integrációs tesztelést, valamint a műszaki dokumentálást.

**Tervezett végeredmény:** az egyesület vezetője felveszi és szerkeszti a tagokat, rögzíti a tagdíjbefizetéseket, verseny- és közösségi eseményhirdetést indít, és megtekinti a jelentkezők listáját. A bejelentkezett tag áttekinti az eseményeket, jelentkezik a versenyekre és tevékenységekre, valamint ellenőrzi, hogy befizette-e a kötelező tagdíjat.

> [!NOTE]
> Ez a README jelenleg a projekt **tervét** dokumentálja. A backend, a frontend, az adatbázis-scriptek és a Docker-konfiguráció későbbi megvalósítási lépések; jelenleg nem állítjuk, hogy futtatható alkalmazás tartozik a csomaghoz.

## Funkcionális követelmények

| Modul | Elvárt funkció |
|---|---|
| Tagkezelés | Tagok felvétele, szerkesztése, listázása, tagsági státusz kezelése |
| Tagdíj | Éves/időszakos kötelező tagdíj előírása, befizetés rögzítése, befizetettség ellenőrzése |
| Versenyhirdetések | Horgászversenyek kiírása (időpont, helyszín, létszámkeret, nevezési feltétel) és módosítása |
| Versenyjelentkezés | Tagok jelentkezése versenyekre, jelentkezés visszavonása, vezetők általi jelentkezőlista-megtekintés |
| Közösségi tevékenységek | Közösségi programok meghirdetése, tagok jelentkezése és résztvevők listázása |
| Jogosultságok | Egyesületi vezető / adminisztrátor és egyesületi tag szerepkörök elkülönítése |
| Statisztika | Aktív tagok száma, tagdíj-teljesítési arány, eseményenkénti jelentkezésszám |

## Rendszerarchitektúra

```mermaid
flowchart TD
    R["React frontend"] -->|"HTTP / JSON"| N["Node.js + Express REST API"]
    N -->|"SQL"| M[("MySQL")]
    P["phpMyAdmin"] --> M
```

A frontend nem csatlakozik közvetlenül az adatbázishoz. A backend ellenőrzi a beérkező kéréseket és jogosultságokat, végrehajtja az üzleti szabályokat, majd JSON-választ ad.

## Adatmodell

Az adatmodell a táblák oszlopait, adattípusait, valamint az elsődleges (`PK`) és idegen (`FK`) kulcsokat mutatja, biztosítva a tagok, tagdíjak, versenyek, közösségi tevékenységek és jelentkezések kapcsolatát.

![HorgászEgyesület Pro MySQL adatmodell](docs/images/adatmodell.png)

**[Adatmodell megnyitása teljes méretben](docs/images/adatmodell.png)**

## Egyedkapcsolat diagram

Az ER-diagram a rendszer üzleti egyedeit és a közöttük lévő kapcsolatokat mutatja. Egy taghoz több tagdíjbefizetési rekord és több eseményjelentkezés tartozhat, míg egy versenyhez vagy közösségi tevékenységhez több jelentkezés kapcsolódhat (tag–esemény összetett vagy egyedi jelentkezési szabály mellett).

![HorgászEgyesület Pro egyed-kapcsolat diagram](docs/images/egyed_kapcsolat.png)

**[Egyed–kapcsolat diagram megnyitása teljes méretben](docs/images/egyed_kapcsolat.png)**

## Adatbázistáblák

<details>
<summary><strong>tagok</strong> – egyesületi tagok és bejelentkezési adatok</summary>

`id` (PK), `tagsagi_szam` (UNIQUE), `nev`, `email` (UNIQUE), `jelszo_hash`, `telefon`, `szuletesi_datum`, `lakcim`, `szerepkor`, `aktiv_e`, `letrehozva`.

- `szerepkor`: `tag` vagy `vezeto` (adminisztrátor).
- `tagsagi_szam` és `email`: egyedi azonosítók a félreérthető nyilvántartás elkerülésére.
- `jelszo_hash`: a jelszót csak ellenőrzésre alkalmas, korszerű hash formájában szabad tárolni.

</details>

<details>
<summary><strong>tagdijak</strong> – kötelező tagdíjak és befizetési nyilvántartás</summary>

`id` (PK), `tag_id` (FK), `ev`, `osszeg`, `befizetve_e`, `befizetes_datuma`, `megjegyzes`.

- Egy adott `tag_id` + `ev` pároshoz egy kötelező éves tagdíj-rekord tartozik (`UNIQUE (tag_id, ev)`).
- `befizetve_e`: logikai/állapotjelző (`1` = befizetve, `0` = nem befizetve / hátralékos); befizetéskor a `befizetes_datuma` kitöltésre kerül.

</details>

<details>
<summary><strong>versenyek</strong> – meghirdetett horgászversenyek</summary>

`id` (PK), `letrehozo_id` (FK -> `tagok.id`), `cim`, `leiras`, `helyszin`, `kezdes_datum`, `jelentkezesi_hatarido`, `max_letszam`, `statusz`.

- `statusz`: `nyitott`, `lezart` vagy `torolve`.
- `letrehozo_id`: a hirdetést kiíró egyesületi vezető azonosítója.

</details>

<details>
<summary><strong>verseny_jelentkezesek</strong> – versenyre jelentkezett tagok</summary>

`id` (PK), `verseny_id` (FK -> `versenyek.id`), `tag_id` (FK -> `tagok.id`), `jelentkezes_datuma`, `allapot`.

- `UNIQUE (verseny_id, tag_id)`: ugyanaz a tag ugyanarra a versenyre csak egyszer jelentkezhet aktívan.
- `allapot`: `jelentkezve`, `visszavonva` vagy `elfogadva`.

</details>

<details>
<summary><strong>kozossegi_tevekenysegek</strong> – meghirdetett közösségi programok és tevékenységek</summary>

`id` (PK), `letrehozo_id` (FK -> `tagok.id`), `cim`, `leiras`, `helyszin`, `esemeny_datum`, `max_letszam`, `statusz`.

- `statusz`: `nyitott`, `lezart` vagy `torolve`.
- Alkalmas például vízparti takarítás, haltelepítés, karbantartás vagy egyesületi nap meghirdetésére.

</details>

<details>
<summary><strong>tevekenyseg_jelentkezesek</strong> – közösségi tevékenységre jelentkezett tagok</summary>

`id` (PK), `tevekenyseg_id` (FK -> `kozossegi_tevekenysegek.id`), `tag_id` (FK -> `tagok.id`), `jelentkezes_datuma`, `allapot`.

- `UNIQUE (tevekenyseg_id, tag_id)`: egy tag egy adott közösségi tevékenységre legfeljebb egyszer jelentkezhet.
- `allapot`: `jelentkezve`, `visszavonva` vagy `reszt_vett`.

</details>

## REST API terv

| Metódus | Végpont | Feladat |
|---|---|---|
| `GET` | `/api/tagok` | Tagok listázása (vezetői jogosultsággal) |
| `POST` | `/api/tagok` | Új tag felvétele |
| `PATCH` | `/api/tagok/:id` | Tag adatainak vagy státuszának módosítása |
| `GET` | `/api/tagdijak/sajat` | Bejelentkezett tag saját tagdíjbefizetési állapotának lekérdezése |
| `POST` | `/api/tagdijak` | Kötelező tagdíj előírása vagy befizetésének rögzítése |
| `GET` | `/api/versenyek` | Meghirdetett versenyek listázása |
| `POST` | `/api/versenyek` | Új versenyhirdetés indítása (vezetői jogosultsággal) |
| `POST` | `/api/versenyek/:id/jelentkezes` | Tag jelentkezése versenyre |
| `GET` | `/api/versenyek/:id/jelentkezok` | Verseny jelentkezőinek listázása (vezetői jogosultsággal) |
| `GET` | `/api/tevekenysegek` | Közösségi tevékenységek listázása |
| `POST` | `/api/tevekenysegek` | Új közösségi tevékenység meghirdetése (vezetői jogosultsággal) |
| `POST` | `/api/tevekenysegek/:id/jelentkezes` | Tag jelentkezése közösségi tevékenységre |

Későbbi végpontcsoportok: `/api/auth`, `/api/tevekenysegek/:id/jelentkezok`, `/api/statisztikak`.

<details>
<summary><strong>Példa HTTP-kérés és tervezett válasz (tagdíjállapot ellenőrzése)</strong></summary>

```http
GET /api/tagdijak/sajat?ev=2026
```

```json
{
  "tag_id": 7,
  "tagsagi_szam": "HE-2026-007",
  "ev": 2026,
  "osszeg": 35000,
  "befizetve_e": true,
  "befizetes_datuma": "2026-02-14"
}
```

</details>

## React felület

A tervezett oldalak: **bejelentkezés**, **tagi áttekintő (tagdíjállapot és események)**, **versenyek és jelentkezés**, **közösségi tevékenységek**, **tagkezelés (vezetői)**, **eseményhirdetés és jelentkezők (vezetői)**, valamint **statisztikák**. A felületek külön jelezzék a betöltés, mentés, sikertelen kérés és üres találat állapotát.

## Projektstruktúra

```text
HorgaszEgyesuletPro/
├── Backend/
│   └── src/
│       ├── config/
│       ├── routes/
│       ├── controllers/
│       ├── services/
│       ├── models/
│       ├── middleware/
│       └── app.js
├── Frontend/
│   └── src/
├── database/
│   ├── schema.sql
│   └── seed.sql
├── docs/
│   └── images/
│       ├── adatmodell.png
│       └── egyed_kapcsolat.png
├── compose.yaml
└── README.md
```

*A fenti fa a későbbi teljes alkalmazás célstruktúrája. A most átadott dokumentációs csomag a README-t és a két képet tartalmazza.*

## Fejlesztési ütemterv

| Szakasz | Tanóra |
|---|---:|
| Követelmények és specifikáció | 3 |
| Adatbázis-tervezés | 6 |
| MySQL és SQL-lekérdezések | 6 |
| Express előkészítése | 3 |
| Tagok és tagdíjak REST API | 9 |
| Versenyek, tevékenységek és jelentkezések | 9 |
| Jogosultságok és hitelesítés | 6 |
| React alapok | 6 |
| React–API integráció | 9 |
| Docker és tesztelés | 6 |
| Dokumentáció és projektvédés | 6 |
| **Összesen** | **75** |

## Üzleti szabályok

- Kötelező tagdíj összege és létszámkeret nem lehet negatív (`>= 0`, illetve `> 0` a létszámkeretnél).
- Ugyanaz a tag ugyanarra a versenyre vagy közösségi tevékenységre nem jelentkezhet duplikáltan.
- Betelt létszámú vagy lezárt/törölt eseményre a rendszer megakadályozza az új jelentkezést.
- Csak egyesületi vezető (`vezeto`) hozhat létre verseny- vagy közösségi hirdetést, kezelhet tagokat és tekintheti meg a teljes jelentkezőlistát.
- A tagdíjbefizetés rögzítése és a kapcsolódó státuszfrissítés **egy tranzakcióban** történik.
- A backend minden bemeneti adatot ellenőriz, és paraméterezett SQL-lekérdezéseket használ.
- A személyes tagi és pénzügyi adatokhoz csak jogosultsággal lehet hozzáférni, a lezárt nyilvántartások megőrzése pedig elsőbbséget élvez a fizikai törléssel szemben.

## Tesztelési terv

- [ ] Az adatbázis táblái, egyedi és idegen kulcsai hiba nélkül létrejönnek.
- [ ] `GET /api/versenyek` és `GET /api/tevekenysegek` működik.
- [ ] Hibás azonosítóra `404`, jogosulatlan hozzáférésre `401` vagy `403` érkezik.
- [ ] Új versenyhirdetés vagy jelentkezés felvitele után `201` érkezik.
- [ ] Duplikált versenyjelentkezést vagy betelt eseményre való jelentkezést a backend elutasítja.
- [ ] A tag felületén pontosan látszik, hogy az adott évre befizette-e a kötelező tagdíjat.
- [ ] A vezetői felületen megjelennek a versenyekre és közösségi tevékenységekre jelentkezett tagok.
- [ ] Sikertelen tranzakció után az adatbázis állapota változatlan marad.
- [ ] A Docker Compose szolgáltatásai sikeresen elindulnak.

## Dokumentáció és források

- [Express útvonalkezelés](https://expressjs.com/en/guide/routing/)
- [React hivatalos oktatóanyag](https://react.dev/learn)
- [MySQL tranzakciók](https://dev.mysql.com/doc/refman/8.4/en/innodb-transaction-model.html)
- [Docker Compose](https://docs.docker.com/compose/gettingstarted/)

## Projektcsapat és feladatmegosztás

Háromfős tanulói csoport esetén az alábbi felelősségi körök alkalmazhatók. A tervezés és a tesztelés közös feladat; a szerepkörök a projekt során cserélhetők.

| Szerepkör | Elsődleges feladat |
|---|---|
| Adatbázis-fejlesztő | ER-modell, SQL-scriptek, kulcsok, tesztadatok |
| Backend-fejlesztő | Express API, üzleti logika, hitelesítés, API-tesztek |
| Frontend-fejlesztő | React felület, űrlapok, API-integráció, felhasználói tesztek |

### Verziókezelési munkamenet

1. Egy feladathoz külön fejlesztői ág (`feature/...`) készül.
2. A módosítást a fejlesztő teszteli és dokumentálja.
3. Pull requestben történik a kódellenőrzés.
4. A jóváhagyott változtatás a `main` ágba kerül.
5. A projekt állapota a README tesztelési ellenőrzőlistájában követhető.

## Telepítés és futtatás

> [!IMPORTANT]
> **Ez a fejezet előkészítés.** A jelenlegi dokumentációs csomag még nem tartalmazza a futtatáshoz szükséges backend- és frontend-projektet, illetve a `compose.yaml` fájlt. Az alábbi eljárás csak a megvalósítás után lesz használható.

### Tervezett fejlesztői környezet

- Node.js és npm
- MySQL adatbázis
- Visual Studio Code
- Postman / Thunder Client (API-teszteléshez)
- Docker Desktop és Docker Compose (konténeres futtatáshoz)

### Tervezett indítási folyamat

1. A GitHub-repozitórium klónozása.
2. Környezeti változók beállítása `.env.example` alapján.
3. A MySQL-adatbázis inicializálása a `database/schema.sql` és `database/seed.sql` fájlokkal.
4. A Node.js backend függőségeinek telepítése és szerver indítása.
5. A React frontend függőségeinek telepítése és fejlesztői szerver indítása.
6. A REST API, a tagdíj- és jelentkezési folyamatok, valamint a böngészős felület ellenőrzése.

A pontos parancsokat a tényleges projektfájlok elkészítése után dokumentáljuk, hogy a README ne tartalmazzon nem működő utasításokat.

## Átadási feltételek

Az 1.0-s verzió akkor tekinthető elkészültnek, ha:

- [ ] Az adatbázis új környezetben létrehozható és tesztadatokkal feltölthető.
- [ ] A REST API összes tervezett végpontja dokumentált és tesztelt.
- [ ] A vezetők kezelik a tagokat, hirdetnek versenyeket és közösségi tevékenységeket, és látják a jelentkezőket.
- [ ] A tagok jelentkezhetnek eseményekre és ellenőrizhetik a kötelező tagdíj befizetettségét.
- [ ] Az adatbázis-tranzakciók és jogosultsági ellenőrzések védik az adatok épségét.
- [ ] Az alkalmazás dokumentált módon elindítható.
- [ ] Elkészült a tesztjegyzőkönyv és a projektbemutató.

### Értékelés

| Terület | Pont |
|---|---:|
| Adatbázis és SQL | 20 |
| Node.js REST API | 25 |
| React frontend | 20 |
| Integráció | 15 |
| Tesztelés és hibakezelés | 10 |
| Dokumentáció és projektvédés | 10 |
| **Összesen** | **100** |

---

[⬆ Vissza a tartalomjegyzékhez](#tartalomjegyzék)
