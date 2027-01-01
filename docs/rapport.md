# Utpost: rapport

Teamrepo: <https://github.com/i-nywall/utpost> · Skriven mot taggen `M12` · I teamet: Adrian, Begimai, Isak, Daniel

## 1 Utpost före och efter

Vi har arbetat med att förbättra den befintliga applikationen genom att förbättra databashantering, API, säkerhet, prestanda och utvecklingsflöde.

Skuldtabellen ur `docs/debt.md`, med status i dag och var det syns.

| #   | Skulden vi ärvde                                   | Status (betald, delvis, kvar) | Var det syns (fil eller PR)                            |
| --- | -------------------------------------------------- | ----------------------------- | ------------------------------------------------------ |
| 1   | Säkerhetsproblem i npm-paket                       | Delvis                        | `package.json`, kontroll med `npm audit`               |
| 2   | Saknat script för Docker Compose                   | Betald                        | `compose.yaml`, PR #92                                 |
| 3   | Saknade formateringsregler                         | Betald                        | `Prettier och linting` PR #34                          |
| 4   | Saknat testkonto                                   | Kvar                          | `docs/debt.md` - testkonto saknas fortfarande          |
| 5   | Saknat verktyg för databasinspektion               | Kvar                          | `docs/debt.md` - behöver fortfarande kontrolleras      |
| 6   | Felaktigt startkommando i README                   | Betald                        | `README.md` - använder `npm run dev`                   |
| 7   | Saknad driftsättningsprocess                       | Betald                        | `README.md` I molnet, PR #166 och #167                 |
| 8   | JavaScript används i stället för TypeScript        | Delvis                        | `api/src/` - API-koden använder fortfarande JavaScript |
| 9   | Autentiseringstillståndet är inte reaktivt         | Kvar                          | `docs/debt.md` -                                       |
| 10  | Saknad catch-all 404-hantering                     | Kvar                          | `api/src/` -                                           |
| 11  | Bristande felhantering vid hämtning av turdetaljer | Kvar                          | `client/src/` -                                        |
| 12  | Hårdkodat versionsnummer                           | Kvar                          | `App.jsx` -                                            |

## 2 Arkitekturen i dag

<Skissen ur README, inbäddad eller länkad.>

