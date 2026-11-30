# HorgászPort – Horgászegyesületi ügyviteli és eseménykezelő REST API

> **Projektterv:** horgászegyesületi tagnyilvántartás, kötelező tagdíj-ellenőrzés, horgászverseny- és közösségi programhirdetés, valamint jelentkezéskezelés MySQL, Node.js, Express és React segítségével.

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

A **HorgászPort** egy horgászegyesületek belső és tagi ügyvitelét támogató webalkalmazás **tervezett** megoldása. Kezeli az egyesületi tagokat, a kötelező éves tagdíjak befizetését, a horgászversenyeket, a közösségi tevékenységeket (például parttakarítás, telepítés, társadalmi munka), valamint a tagok jelentkezéseit. A React a felhasználói felületet, a Node.js + Express a REST API-t, a MySQL pedig az adatok tartós és konzisztens tárolását biztosítja.

### Célcsoport és oktatási célok

Az alkalmazás tervezett felhasználói az egyesület vezetősége (elnök, titkár, gazdasági felelős, versenyszervező) és az egyesületi tagok. A fejlesztési projekt a szoftverfejlesztő és -tesztelő vizsgaremek keretében gyakoroltatja a relációs adatbázis-tervezést, az SQL-lekérdezéseket és tranzakciókat, a REST API kialakítását, a React komponensalapú felületet, a rendszer- és API-tesztelést, valamint a műszaki dokumentálást.

**Tervezett végeredmény:** az egyesület vezetője felveheti és szerkesztheti a tagokat, rögzítheti és ellenőrizheti a tagdíjbefizetéseket, horgászversenyeket és közösségi eseményeket hirdethet, valamint megtekintheti a jelentkezők listáját. A bejelentkezett tag áttekintheti saját tagdíjstátuszát, böngészheti az eseményeket, jelentkezhet rájuk, és nyomon követheti jelentkezései állapotát.

> [!NOTE]
> Ez a README jelenleg a projekt **tervét** dokumentálja. A backend, a frontend, az adatbázis-scriptek és a Docker-konfiguráció későbbi megvalósítási lépések; jelenleg nem állítjuk, hogy futtatható alkalmazás tartozik a csomaghoz.

## Funkcionális követelmények

| Modul | Elvárt funkció |
|---|---|
| Tagkezelés | Új tagok felvétele, adatok módosítása, taglista szűrése név, tagszám vagy státusz szerint |
| Tagdíjkezelés | Éves kötelező tagdíj előírása, befizetés rögzítése, saját befizetési állapot lekérdezése |
| Versenyhirdetés | Horgászversenyek kiírása (időpont, helyszín, nevezési határidő, létszámkeret, díjazás/leírás) |
| Közösségi események | Közösségi tevékenységek meghirdetése (pl. parttakarítás, haltelepítés, rendezvény) |
| Jelentkezéskezelés | Tagok jelentkezése versenyekre és közösségi eseményekre, jelentkezés visszavonása |
| Jelentkezők áttekintése | Eseményenkénti jelentkezők listázása, státusz kezelése (jelentkezett, jóváhagyott, várólistás, megjelent) |
| Jogosultságkezelés | Vezetői és tagi szerepkörök, hitelesítés és védett végpontok |
| Statisztika és áttekintés | Befizetési arány, közelgő versenyek és közösségi események létszáma |

## Rendszerarchitektúra

```mermaid
flowchart TD
    R["React frontend"] -->|"HTTP / JSON"| N["Node.js + Express REST API"]
    N -->|"SQL"| M[("MySQL")]
    P["phpMyAdmin"] --> M
