# Utpost

Plattform för friluftsdestinationer. Redaktionella guider, användarnas egna turer och bilder.

## Kom igång

Det finns två sätt att köra Utpost, båda med Docker Compose:

- [Sätt 1: Allt i Docker](#sätt-1-allt-i-docker) – fungerar överallt, bara Docker behövs.
- [Sätt 2: Utveckling med hot reload](#sätt-2-utveckling-med-hot-reload) – databaserna i Docker, appen på din dator för snabb utveckling.

### Sätt 1: Allt i Docker

#### Krav

- [Docker](#docker)

Ingen Node behövs på datorn – Node-versionen är låst i imagerna.

```bash
docker compose up --build -d
docker compose exec api npm run seed
```

| Tjänst  | URL                                |
| ------- | ---------------------------------- |
| Vue     | `http://127.0.0.1:3001`            |
| API     | `http://127.0.0.1:3001/api/health` |
| GraphQL | `http://127.0.0.1:3001/graphql`    |

Stäng ner med `docker compose down`. `docker compose down -v` raderar även databaserna.

#### Klientimagerns storlek

Efter att klienten byggdes om med en multi-stage Dockerfile och Nginx minskade imagen:

| Mätning      |   Före |   Efter |
| ------------ | -----: | ------: |
| Disk usage   | 731 MB | 73,9 MB |
| Content size | 180 MB |   21 MB |

Det motsvarar cirka 87 % mindre disk usage och 85 % mindre content size. Mätt med `docker image ls utpost-client`.

> [!NOTE]
> Ändringar i koden syns inte förrän du bygger om: `docker compose up --build -d`.

### Sätt 2: Utveckling med hot reload

#### Krav

- [Docker](#docker)
- Node 22.18 eller nyare

```bash
docker compose up -d postgres mongo
npm ci
npm run seed
npm run dev
```

`npm run dev` startar API:et och Vue-appen:

| Tjänst | URL                     | Status |
| ------ | ----------------------- | ------ |
| Vue    | `http://localhost:3001` | Aktiv  |
| API    | `http://localhost:4000` | Aktiv  |

Postgres nås på `localhost:5433` och MongoDB på `localhost:27017`.

> [!NOTE]
> Seeding är inte deterministisk och det finns inget designerat testkonto just nu.

### Verifikation

Vi har ett workflow som körs på alla pull requests till main, se [pipeline](./docs/pipeline.md).

Verifiera att allt fungerar lokalt innan du pushar:

```bash
npm run lint && \
npm run typecheck && \
npm run format:check && \
npm run test && \
npm run build
```

Du kan formattera koden med:

```bash
npm run format
```

> [!NOTE]
> Pipelinen kontrollerar bara Vue-porten just nu. Undvik att ändra API:et innan pipelinen kontrollerar det också.

### Migrering av turer och mätpunkter till MongoDB

Migreringen läser turer och mätpunkter från Postgres och skriver ett MongoDB-dokument per tur. Postgres-data behålls för verifiering.

Kör lokalt från repots rot i PowerShell:

```powershell
$env:MONGO_URL = 'mongodb://localhost:27017/utpost'
npm run migrate:logs
npm run migrate:logs
```

På macOS/Linux:

```sh
export MONGO_URL=mongodb://localhost:27017/utpost
npm run migrate:logs
npm run migrate:logs
```

Med Docker Compose:

```sh
docker compose up --build -d postgres mongo api
docker compose exec api npm run migrate:logs
docker compose exec api npm run migrate:logs
```

Dokumenten fanns redan i MongoDB före den första körningen.

Första körningen:

```text
Postgres: 200 turer, 5850 mätpunkter
MongoDB: 0 nya dokument, 200 fanns redan
Dokument i collectionen tours: 200
```

Andra körningen:

```text
Postgres: 200 turer, 5850 mätpunkter
MongoDB: 0 nya dokument, 200 fanns redan
Dokument i collectionen tours: 200
```

## Struktur

| Katalog   | Stack                           | Status         |
| --------- | ------------------------------- | -------------- |
| `api/`    | Express + Postgres (Drizzle)    | Aktiv          |
| `client/` | Vue + Vite                      | Aktiv (portas) |
| `shared/` | Typ kontrakt för API och klient | Aktiv          |

## Deploy

Varje push till `main` deployas automatiskt till staging i Azure Container Apps, efter att testerna är gröna och images är byggda. Se [I molnet](#i-molnet-m6), [pipeline](./docs/pipeline.md) och [hostingvalet](./docs/decisions/hosting.md).

## Branchstrategi

GitHub Flow, den är enkel att förstå, ser till att vi utgår från samma kod och minimerar branch-relaterat arbete. Det här är bra för ett litet team som levererar konstant. GitHub Flow är flexibel och vi kan öka antalet deploy-miljöer vid behov utan mer komplexitet i arbetsflödet.

## Working agreement

- Om du behöver hjälp, hamnar efter eller missar ett möte, kontakta gruppmedlemmarna.
- Koddiskussion i GitHub, övrig kontakt och planering i Discord.
- Träffas på skolan måndag och tisdag för att bli klara med veckans uppgifter.
- Om vi är klara på plats på tisdag, lämna in tillsammans, annars välj ut en som kan lämna in på kvällen.
- PR: ska klara CI, följ template och länka till issues.
- PR: vid review, lägg en kommentar på PR:et och be om ändringar eller förtydligande om nödvändigt.
- PR: den som approvar mergar. Ingen merge medan någon håller på att reviewa eller har bett om ändringar.
- Börja och avsluta dagen med att reviewa öppna pull requests.
- Skapa issues och milestone för checkpoints, dela upp i subissues om det behövs.
- Det du arbetar på måste ha en issue och du måste vara assigned till den. Skapa en issue om det behövs.

## Docker

Appen behöver Docker för att köra databaserna, och i sätt 1 hela appen.

Du behöver antingen:

- **Docker Desktop** — grafiskt program för Windows/Mac, installera från [docker.com](https://www.docker.com/products/docker-desktop/).
- **Docker Engine + docker compose** — CLI för Linux, om du hellre kör allt i terminalen.

## Images

CI-pipelinen bygger två Docker-images:

- **API** – Express-applikationen.
- **Client** – Vue-applikationen som serveras med Nginx.

Images byggs automatiskt när en pull request skapas mot `main`. Vid pull requests byggs images, men publiceras inte.

När ändringar pushas till `main` publiceras images till GitHub Container Registry (GHCR).

Images får följande taggar:

| Tagg           | Beskrivning                                     |
| -------------- | ----------------------------------------------- |
| `sha-<commit>` | Unik tagg kopplad till en specifik commit.      |
| `latest`       | Senaste versionen från standardbranchen `main`. |

Image-namn:

- `ghcr.io/<owner>/<repo>-api:<tag>`
- `ghcr.io/<owner>/<repo>-client:<tag>`

Jobbet `Deploy → Azure staging` använder sedan taggen `sha-<commit>` för att uppdatera staging.

## Mätningar

### N+1

| Frågans namn                             | Före                                             | Efter                                  |
| ---------------------------------------- | ------------------------------------------------ | -------------------------------------- |
| `query ToursWithUsers{tours {user{id}}}` | `[api] graphql ToursWithUsers: 51 databasfrågor` | `[api] graphql Turer: 2 databasfrågor` |

Efter: DataLoader i `Tour.user` (#126). Mätt 2026-11-25 med `query Turer { tours { id title user { displayName } } }`.

Bevisat av ett test: första testet i `api/src/graphql/server.test.js` kräver högst 2 databasfrågor. Med M4:s resolver tillbaka (en fråga per tur) blir det rött: `AssertionError: expected 51 to be less than or equal to 2`.

### GIT_SHA och health check (M6)

API-imagen får commitens SHA från GitHub Actions via build-argumentet `GIT_SHA`. Värdet sparas som en miljövariabel i imagen och läses av API:ets konfiguration.

Health check finns på `/api/health` och returnerar bland annat:

- `ok` – om API och databaser fungerar.
- `postgres` – PostgreSQL-status.
- `mongodb` – MongoDB-status.
- `sha` – commitens SHA som användes när API-imagen byggdes.

Lokalt används `dev` som standardvärde om `GIT_SHA` inte är satt. I CI byggs API-imagen med `${{ github.sha }}`, så health check kan visa vilken commit som imagen kommer från.

Verifiera lokalt med:

```bash
curl http://localhost:3001/api/health
```

Förväntat SHA lokalt: `"sha":"dev"`.

## Konfiguration och hemligheter (M6)

API läser JWT-hemligheten från miljövariabeln `JWT_SECRET`. Lokalt används ett separat utvecklingsvärde om variabeln saknas.

I Azure genereras JWT-hemligheten av `skapa-staging.sh` med `openssl rand` och lagras som en Azure Container Apps secret. Hemligheten skrivs aldrig till en fil eller committas till Git.

`.env.example` dokumenterar miljövariablerna som används av applikationen. En eventuell lokal `.env`-fil ska inte committas och finns därför i `.gitignore`.

### Adressen till API:et

Nginx i klienten får API:ets adress från miljövariabeln `API_UPSTREAM`. I Docker Compose visar `docker compose exec client cat /etc/nginx/conf.d/default.conf`:

```text
proxy_pass http://api:4000;
```

| Miljö          | `API_UPSTREAM`   | Varför                                       |
| -------------- | ---------------- | -------------------------------------------- |
| Docker Compose | `api:4000`       | Containrarna når varandra via tjänstens namn |
| Azure          | `localhost:4000` | Alla containrar körs i samma replika         |

### Den gamla hemligheten

`git log --oneline -S '<det gamla värdet>'` visar två commits, en där värdet kom in och en där det togs bort:

```text
9e80bfa M6 - Steg 2 · Hemligheten ur koden – och roterad (#164)
286a4ce Initial commit
```

Det gamla värdet används inte längre någonstans.

## I molnet (M6)

Staging körs i Azure Container Apps:

- Appen: https://utpost-staging.icydesert-72c6ccbc.swedencentral.azurecontainerapps.io
- Health check: https://utpost-staging.icydesert-72c6ccbc.swedencentral.azurecontainerapps.io/api/health

Appen skalar ner till noll när ingen använder den. Första anropet kan därför ge `502` i ungefär en halv minut medan API:et och databaserna startar.

Svaret från `/api/health` 2026-12-29:

```json
{
  "ok": true,
  "version": "1.4.2",
  "sha": "faa8b2769e931c2a244a1957d13d5d337051d385",
  "postgres": "ok",
  "mongodb": "ok"
}
```

`sha` var samma som `git rev-parse origin/main` vid mätningen (#168).

När databasen är tom fyller API:et den vid start. Ur API-loggen:

```text
boot: väntar på Postgres (1/30): connect ECONNREFUSED 127.0.0.1:5432
boot: tom databas – seedar
Seed klar: 12 användare, 40 guider, 200 turer, 5759 loggpunkter.
Postgres: 200 turer, 5759 mätpunkter
MongoDB: 200 nya dokument, 0 fanns redan
Dokument i collectionen tours: 200
Mätpunkter i MongoDB: 5759
Migration verification passed.
Server running on port 4000
```