[README](https://github.com/i-nywall/utpost/blob/main/README.md)

<Fem till åtta meningar: vad delarna är, hur en förfrågan går genom systemet, var datan ligger och vad pipelinen gör.>

Utpost har en Vue-klient, ett API och två databaser. Vue skickar förfrågningar till API:et, som använder REST och GraphQL. API:et hämtar och sparar information i databaserna. PostgreSQL lagrar användare, guider och bilder. MongoDB lagrar turer och mätpunkter. DataLoader gör att API:et behöver färre databasfrågor. GitHub Actions testar projektet och bygger Docker-images. När vi pushar till main skickas images till GHCR och appen deployas automatiskt till staging i Azure Container Apps.

## 3 Tre beslut vi står för

### Två databaser

Vi valde PostgreSQL för användare, guider och bilder och MongoDB för turer och mätpunkter. Alternativet var att bara använda PostgreSQL. Nackdelen är att två databaser är svårare att underhålla. Beslutsdokument.

### REST och GraphQL

Vi valde att använda både REST och GraphQL. Alternativet var att bara använda REST. Med GraphQL kan vi hämta bara den data vi behöver. Nackdelen är att vi måste underhålla två API-lösningar. Beslutsdokument.

### DataLoader

Vi valde DataLoader för att minska antalet databasfrågor. Alternativet var att hämta data för varje tur separat. Det hade varit långsammare. Vi minskade antalet frågor från 51 till 2. Nackdelen är lite mer komplicerad kod. PR #126.

<Minst ett av de tre rör routing, state, struktur, skalbarhet eller prestanda.>

## 4 Kända brister och vad vi hade gjort annorlunda

<De viktigaste bristerna ur `docs/known-issues.md`, med länk. Sedan: vad ni vet nu som ni inte visste när ni valde, och vad ni hade gjort i stället.>

De viktigaste kvarvarande problemen finns i [docs/debt.md](https://github.com/i-nywall/utpost/blob/main/docs/debt.md). Det handlar bland annat om säkerhetsbrister i npm-paket, att databaserna i staging saknar persistent lagring och att delar av API:et fortfarande använder JavaScript.

Vi hade lagt mer tid på testning och säkerhet från början. Vi hade också valt en tydligare struktur för koden och planerat deployment tidigare.

## 5 Kursmålen i repot

En fil eller en PR per rad.

| Kursmål                                                                         | Var det syns        |
| ------------------------------------------------------------------------------- | ------------------- |
| Fullstack 10 · Planera och implementera datalagring med SQL och/eller NoSQL     | PR #142             |
| Fullstack 11 · Planera och implementera ett GraphQL-API                         | PR #107             |
| Fullstack 12 · Genomföra utveckling i TypeScript inom fullstackutveckling       | PR #50              |
| Fullstack 13 · Identifiera och tillämpa AI-verktyg säkert, etiskt och hållbart  |                     |
| Fullstack 14 · Analysera och förebygga OWASP-sårbarheter genom säkra kodmönster | api/src/lib/auth.js |
| Fullstack 15 · Tolka och anpassa AI-genererad kod i valt ramverk                |                     |
| Fullstack 16 · Genomföra routing och state management i valt ramverk            | PR #126             |
| Fullstack 17 · Genomföra utveckling av en webbtjänst i valt ramverk             | PR #108s            |
| Fullstack 18 · Integrera och arbeta med headless CMS i fullstackprojekt         |                     |

## 6 Bidrag per person

Var och en skriver sitt eget stycke.

### Adrian

- [PR #107 - GraphQL mutationer och resolvers](https://github.com/i-nywall/utpost/pull/107): Lade till GraphQL-mutationer och resolvers i API:et.
- [PR #108 - GraphQL i klienten](https://github.com/i-nywall/utpost/pull/108): Kopplade GraphQL till Vue-klienten.
- [PR #111 - Multi-stage Docker och Nginx](https://github.com/i-nywall/utpost/pull/111): Förbättrade Docker-bygget och konfigurerade Nginx.
- [PR #112 - Docker-image i CI](https://github.com/i-nywall/utpost/pull/112): Lade till byggning av Docker-image i CI-pipelinen.
- [PR #126 - DataLoader](https://github.com/i-nywall/utpost/pull/126): Förbättrade API:ets prestanda och minskade antalet databasfrågor från 51 till 2.

### Begimai

Jag har jobbat mest med att flytta klienten till Vue, koppla den till GraphQL och bygga upp testerna och CI-jobbet som kör dem mot riktiga databaser.

- [PR #48 – Tours till Vue](https://github.com/i-nywall/utpost/pull/48): Portade turlistan från React till Vue.
- [PR #127 – urql och GraphQL Codegen](https://github.com/i-nywall/utpost/pull/127): Satte upp urql och codegen i klienten, så att frågorna får typer.
- [PR #130 – Två vyer via urql](https://github.com/i-nywall/utpost/pull/130): Flyttade två vyer från REST till GraphQL-frågor via urql.
- [PR #143 – preferGetMethod: false och test för HomeView](https://github.com/i-nywall/utpost/pull/143): Rättade hur urql skickar frågor och la till ett test för startsidan.
- [PR #133 – Integrationstester för API:et](https://github.com/i-nywall/utpost/pull/133): Tester som kör hela kedjan fråga → resolver → databas.
- [PR #135 – Integrationsjobb i CI](https://github.com/i-nywall/utpost/pull/135): Jobbet `integration` som startar Postgres och MongoDB som services och kör testerna mot dem.
- [PR #82 – XSS i body_html](https://github.com/i-nywall/utpost/pull/82): Sanerade `body_html` och la till ett regressionstest mot XSS.
- [PR #131](https://github.com/i-nywall/utpost/pull/131) och [PR #132](https://github.com/i-nywall/utpost/pull/132): Flyttade testpaket till devDependencies och uppgraderade Vitest.
- [PR #94 – README](https://github.com/i-nywall/utpost/pull/94): Beskrev två sätt att starta projektet.
- [PR #15 – Skuldlistan](https://github.com/i-nywall/utpost/pull/15): Inventerade skulder i profilsidans frontend tillsammans med Isak.
