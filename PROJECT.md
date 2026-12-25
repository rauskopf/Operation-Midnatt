# Operation Midnatt för Mac

Dubbelklicka på Operation Midnatt.app för att spela. Efter kodändringar bygger och startar Starta.command appen. Bygg.command bygger enbart. Första bygget kan ta flera minuter med Command Line Tools.

Gå med vänster och höger pil, hoppa med mellanslag och ta eller lägg med uppåtpil. På handkontroll används styrkors eller vänster spak, A och X. Esc eller B lämnar spelet. R startar om för alla.

På första banan bär du tre lådor till plusmarkeringarna. Plusen är bara riktmärken. Stå still för att lägga en låda framför dig eller ovanpå en annan. Släpp under gång för att låta lådan glida. Släpp i luften för att kasta uppåt, med en riktning för att kasta framåt. Dubbeltryck på vänster eller höger inom 0,25 sekunder och håll kvar för att springa. Hoppa upp på trappan och sedan på muren. En spelare på den gröna plattan räcker för vinst.

Sources/Game.swift innehåller plattformsoberoende spelregler. Sources/main.swift innehåller Mac-fönstret, inmatningen och SpriteKit-scenen. tvOS ingår ännu inte i Swift-versionen.

## Test

Kör från projektmappen.

```sh
mkdir -p .build
swiftc -module-cache-path "$PWD/.build/cache" Sources/Game.swift Tests/main.swift -o .build/test && .build/test
```

Testet passerade på Mac. En simulerad spelare lämnade en låda vid frånkoppling. En ny spelomgång klarades med tre manuellt placerade lådor och tre hopp. Testerna täcker även glid, kollision, kast och sprint. Grafik, tangentbord och fysiska handkontroller behöver speltestas.

## Mobilkontroller och vinst

Anslut till samma lokala nätverk som Macen. Skanna QR-koden med kameran eller öppna adressen under koden i mobilens webbläsare. N växlar adress om flera finns. Starta om efter nätverksbyte. Spelet använder två automatiskt valda TCP-portar för HTTP och WebSocket utan lösenord. Använd ett betrott hemnätverk.

Spelarräknaren inkluderar tangentbord, handkontroller och anslutna mobilspelare. Vid vinst visas fyrverkerier tills R startar om. Kontrollera med fysisk mobil att namnet syns, gång och hopp fungerar samtidigt och att Lämna minskar antalet. Nätverkstestet blockerades av körmiljön när servern skulle öppna en port.

Mobilanslutning bekräftad av användaren, med viss fördröjning ibland. Efter vinst går laget vidare med Nästa bana på mobilen, Enter eller Y. Efter finalen börjar spelet om på Muren. R startar om aktuell bana. Alla behåller sina anslutningar.

## Banor

Välj 1–9 med siffertangenterna och 10–15 med Skift + 1–6. Laget går vidare när någon når mål och väljer Nästa bana. R startar om aktuell bana för alla.

| Nummer | Typ | Spelregler |
|---|---|---|
| 1–3 | Muren | Bygg trappan. I senare varianter krävs fler hopp efter muren. |
| 4–6 | Klockverket | Hoppa över hålet vid starten. Kugghjulen rullar från toppen till hålet. Bara den som träffas återvänder till start. |
| 7–9 | Islyktan | Isen med diamanter brister efter drygt en sekund och återbildas. |
| 10–12 | Takfesten | Ta dig över hustaken med gula fjädrar. |
| 13–15 | Pulsverket | Byt på marken eller i luften med uppåtpil, X eller Byt figur. Vinge hoppar högt, Sköld går genom laser och Skytt skjuter med F, RT eller Skjut. Håll inne för upprepade skott. Monster skickar den träffade till start. |

TeamCamera följer spelarnas gemensamma utbredning i spelvärlden. Tests/main.swift simulerar knapptryckningar på alla 15 banor och kontrollerar även kameran, omstart, is, laser, skott och kugghjul. Mobilvyn och spelkänslan behöver testas på fysiska enheter efter ändringarna.


## Banvarianter

- Muren har en trappa, en låg mur med separata vakttorn och ett magasin med staplade lådor och en fjäder.
- Klockverket har tre olika ramper och hålplaceringar. Ledge.height ger höjd till både SpriteKit och fysiken för figurer och kugghjul.
- Islyktan har en stig, en grenad led från mitten och en bana med start till höger.
- Takfesten har två spridda fjädrar, en dubbelstuds direkt efter start och en rad smala höghus.
- Pulsverket börjar med en bevakad port, en lasersluss respektive ett högt hopp. Hoppa som Vinge, byt två gånger till Skytt och skjut under hoppet. Figurbyte ändrar inte den pågående hoppbanan.
