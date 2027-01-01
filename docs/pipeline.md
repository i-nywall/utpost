# Pipeline

```mermaid
flowchart LR
  B[branch + commit] --> PR[pull request]
  PR --> Q[Check: typecheck · lint · format · test - 1m 28s]
  PR --> BU[Build - 1m 15s]
  PR --> I[Integration<br/>postgres + mongo som services · seed · migrate:logs · test:api - 1m 21s]
  Q --> S{passes?}
  BU --> S
  I --> S
  S -->|Yes| M[merge]
  S -->|No| F[fix, push again]
  M --> IM[Image<br/>api + client till GHCR - 39s]
  IM --> D[Deploy<br/>Azure staging · health · GraphQL - 1m 33s]
```

## Vad som körs, och varför

| Jobb                          | Vad                                                                    | Fångar                                                                                                                                       | Tar (PR #135)                                                                        |
| ----------------------------- | ---------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| `checks`                      | typecheck, lint, format:check, klientens tester                        | typfel, stil, vyer som visar fel                                                                                                             | 1 min 28 s                                                                           |
| `build`                       | `npm run build`                                                        | klienten som inte går att bygga                                                                                                              | 1 min 15 s                                                                           |
| `integration` (M5)            | `npm run test:api` mot Postgres och Mongo som _services_               | resolvers som inte stämmer med databasen, N+1 som kommit tillbaka, mutationer utan inloggningskrav – det klientens mockade tester aldrig ser | 1 min 21 s (start av databaserna 23 s, npm ci 41 s, själva testerna några sekunder)  |
| `image`                       | bygger api- och client-imagen, publicerar i GHCR på main               | Dockerfiler som inte går att bygga                                                                                                           | 2 min 2 s (väntar på checks och build)                                               |
| `Deploy → Azure staging` (M6) | uppdaterar api och client i Azure med commitens sha-tagg, bara på main | images som inte startar i Azure, fel version i drift, GraphQL utan data                                                                      | 1 min 33 s ([run #241](https://github.com/i-nywall/utpost/actions/runs/52485587231)) |

`checks`, `build` och `integration` körs parallellt, så integrationstesterna gör inte pipelinen märkbart längre. Det mesta av tiden i varje jobb är `npm ci` (ca 40–60 s).

M6 npm ci mäts före och efter `web/` tas bort. De sista vyerna ur `web/`, Profile (#156) och TourDetail (#157), portades till Vue i M6 innan `web/` togs bort (#159).

Före: 60s, i [workflow run för PR #157](https://github.com/i-nywall/utpost/actions/runs/48764694998/job/149913433890?pr=157)
Efter: 59s, i [workflow run för PR #159](https://github.com/i-nywall/utpost/actions/runs/48769017995/job/149928041890?pr=159)

## Branch protection

- Kräver status checks **checks**, **build** och **integration** gröna innan merge
- `Deploy → Azure staging` körs bara på `main`. I en PR hoppas jobbet över, se [körningen för PR #168](https://github.com/i-nywall/utpost/actions/runs/52493741803). På `main` är det grönt, se [run #241](https://github.com/i-nywall/utpost/actions/runs/52485587231).

## Vanliga fel

- **integration rött men testerna gröna lokalt:** databasen i jobbet är tom tills `npm run seed` körts, och `Tour.logs` läser Mongo – `npm run migrate:logs` måste också ha körts. Portarna är `5432`/`27017` på `localhost` i jobbet, inte `5433` som i compose. Variabeln heter `POSTGRES_URL` (som i `api/src/config.js`), inte `DATABASE_URL`.

## M6 – Azure staging

Vid push till `main` deployas API och Client till Azure Container Apps.

Deploy-jobbet:

- Kräver att Image och Integration lyckas.
- Använder GitHub Environment `azure-staging`.
- Loggar in med OIDC, utan GitHub Secrets.
- Uppdaterar images med aktuell commit-SHA.
- Kontrollerar `/api/health` och testar `/graphql`.

Miljön `azure-staging` innehåller sex variabler:
`AZURE_APP`, `AZURE_CLIENT_ID`, `AZURE_RG`,
`AZURE_SUBSCRIPTION_ID`, `AZURE_TENANT_ID` och `AZURE_URL`.

Staging:
https://utpost-staging.icydesert-72c6ccbc.swedencentral.azurecontainerapps.io/

## Deploymentbevis

Första automatiska deployen, 2026-12-29:

- GitHub Actions: [workflow run #241](https://github.com/i-nywall/utpost/actions/runs/52485587231)
- Deploy-tid: 1 min 33 s (hela pipelinen 4 min 29 s)
- Azure revision: `utpost-staging--sha-a1043d6`
- Health SHA: `a1043d6fc36509c68d8bbebad7854d14794fd91b`
- GraphQL smoke test: Passed
