# Planul complet: numărare automată a oamenilor la sală

Scop: din telefon, apeși un buton, alegi data și orele evenimentului, iar serverul ia singur
filmarea din NVR, numără oamenii și îți arată rezultatul. Fără Drive, fără calculator deschis.

Fiecare pas are: **Unde** (ce deschizi), **Ce apeși / ce scrii** (copy-paste) și
**Ce îmi trimiți** (ce îmi spui în chat ca să mergem mai departe).

> Regulă pentru tot planul: parole, numele `.go.ro`, cheile și adresa IP a serverului
> **nu le trimiți în chat**. Le scrii doar acolo unde zice pasul.

---

## Stare (actualizat 17 dec 2026)

> **Schimbare:** numărarea rulează acum pe **GitHub** (repo privat `numarare-sala`), nu mai depinde de serverul Oracle.
> Aplicația de pe telefon: https://yannis-caraman.github.io/prinde-server/
> Scriptul Oracle încearcă în continuare. Dacă prinde, putem muta totul acolo, dar nu mai e obligatoriu.

| Etapa | Stare |
|---|---|
| 0. Programul de numărare reglat (10 din 11 pe clipul de test), de 3× mai rapid (OpenVINO) | ✅ gata |
| A. Repo `numarare-sala` cu numărarea automată | ✅ gata |
| B. Pornește aplicația: Settings → Pages în `prinde-server` | ⬜ tu, 1 minut |
| C. Cheia GitHub pentru aplicație (fine-grained token) | ⬜ tu, 3 minute |
| 2. Router Digi: `.go.ro` și port | ⬜ la sală |
| 3. NVR: utilizator, IP fix, firmware, canal, oră | ⬜ la sală |
| 4. Testul de pe telefon | ⬜ la sală |
| D. Secretele NVR în `numarare-sala` (NVR_HOST, NVR_USER, NVR_PASS, NVR_TRACK) | ⬜ după sală |
| 7. Verificarea pe seara de 9 decembrie (trebuie să dea ~91 la 22:59) | ⬜ |
| 8. Curățenie și siguranță | ⬜ |

Etapele 1, 5 și 6 (serverul Oracle) nu mai sunt necesare.

## Etapa 1: serverul Oracle (automat)

Nu faci nimic. GitHub încearcă singur la fiecare 20 de minute.

- Când primești email de la GitHub cu titlul **„Serverul Oracle a fost prins”**, deschide-l.
  În el scrie adresa IP. **IP-ul nu-l trimiți în chat.**
- Încercările le vezi aici: https://github.com/Yannis-Caraman/prinde-server/actions
  - ✅ cu „fara loc” e normal.
  - ❌ (roșu): îmi trimiți o poză.

**Ce îmi trimiți:** doar „a venit emailul”.

---

## Etapa 2: routerul Digi (la sală)

### 2.0 Intrarea în router
- **Unde:** un telefon sau laptop conectat la Wi-Fi-ul sălii, browser.
- **Ce scrii în bara de adrese:** `192.168.1.1`
- **Utilizator și parolă:** de pe eticheta de sub router.

**Ce îmi trimiți:** o poză cu eticheta, **cu parola acoperită**, sau doar marca și modelul.
Îți spun meniul exact pentru modelul tău. Meniurile de mai jos au numele cele mai des întâlnite.

### 2.1 Domeniul `.go.ro` (ca la Victoriei)
- **Unde:** meniul **DDNS** / **Dynamic DNS** (de obicei la Advanced → Network).
- **Câmpuri:**
  - Service Provider: `go.ro` (sau ce ai ales la Victoriei)
  - Domain Name: numele ales, de ex. `terraevents.go.ro`
  - Enable / Activ: bifat
  - **Save**
- **Verificare:** statusul trebuie să arate „Success” / „Conectat”.

**Ce îmi trimiți:** „go.ro e activ”, **fără nume**.

### 2.2 Redirecționarea portului
- **Unde:** **Port Forwarding** / **Virtual Server** / **NAT**.
- **Întâi:** dacă există deja o regulă pe **8080**, îmi trimiți o poză cu ea și nu adaugi nimic.
- **Dacă nu există, Add:**

| Câmp | Ce scrii |
|---|---|
| Service Name / Nume | `NVR-NUMARARE` |
| External Port / Port extern | `8080` |
| Internal IP / IP intern | `192.168.1.77` |
| Internal Port / Port intern | `80` |
| Protocol | `TCP` |
| Status | Enabled |

