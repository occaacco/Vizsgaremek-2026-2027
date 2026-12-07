# Horgászegyesület kezelő és segítő webprogram

> **Projektterv:** horgászegyesületek tagnyilvántartása, horgászversenyek és közösségi tevékenységek kezelése, valamint a kötelező tagdíjak befizetési állapotának követése MySQL, Node.js, Express és React segítségével.
> **Közreműködők:** Arany Csongor Zsombor, Benkő Sámuel
![MySQL](https://img.shields.io/badge/MySQL-adatbázis-4479A1?logo=mysql&logoColor=white) ![Node.js](https://img.shields.io/badge/Node.js-backend-339933?logo=nodedotjs&logoColor=white) ![React](https://img.shields.io/badge/React-frontend-149ECA?logo=react&logoColor=white) ![Állapot](https://img.shields.io/badge/%C3%A1llapot-tervez%C3%A9s_alatt-orange)

## 📑 Tartalomjegyzék

1. [A projekt célja](#a-projekt-célja)
2. [Fő funkciók](#fő-funkciók)
3. [Egyéb funkciók](#egyéb-funkciók)
4. [Rendszerarchitektúra](#rendszerarchitektúra)
5. [Egyedkapcsolat-diagram](#egyedkapcsolat-diagram)
6. [ER-diagram](#ER-diagram)
7. [REST API terv](#rest-api-terv)
8. [React felület](#react-felület)
9. [Tesztelési terv](#tesztelési-terv)
10. [Dokumentáció és források](#dokumentáció-és-források)
11. [Projektcsapat és feladatmegosztás](#projektcsapat-és-feladatmegosztás)
12. [Telepítés és futtatás](#telepítés-és-futtatás)

---

## A projekt célja

A horgászegyesületek belső ügyviteli és tagportál webalkalmazásának **tervezett** megoldása. Támogatja az egyesületi tagok nyilvántartását, a horgászversenyek és közösségi tevékenységek (például parttakarítás, telepítés, közgyűlés) meghirdetését, a jelentkezések kezelését, valamint a kötelező tagdíjak befizetési státuszának átlátható nyomon követését.

> Ez a README jelenleg a projekt **tervét** dokumentálja. A backend, a frontend, az adatbázis-scriptek és a Docker-konfiguráció még nincs kész.

## Fő funkciók

| Modul | Elvárt funkció |
|---|---|
| Tagkezelés | Tagok felvétele, szerkesztése, listázása, tagsági státusz kezelése |
| Tagdíj | Éves/időszakos kötelező tagdíj előírása, befizetés rögzítése, befizetettség ellenőrzése |
| Versenyhirdetések | Horgászversenyek kiírása (időpont, helyszín, létszámkeret, nevezési feltétel) és módosítása |
| Versenyjelentkezés | Tagok jelentkezése versenyekre, jelentkezés visszavonása, vezetők általi jelentkezőlista-megtekintés |
| Közösségi tevékenységek | Közösségi programok meghirdetése, tagok jelentkezése és résztvevők listázása |
| Jogosultságok | Egyesületi vezető / adminisztrátor és egyesületi tag szerepkörök elkülönítése |
| Statisztika | Aktív tagok száma, tagdíj-teljesítési arány, eseményenkénti jelentkezésszám |

## Egyéb funkciók

- Az új felhasználók tudnak regisztrálni egyesületi tagként vagy vezetőként.
- Ha egy tag regisztrál, a vezetőnek meg kell erősítenie, hogy a tag csatlakozhat-e.
- Ha a tagok befizetett összege negatív (vagyis többet fizetett mint amennyit kellett volna), akkor az oldal ezt jelzi a Tagnak.
- A tag kérheti, hogy a túlfizetést visszakérje, ezt az egyesület vezetője látni fogja.
- Ugyanaz a tag ugyanarra a versenyre vagy közösségi tevékenységre nem jelentkezhet duplikáltan.
- Betelt létszámú vagy lezárt/törölt eseményre a rendszer megakadályozza az új jelentkezést. Az egyesület vezető törölheti az összes lezárt eseményt.
- Csak egyesületi vezető hozhat létre verseny- vagy közösségi hirdetést, kezelhet tagokat és tekintheti meg a teljes jelentkezőlistát.
- A backend minden bemeneti adatot ellenőriz, és paraméterezett SQL-lekérdezéseket használ.
- A személyes tagi és pénzügyi adatokhoz csak jogosultsággal lehet hozzáférni, a lezárt nyilvántartások megőrzése pedig elsőbbséget élvez a fizikai törléssel szemben.

## Rendszerarchitektúra

```mermaid
flowchart TD
    R["React frontend"] -->|"HTTP / JSON"| N["Node.js + Express REST API"]
    N -->|"SQL"| M[("MySQL")]
    P["phpMyAdmin"] --> M
```

A frontend nem csatlakozik közvetlenül az adatbázishoz. A backend ellenőrzi a beérkező kéréseket és jogosultságokat, végrehajtja az üzleti szabályokat, majd JSON-választ ad.

## Egyedkapcsolat-diagram

**[Egyedkapcsolat-diagram megnyitása](docs/images/adatmodell.png)**

## ER-diagram

```mermaid
erDiagram
    TELEPULES_KULSO {
        int iranyitoszam PK
        string telepules_nev
    }

    TAG {
        int tag_id PK
        string nev
        int iranyitoszam FK
        string utca_hazszam
        string email UK
        string telefonszam
        string jelszo_hash
        string szerepkor
        datetime regisztracio_datum
    }

    TAG_SZAMLASZAM {
        int szamlaszam_id PK
        int tag_id FK
        string szamlaszam
        string megnevezes
        boolean alapertelmezett_e
    }

    DIJAK {
        int dij_id PK
        int tag_id FK
        int ev
        decimal eloirt_osszeg
        decimal befizetett_osszeg
        boolean tulfizetes_visszakeres
        datetime modositva_datum
    }

    TULFIZETES_VISSZATERITES {
        int visszaterites_id PK
        int dij_id FK
        int tag_id FK
        int szamlaszam_id FK
        int ugyintezo_tag_id FK
        decimal kert_osszeg
        boolean visszafizetve
        datetime kervenyezve_datum
        datetime teljesitve_datum
    }

    VERSENY {
        int verseny_id PK
        int letrehozo_id FK
        string cim
        datetime idopont
        string helyszin
        int letszamkeret
        string nevezesi_feltetel
        string leiras
        boolean lezarult
    }

    VERSENY_JELENTKEZES {
        int jelentkezes_id PK
        int verseny_id FK
        int tag_id FK
        datetime jelentkezes_datum
        boolean jelentkezett
        boolean megjelent
        string szektor
        decimal fogott_ossz_suly_kg
        decimal legnagyobb_hal_kg
        int helyezes
    }

    TEVEKENYSEG_TIPUSOK {
        int tipus_id PK
        string tipus
    }

    KOZOSSEGI_TEVEKENYSEG {
        int tevekenyseg_id PK
        int letrehozo_id FK
        int tipus_id FK
        string cim
        datetime idopont
        string helyszin
        int letszamkeret
        string leiras
        boolean lezarult
    }

    TEVEKENYSEG_JELENTKEZES {
        int jelentkezes_id PK
        int tevekenyseg_id FK
        int tag_id FK
        datetime jelentkezes_datum
        boolean jelentkezett
        boolean megjelent
    }

    KOZLEMENY {
        int kozlemeny_id PK
        int szerzo_id FK
        string cim
        string tartalom
        string kategoria
        datetime publikalas_datum
        boolean csak_tagoknak
    }

    KOZOSSEGI_FOGAS {
        int fogas_id PK
        int tag_id FK
        string halfaj
        decimal suly_kg
        int hossz_cm
        string helyszin
        string csali_modszer
        string kep_url
        datetime fogas_idopont
    }

    TELEPULES_KULSO ||--o{ TAG : "meghatarozza"
    TAG ||--o{ TAG_SZAMLASZAM : "birtokolja"
    TAG ||--o{ DIJAK : "rendelkezik"
    DIJAK ||--o{ TULFIZETES_VISSZATERITES : "keletkezteti"
    TAG ||--o{ TULFIZETES_VISSZATERITES : "kervenyezi"
    TAG_SZAMLASZAM ||--o{ TULFIZETES_VISSZATERITES : "celszamla"
    TAG ||--o{ TULFIZETES_VISSZATERITES : "intezkedik_vezeto"
    TAG ||--o{ VERSENY : "meghirdeti_vezeto"
    TAG ||--o{ VERSENY_JELENTKEZES : "jelentkezik"
    VERSENY ||--o{ VERSENY_JELENTKEZES : "tartalmazza"
    TAG ||--o{ KOZOSSEGI_TEVEKENYSEG : "meghirdeti_vezeto"
    TEVEKENYSEG_TIPUSOK ||--o{ KOZOSSEGI_TEVEKENYSEG : "besorolja"
    TAG ||--o{ TEVEKENYSEG_JELENTKEZES : "jelentkezik"
    KOZOSSEGI_TEVEKENYSEG ||--o{ TEVEKENYSEG_JELENTKEZES : "tartalmazza"
    TAG ||--o{ KOZLEMENY : "publikalja_vezeto"
    TAG ||--o{ KOZOSSEGI_FOGAS : "megosztja_tag"
```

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

*A felsorolt REST API tervek nem véglegesek.*

## React felület

A weboldal reszponzív, modern és letisztult lesz. A cél hogy egyaránt egyértelmű legyen az egyesület vezetők és a tagok számára is a felhasználói felület.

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

**Fullstack szemléletben** osztjuk meg a feladatokat, vagyis mind a ketten részt veszünk a projekt teljes fejlesztésében. A feladatok modulonként vagy funkciónként (például tagkezelés, tagdíjak, versenyek, közösségi tevékenységek) oszlanak meg, a tervezés és a tesztelés pedig közös felelősség.

### Verziókezelési munkamenet

1. Egy feladathoz külön fejlesztői ág (`feature/...`) készül.
2. A módosítást a fejlesztő teszteli és dokumentálja.
3. Pull requestben történik a kódellenőrzés.
4. A jóváhagyott változtatás a `main` ágba kerül.
5. A projekt állapota a README tesztelési ellenőrzőlistájában követhető.

## Telepítés és futtatás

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

---

[⬆ Vissza a tartalomjegyzékhez](#tartalomjegyzék)
