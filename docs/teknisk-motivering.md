# Teknisk motivering: Kvalitetscheck (`checks`)

## Beslut
<!-- En mening som går att säga emot: vad kontrollen stoppar, och att den får stoppa. -->
Kod som inte följer våra krav på kodkvalitet ska kontrollen inte släppa igenom, oavsett hur lite det bryter mot kraven.

## Vad den stoppar och vad den släpper igenom
<!-- Vad kontrollen stoppar, med ett verkligt exempel ur ert repo. -->
Kvalitetschecken släpper igenom all kod som följer de krav på kodkvalitet som vi har satt.
Dessa områden kontrolleras av jobbet.
**Typechecking**: TypeScript ska kompilera koden utan att klaga på typfel.
**Linting**: ESLint ska inte hitta några problem med koden.
**Formattering**: Koden ska vara formatterad med Prettier.
**Tester**: Alla tester ska vara gröna.

Om koden har felaktiga typer, logikfel, inte följer formatteringsreglerna eller har tester som blir röda, stoppar den här kontrollen koden från att mergas till `main`.

### Röd körning <!-- länk till körningen i teamets repo där kontrollen var röd -->
Exempel på när kontrollen har stoppat kod som inte är formatterad enligt kraven och kod som inte är lintad enligt kraven. PR:ar där kontrollen blockerar på grund av typechecking eller tester hittades inte.
 - [Formattering check](https://github.com/i-nywall/utpost/actions/runs/37294143462)
 - [Linting check](https://github.com/i-nywall/utpost/actions/runs/36851705102/)

<!-- Ett exempel på något kontrollen inte ser. -->
Arkitektur som inte fungerar eller kod med dålig prestanda kommer inte att blockeras.
Vi måste själva skriva alla tester. Kod utan tester får då ingen kvalitetskontroll. 

## Alternativet vi valde bort
<!-- Ett alternativ som någon i teamet hade kunnat välja, och varför ni inte gjorde det. -->
Jag ser tre möjliga alternativ gällande det här jobbet.
 1. Vi litar på att alla kör kvalitetskontroller lokalt; att ha dem i CI kostar bara tid.
 2. Kvalitetskontrollerna är bara rekommendationer och jobbet blockerar inte, utan påminner bara.

Alternativ 1 väljs inte eftersom vi inte kan lita på att alla kör CI lokalt, och lösningarna för att köra det vid commit/push kräver extra konfiguration för varje användare.

Alternativ 2 väljs inte eftersom vi inte ser dem som rekommendationer.
Kvalitetskontroller fångar buggar tidigt, och oformatterad kod kommer bara att formatteras senare av någon annan.
När jobbet inte blockerar betyder det att någon annan måste städa upp.

## Priset
<!-- Vad kontrollen kostar er: väntetid, falsklarm, underhåll, pengar.-->
### Väntetid
Jobbet tar cirka 1:30 min att köra.

### Underhåll
Vi måste se till att kontrollen fungerar med den Node-version som vi och GitHub Actions använder. Helst ska de vara i synk.
I dag stämmer inte den npm-version som vi använder överens med den som följer med den Node-version vi använder.
Detta har resulterat i att extra tid i jobbet läggs på att installera den.
Det är en skuld vi måste betala av någon gång.

## Vad som hade fått mig att byta
<!-- Vad som skulle behöva hända för att du byter till alternativet eller tar bort kontrollen.-->
Jag ser det som möjligt att vi skulle kunna byta till alternativ 1.
Det som hindrar oss från att byta är vår utvecklingsprocess: vi kan inte lita på att alla kör kontrollerna lokalt eller att de åtgärdar problemen.
En process där AI-agenter skriver koden och kör kontrollerna lokalt kommer att resultera i att kvalitetschecken alltid är grön. Då fallerar de argument vi har i dag för att inte välja det.
Jobbet i CI blir bara en formalitet, och då har jag svårt att motivera att ha kvar det.


## Dokumentationen jag läste
Sidan: https://nodejs.org/en/about/previous-releases
Läst: 2026-12-18
Det som avgjorde: Node.js 22 kommer med npm v10.9.9, medan vi behöver npm v11 för att inte få fel vid `npm ci` <!-- vad sidan sa som avgjorde hur kontrollen är konfigurerad hos er -->
Det den inte svarade på: Varför vi inte bara ska köra Node 24

## Underskrift
Isak Nywall, 2026-12-18

Jag har skrivit det här själv och kan försvara det muntligt.
