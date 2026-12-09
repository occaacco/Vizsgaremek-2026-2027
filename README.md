# Horgászegyesület kezelő és segítő webprogram

> **Projektterv:** horgászegyesületek tagnyilvántartása, horgászversenyek és közösségi tevékenységek kezelése, egyéb szolgáltatások nyújtása, valamint a kötelező tagdíjak befizetési állapotának követése MySQL, Node.js, Express és React segítségével.
> **Közreműködők:** Arany Csongor Zsombor, Benkő Sámuel
![MySQL](https://img.shields.io/badge/MySQL-adatbázis-4479A1?logo=mysql&logoColor=white) ![Node.js](https://img.shields.io/badge/Node.js-backend-339933?logo=nodedotjs&logoColor=white) ![React](https://img.shields.io/badge/React-frontend-149ECA?logo=react&logoColor=white) ![Állapot](https://img.shields.io/badge/%C3%A1llapot-tervez%C3%A9s_alatt-orange)

## 📑 Tartalomjegyzék

1. [A projekt célja](#a-projekt-célja)
2. [Fő funkciók](#fő-funkciók)
3. [Egyéb funkciók](#egyéb-funkciók)
4. [Rendszerarchitektúra](#rendszerarchitektúra)
5. [Egyedkapcsolat-diagram](#egyedkapcsolat-diagram)
6. [Adatbázismodell-diagram](#adatbázismodell-diagram)
7. [REST API terv](#rest-api-terv)
8. [React felület](#react-felület)
9. [Tesztelési terv](#tesztelési-terv)
10. [Dokumentáció és források](#dokumentáció-és-források)
11. [Projektcsapat és feladatmegosztás](#projektcsapat-és-feladatmegosztás)
12. [Telepítés és futtatás](#telepítés-és-futtatás)

---

## A projekt célja

A projekt elsődleges célja, hogy segítsen a horgászegyesületeknek nyílvántartani és kezelni a tagokat, a kiadásokat, a bevételeket és a versenyeket, ezáltal megkönnyítve az egyesületek munkáit. Ezek mellett cél az is, hogy a tagok számára is átlátható legyen a költségvetés és hogy milyen közösségi eseményeket rendez a horgászegyesület. Például, a tagok látnák, hogy mekkora összeget fizettek eddig be, mennyivel tartoznak, mire adtak ki pénzt eddig. De látnák az éppen aktív versenyeket, látnák, hogy azon még részt tudnak-e venni, ha igen jelentkezhetnek rá, ha véget ért láthatnák a nyerteseket is. A program tartalmazni fog szolgáltatásokat, melyek közül a vezetők kitudják választani hogy az egyesület melyekkel rendelkezzen. Ilyen lehet például a csónak hely bérlés, bódé bérlés, ha az egyesület rendelkezik saját területtel, akkor online belépési és elhagyási nyílvántartással is rendelkezhet az adott egyesület (ez főleg a kikötőknél lehet hasznos). Bár nem elsődleges célja ennek a projektnek, de a tagok közti kommunikációt, "dicsekvést" is lehetővé tehetné az oldal. Szeretnénk, ha a webprogram modern és letisztult lenne, például tervben van, hogy az irányító szám alapján egy külső adatbázisból kérje le a települések neveit. 

> Ez a README jelenleg a projekt **tervét** dokumentálja.

## Fő funkciók

| Modul | Elvárt funkció |
|---|---|
| Tagkezelés | Tagok felvétele, szerkesztése, listázása, tagsági státusz kezelése |
| Tagdíj | Éves/időszakos kötelező tagdíj előírása, befizetés rögzítése, befizetettség ellenőrzése |
| Versenyhirdetések | Horgászversenyek kiírása (időpont, helyszín, létszámkeret, nevezési feltétel) és módosítása |
| Versenyjelentkezés | Tagok jelentkezése versenyekre, jelentkezés visszavonása, vezetők általi jelentkezőlista-megtekintés |
| Közösségi tevékenységek | Közösségi programok meghirdetése, tagok jelentkezése és résztvevők listázása |
| Jogosultságok | Egyesületi vezető / adminisztrátor és egyesületi tag szerepkörök elkülönítése |
## Egyéb funkciók

- Az új felhasználók tudnak regisztrálni egyesületi tagként vagy vezetőként.
- Ha egy tag regisztrál, a vezetőnek meg kell erősítenie, hogy a tag csatlakozhat-e.
- Ha a tag egyenlege negatív (vagyis többet fizetett, mint az előírt összeg), akkor az oldal ezt jelzi a Tagnak.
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

```mermaid
flowchart TD
    classDef entity fill:#e3f2fd,stroke:#1565c0,stroke-width:2px,color:#0d47a1,font-weight:bold
    classDef rel fill:#fff3e0,stroke:#ef6c00,stroke-width:2px,color:#e65100
    classDef attr fill:#f8f9fa,stroke:#6c757d,stroke-width:1px,color:#212529

    E_TELEPULES["TELEPULES_KULSO"]
    E_TAG["TAG"]
    E_SZAMLASZAM["TAG_SZAMLASZAM"]
    E_DIJAK["DIJAK"]
    E_VISSZATERITES["TULFIZETES_VISSZATERITES"]
    E_VERSENY["VERSENY"]
    E_VER_JEL["VERSENY_JELENTKEZES"]
    E_TEV_TIPUS["TEVEKENYSEG_TIPUSOK"]
    E_KOZ_TEV["KOZOSSEGI_TEVEKENYSEG"]
    E_TEV_JEL["TEVEKENYSEG_JELENTKEZES"]
    E_KOZLEMENY["KOZLEMENY"]
    E_FOGAS["KOZOSSEGI_FOGAS"]

    E_TELEPULES ---|"1"| R_TEL_TAG{"meghatározza"} ---|"N"| E_TAG
    E_TAG ---|"1"| R_TAG_SZLA{"birtokolja"} ---|"N"| E_SZAMLASZAM
    E_TAG ---|"1"| R_TAG_DIJ{"rendelkezik"} ---|"N"| E_DIJAK
    E_DIJAK ---|"1"| R_DIJ_VT{"keletkezteti"} ---|"N"| E_VISSZATERITES
    E_TAG ---|"1"| R_TAG_VT{"kérvényezi"} ---|"N"| E_VISSZATERITES
    E_SZAMLASZAM ---|"1"| R_SZLA_VT{"célszámla"} ---|"N"| E_VISSZATERITES
    E_TAG ---|"1"| R_VEZ_VT{"intézkedik (vezető)"} ---|"N"| E_VISSZATERITES
    E_TAG ---|"1"| R_TAG_VER{"meghirdeti (vezető)"} ---|"N"| E_VERSENY
    E_TAG ---|"1"| R_TAG_VJ{"jelentkezik"} ---|"N"| E_VER_JEL
    E_VERSENY ---|"1"| R_VER_VJ{"tartalmazza"} ---|"N"| E_VER_JEL
    E_TAG ---|"1"| R_TAG_KT{"meghirdeti (vezető)"} ---|"N"| E_KOZ_TEV
    E_TEV_TIPUS ---|"1"| R_TT_KT{"besorolja"} ---|"N"| E_KOZ_TEV
    E_TAG ---|"1"| R_TAG_TJ{"jelentkezik"} ---|"N"| E_TEV_JEL
    E_KOZ_TEV ---|"1"| R_KT_TJ{"tartalmazza"} ---|"N"| E_TEV_JEL
    E_TAG ---|"1"| R_TAG_KOZL{"publikálja (vezető)"} ---|"N"| E_KOZLEMENY
    E_TAG ---|"1"| R_TAG_FOG{"megosztja (tag)"} ---|"N"| E_FOGAS

    E_TELEPULES --- A_TEL_IRSZ(["<u>iranyitoszam</u>"])
    E_TELEPULES --- A_TEL_NEV(["telepules_nev"])

    E_TAG --- A_TAG_ID(["<u>tag_id</u>"])
    E_TAG --- A_TAG_NEV(["nev"])
    E_TAG --- A_TAG_UTCA(["utca_hazszam"])
    E_TAG --- A_TAG_EMAIL(["email"])
    E_TAG --- A_TAG_TEL(["telefonszam"])
    E_TAG --- A_TAG_JELSZO(["jelszo_hash"])
    E_TAG --- A_TAG_SZEREP(["szerepkor"])
    E_TAG --- A_TAG_REG(["regisztracio_datum"])

    E_SZAMLASZAM --- A_SZLA_ID(["<u>szamlaszam_id</u>"])
    E_SZAMLASZAM --- A_SZLA_SZAM(["szamlaszam"])
    E_SZAMLASZAM --- A_SZLA_MEGNEV(["megnevezes"])
    E_SZAMLASZAM --- A_SZLA_ALAP(["alapertelmezett_e"])

    E_DIJAK --- A_DIJ_ID(["<u>dij_id</u>"])
    E_DIJAK --- A_DIJ_EV(["ev"])
    E_DIJAK --- A_DIJ_ELOIRT(["eloirt_osszeg"])
    E_DIJAK --- A_DIJ_BEFIZ(["befizetett_osszeg"])
    E_DIJAK --- A_DIJ_VISSZA(["tulfizetes_visszakeres"])
    E_DIJAK --- A_DIJ_MOD(["modositva_datum"])

    E_VISSZATERITES --- A_VT_ID(["<u>visszaterites_id</u>"])
    E_VISSZATERITES --- A_VT_KERT(["kert_osszeg"])
    E_VISSZATERITES --- A_VT_VISSZA(["visszafizetve"])
    E_VISSZATERITES --- A_VT_KERV(["kervenyezve_datum"])
    E_VISSZATERITES --- A_VT_TELJ(["teljesitve_datum"])

    E_VERSENY --- A_VER_ID(["<u>verseny_id</u>"])
    E_VERSENY --- A_VER_CIM(["cim"])
    E_VERSENY --- A_VER_IDO(["idopont"])
    E_VERSENY --- A_VER_HELY(["helyszin"])
    E_VERSENY --- A_VER_LETSZAM(["letszamkeret"])
    E_VERSENY --- A_VER_FELTETEL(["nevezesi_feltetel"])
    E_VERSENY --- A_VER_LEIRAS(["leiras"])
    E_VERSENY --- A_VER_LEZARULT(["lezarult"])

    E_VER_JEL --- A_VJ_ID(["<u>jelentkezes_id</u>"])
    E_VER_JEL --- A_VJ_DATUM(["jelentkezes_datum"])
    E_VER_JEL --- A_VJ_JEL(["jelentkezett"])
    E_VER_JEL --- A_VJ_MEGJEL(["megjelent"])
    E_VER_JEL --- A_VJ_SZEKTOR(["szektor"])
    E_VER_JEL --- A_VJ_OSSZ(["fogott_ossz_suly_kg"])
    E_VER_JEL --- A_VJ_LEGNAGYOBB(["legnagyobb_hal_kg"])
    E_VER_JEL --- A_VJ_HELYEZES(["helyezes"])

    E_TEV_TIPUS --- A_TT_ID(["<u>tipus_id</u>"])
    E_TEV_TIPUS --- A_TT_TIPUS(["tipus"])

    E_KOZ_TEV --- A_KT_ID(["<u>tevekenyseg_id</u>"])
    E_KOZ_TEV --- A_KT_CIM(["cim"])
    E_KOZ_TEV --- A_KT_IDO(["idopont"])
    E_KOZ_TEV --- A_KT_HELY(["helyszin"])
    E_KOZ_TEV --- A_KT_LETSZAM(["letszamkeret"])
    E_KOZ_TEV --- A_KT_LEIRAS(["leiras"])
    E_KOZ_TEV --- A_KT_LEZARULT(["lezarult"])

    E_TEV_JEL --- A_TJ_ID(["<u>jelentkezes_id</u>"])
    E_TEV_JEL --- A_TJ_DATUM(["jelentkezes_datum"])
    E_TEV_JEL --- A_TJ_JEL(["jelentkezett"])
    E_TEV_JEL --- A_TJ_MEGJEL(["megjelent"])

    E_KOZLEMENY --- A_KOZL_ID(["<u>kozlemeny_id</u>"])
    E_KOZLEMENY --- A_KOZL_CIM(["cim"])
    E_KOZLEMENY --- A_KOZL_TART(["tartalom"])
    E_KOZLEMENY --- A_KOZL_KAT(["kategoria"])
    E_KOZLEMENY --- A_KOZL_PUB(["publikalas_datum"])
    E_KOZLEMENY --- A_KOZL_CSAKTAG(["csak_tagoknak"])

    E_FOGAS --- A_FOG_ID(["<u>fogas_id</u>"])
    E_FOGAS --- A_FOG_HAL(["halfaj"])
    E_FOGAS --- A_FOG_SULY(["suly_kg"])
    E_FOGAS --- A_FOG_HOSSZ(["hossz_cm"])
    E_FOGAS --- A_FOG_HELY(["helyszin"])
    E_FOGAS --- A_FOG_CSALI(["csali_modszer"])
    E_FOGAS --- A_FOG_KEP(["kep_url"])
    E_FOGAS --- A_FOG_IDO(["fogas_idopont"])

    class E_TELEPULES,E_TAG,E_SZAMLASZAM,E_DIJAK,E_VISSZATERITES,E_VERSENY,E_VER_JEL,E_TEV_TIPUS,E_KOZ_TEV,E_TEV_JEL,E_KOZLEMENY,E_FOGAS entity
    class R_TEL_TAG,R_TAG_SZLA,R_TAG_DIJ,R_DIJ_VT,R_TAG_VT,R_SZLA_VT,R_VEZ_VT,R_TAG_VER,R_TAG_VJ,R_VER_VJ,R_TAG_KT,R_TT_KT,R_TAG_TJ,R_KT_TJ,R_TAG_KOZL,R_TAG_FOG rel
    class A_TEL_IRSZ,A_TEL_NEV,A_TAG_ID,A_TAG_NEV,A_TAG_UTCA,A_TAG_EMAIL,A_TAG_TEL,A_TAG_JELSZO,A_TAG_SZEREP,A_TAG_REG,A_SZLA_ID,A_SZLA_SZAM,A_SZLA_MEGNEV,A_SZLA_ALAP,A_DIJ_ID,A_DIJ_EV,A_DIJ_ELOIRT,A_DIJ_BEFIZ,A_DIJ_VISSZA,A_DIJ_MOD,A_VT_ID,A_VT_KERT,A_VT_VISSZA,A_VT_KERV,A_VT_TELJ,A_VER_ID,A_VER_CIM,A_VER_IDO,A_VER_HELY,A_VER_LETSZAM,A_VER_FELTETEL,A_VER_LEIRAS,A_VER_LEZARULT,A_VJ_ID,A_VJ_DATUM,A_VJ_JEL,A_VJ_MEGJEL,A_VJ_SZEKTOR,A_VJ_OSSZ,A_VJ_LEGNAGYOBB,A_VJ_HELYEZES,A_TT_ID,A_TT_TIPUS,A_KT_ID,A_KT_CIM,A_KT_IDO,A_KT_HELY,A_KT_LETSZAM,A_KT_LEIRAS,A_KT_LEZARULT,A_TJ_ID,A_TJ_DATUM,A_TJ_JEL,A_TJ_MEGJEL,A_KOZL_ID,A_KOZL_CIM,A_KOZL_TART,A_KOZL_KAT,A_KOZL_PUB,A_KOZL_CSAKTAG,A_FOG_ID,A_FOG_HAL,A_FOG_SULY,A_FOG_HOSSZ,A_FOG_HELY,A_FOG_CSALI,A_FOG_KEP,A_FOG_IDO attr
```

## Adatbázismodell-diagram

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