- **Save**

**Ce îmi trimiți:** o poză cu lista de reguli.

---

## Etapa 3: NVR-ul (la sală)

- **Unde:** browser, `192.168.1.77`, logat cu adminul.

### 3.1 IP fix (ca redirecționarea să nu se strice)
- **Configuration → Network → TCP/IP**
- Dacă **DHCP** e bifat: îl debifezi, lași IPv4 Address `192.168.1.77`, Subnet Mask `255.255.255.0`, Gateway `192.168.1.1`, DNS `8.8.8.8`, apoi **Save**.

### 3.2 Utilizatorul pentru server
- **Configuration → System → User Management → Add**

| Câmp | Ce scrii |
|---|---|
| User Name | `numarare` |
| Level | `Operator` (sau `User`) |
| Password | o parolă lungă, nouă (o notezi pe hârtie, **nu în chat**) |

- La drepturi, bifezi **doar**: **Remote Playback / Download** pentru camera **SALA MARE LO**. Restul debifat.
- **OK**

### 3.3 Parola adminului
- Dacă adminul are o parolă scurtă sau veche: **User Management → admin → Modify** și pui una puternică.

### 3.4 Firmware și camera
- **Configuration → System → System Settings → Basic Information**
- Pe **Camera Management**: numărul canalului pe care e **SALA MARE LO** (de ex. `D9`).

**Ce îmi trimiți:** o poză cu Basic Information (versiunea firmware) și numărul canalului.

### 3.5 Ora corectă
- **Configuration → System → Time Settings**: NTP bifat, server `ro.pool.ntp.org`, fus orar `GMT+02:00`, **Save**.
- Așa ora din filmare se potrivește cu ora pe care o alegi în pagină.

---

## Etapa 4: testul de pe telefon (la sală)

1. Oprești Wi-Fi-ul de pe telefon (rămâi pe date mobile).
2. În browser: `http://NUMELE-TAU.go.ro:8080`
3. Trebuie să apară loginul Hikvision. Te loghezi cu `numarare` și verifici că vezi doar Playback.

**Ce îmi trimiți:** „merge din afară”, sau o poză cu ce apare.

---

## Etapa 5: instalarea pe server (după 1–4)

- **Unde:** cloud.oracle.com → Cloud Shell (iconița `>_`).
- Îți dau eu o singură comandă de copiat. Ea:
  - intră pe server;
  - instalează programul de numărare și pagina;
  - **te întreabă direct pe ecran** domeniul `.go.ro`, utilizatorul `numarare`, parola lui și parola pentru pagină.
- Tu doar lipești și răspunzi la întrebări. Nu-mi trimiți nimic din ce scrii acolo.

**Ce îmi trimiți:** o poză cu finalul instalării.

---

## Etapa 6: pagina cu butonul

- La final, instalarea îți afișează un link `https://...`. Îl salvezi pe telefon (Add to Home Screen).
- În pagină:
  1. Parola paginii.
  2. Alegi **data**, **ora de început** și **ora de sfârșit** ale evenimentului.
  3. Apeși **Numără**.
  4. După 1–3 ore, pagina îți arată: câți au intrat, câți au ieșit, câți erau în sală, maximul serii și tabelul din 5 în 5 minute. Poți închide telefonul între timp.
- Filmarea nu se păstrează pe server: se șterge după numărare. Rămân doar numerele.

---

## Etapa 7: verificarea

- Rulezi din pagină: **9 decembrie 2026, 22:07 – 22:59**.
- Trebuie să iasă în jur de **91 în sală la 22:59** (cât a dat la test).

**Ce îmi trimiți:** o poză cu rezultatul.

---

## Etapa 8: curățenie și siguranță

- Linkul Google Drive cu filmarea: **Share → Restricted**.
- Eu șterg copiile video din sesiunea Claude.
- Oracle: contul rămâne **Free Tier**. Nu se face upgrade la Pay As You Go, deci nu se poate plăti nimic.
  Serverul cerut (max 4 OCPU / 24 GB / 100 GB disc) intră în limitele Always Free.
- Contul Oracle: dacă a creat cumva și serverul mic „vanator”, se șterge.

---

## Ce nu poate sistemul (ca să nu fie surprize)

- Prinde cam **10 din 11** oameni spre sală (verificat pe un clip de 2 minute). Când trec lipiți
  în grup, pe unul nu-l vede, din cauza unghiului camerei.
- Numărul exact rămâne cel al **brățărilor** puse la recepție.
