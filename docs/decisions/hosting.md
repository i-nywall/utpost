# Beslutsdokument: hostingval

**Datum:** 2026-12-22

**Beslut:** Utpost körs i staging på Azure Container Apps. I produktion skulle vi använda Azure Container Apps med separata managed databastjänster och persistent lagring.

## Bakgrund

Vi behövde en publik miljö där användare kan öppna Utpost utan att köra projektet lokalt.

Vi valde Azure Container Apps eftersom vi kan använda våra befintliga Docker-images och slipper administrera egna servrar.

## Vad vi faktiskt hyr

| **Del**      | **Tjänst**                | **Nivå**          | **Ansvar**                                                 | **Kostnad i staging**                          |
| ------------ | ------------------------- | ----------------- | ---------------------------------------------------------- | ---------------------------------------------- |
| Klient + API | Azure Container Apps      | PaaS              | Azure sköter infrastrukturen, teamet sköter applikationen. | Baserad på CPU och minne. Kan skala till noll. |
| Postgres     | PostgreSQL 16, container  | Container på PaaS | Teamet ansvarar för databasen.                             | Resursförbrukning när containern körs.         |
| MongoDB      | MongoDB 8.2, container    | Container på PaaS | Teamet ansvarar för databasen.                             | Resursförbrukning när containern körs.         |
| Images       | GitHub Container Registry | SaaS              | GitHub sköter registry, teamet publicerar images.          | Publika images.                                |
| Deploy       | GitHub Actions            | SaaS              | GitHub kör workflow och Azure tar emot deployment.         | Enligt GitHubs användningsgränser.             |

**Kostnadsuppföljning:** Kostnadsanalys var inte tillgänglig för den aktuella Azure-prenumerationens faktureringstyp. Därför kunde den faktiska kostnaden inte verifieras i Azure Portal.

Staging körs i **Sweden Central** med fyra containrar: `client`, `api`, `postgres` och `mongo`.

Konfigurationen har `minReplicas: 0` och `maxReplicas: 1`. Applikationen har en publik URL.

## Alternativ vi jämförde

| **Alternativ**       | **Fördelar**                                       | **Nackdelar**                                |
| -------------------- | -------------------------------------------------- | -------------------------------------------- |
| Azure Container Apps | Passar våra Docker-images och kan skala till noll. | Kräver Azure-specifik konfiguration.         |
| Azure App Service    | Enkel hosting för webbapplikationer.               | Mindre lämplig för flera sidecar-containrar. |
| Google Cloud Run     | Automatisk skalning och stöd för containrar.       | Kräver ändringar i deploy-konfigurationen.   |
| AWS ECS Fargate      | Managed containerplattform.                        | Mer omfattande konfiguration.                |

Vi valde Azure Container Apps eftersom det passar projektets arkitektur och kursens M6-uppgift.

## Staging och produktion är inte samma sak

I staging körs PostgreSQL och MongoDB som containrar tillsammans med applikationen. Databaserna saknar persistent lagring, så data försvinner vid omstart, vid ny deploy och när appen skalar ner till noll.

När databasen är tom skapar API:t tabeller och testdata. Vid senaste uppstarten skapades 12 användare, 40 guider och 200 turer. Det görs i `api/src/boot.js`, som kontrollerar om det finns några användare. Därför behöver koden inte läsa `SEED_ON_START`, och befintlig data skrivs aldrig över.

I produktion skulle vi använda separata databastjänster, säkerhetskopior och persistent lagring för att skydda data.

## Inlåsning

Vi använder vanliga Docker-images, vilket gör applikationen relativt enkel att flytta till en annan molnleverantör.

Däremot behöver Azure-specifika filer ändras, till exempel:

- `infra/azure/skapa-staging.sh`
- `infra/azure/staging.yaml`
- Azure-inställningar för secrets och skalning.
- Deploy-konfigurationen i GitHub Actions.

Applikationens kod och Docker-images kan i huvudsak återanvändas.

## Konsekvenser

Azure sköter infrastrukturen, men teamet ansvarar själv för databaserna i staging.

Med `minReplicas: 0` kan applikationen skalas ner till noll. Det minskar resursförbrukningen, men kan ge längre starttid vid första besöket.

Vid ett test från noll aktiva repliker tog cold start 30,47 sekunder från det första anropet tills /api/health svarade med ok: true. PostgreSQL och MongoDB var tillgängliga och API:t rapporterade samma SHA som main.

Secrets lagras lokalt i `.env` och i Azure Container Apps. De ska inte publiceras i GitHub.

**Stagingmiljö:**

- Plattform: Azure Container Apps.
- Region: Sweden Central.
- Resource group: `utpost-adrian-wawrzynowicz-rg`.
- Container App: `utpost-staging`.
- Publik adress: https://utpost-staging.icydesert-72c6ccbc.swedencentral.azurecontainerapps.io

**Skrivet av:** Adrian
