# Operation Midnatt för Mac

Dubbelklicka på Operation Midnatt.app för att spela. Efter kodändringar bygger och startar Starta.command appen. Bygg.command bygger enbart. Första bygget kan ta flera minuter med Command Line Tools.

Gå med vänster och höger pil, hoppa med mellanslag och ta eller lägg med uppåtpil. På handkontroll används styrkors eller vänster spak, A och X. Tryck Esc eller håll in B i tre sekunder för att lämna spelomgången. R startar om för alla.

På första banan bär du tre lådor till plusmarkeringarna. Plusen är bara riktmärken. Stå still för att lägga en låda framför dig eller ovanpå en annan. Släpp under gång för att låta lådan glida. Släpp i luften för att kasta uppåt, med en riktning för att kasta framåt. Dubbeltryck på vänster eller höger inom 0,25 sekunder och håll kvar för att springa. Hoppa upp på trappan och sedan på muren. En spelare på den gröna plattan räcker för vinst.

Sources/Game.swift innehåller plattformsoberoende spelregler. Sources/main.swift innehåller inmatningen, SpriteKit-scenen och Mac-fönstret. Xcode-målet för tvOS återanvänder scenen och spelreglerna med appstart och ljud i `tvOS/`. Se [README](README.md#installera-på-apple-tv) för installation och kontroller på Apple TV.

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

Välj 1–9 med siffertangenterna och 10–18 med Skift + 1–9, 19 med 0 och 20 med Skift + 0. Laget går vidare när någon når mål och väljer Nästa bana. R startar om aktuell bana för alla.

| Nummer | Typ | Spelregler |
|---|---|---|
| 1–4 | Muren | Bygg trappan. I senare varianter krävs fler hopp efter muren. |
| 5–8 | Klockverket | Hoppa över hålet vid starten. Kugghjulen rullar från toppen till hålet. Bara den som träffas återvänder till start. |
| 9–12 | Islyktan | Isen med diamanter brister efter drygt en sekund och återbildas. |
| 13–16 | Takfesten | Ta dig över hustaken med gula fjädrar. |
| 17–20 | Pulsverket | Byt på marken eller i luften med nedåtpil, X eller Byt figur. Vinge hoppar högt, Sköld går genom laser och Skytt skjuter med hoppknappen och kan inte hoppa. Håll inne för upprepade skott. Monster skickar den träffade till start. |

Varje värld avslutas med en kort bossbana. På bana 4 möter laget Murväktaren, på 8 Tidsätaren, på 12 Frostjätten, på 16 Nattvingen och på 20 Reaktorn. Träffa bossen med fem kastade eller glidande lådor. Varje träff krossar lådan och tar ett hjärta. Om bossen går in i en stillastående låda krossas lådan utan att bossen förlorar ett hjärta. Skott gör ingen skada på bossar. När bossen besegras visas målknappen. Om alla är spöken lämnar bossen också ett hjärta så att någon kan återupplivas och gå i mål.

TeamCamera följer spelarnas gemensamma utbredning i spelvärlden. Tests/main.swift simulerar knapptryckningar på alla 20 banor och kontrollerar även kameran, omstart, is, laser, skott och kugghjul. Mobilvyn och spelkänslan behöver testas på fysiska enheter efter ändringarna.


## Banvarianter

- Muren har en trappa, en låg mur med separata vakttorn och ett magasin med staplade lådor och en fjäder.
- Klockverket har tre olika ramper och hålplaceringar. Nya hjul faller i en sekund mot en blinkande pil innan de rullar. Ledge.height ger höjd till både SpriteKit och fysiken för figurer och kugghjul.
- Islyktan har en stig, en grenad led från mitten och en bana med start till höger.
- Takfesten har två spridda fjädrar, en dubbelstuds direkt efter start och en rad smala höghus.
- Pulsverket börjar med en bevakad port, en lasersluss respektive ett högt hopp. Hoppa som Vinge, byt två gånger till Skytt och skjut under hoppet. Figurbyte ändrar inte den pågående hoppbanan.

## Lådor, Spiralen och ljud

Lådorna kan följa med till sista plattformen i Muren. Lådans mitt avgör om den har stöd. Om den faller ut ur banan kommer en ersättningslåda vid starten. På bana 6 måste spelarna förflytta sig i sidled och studsa från den gula rampen för att nå övre delen.

M växlar Macens spelljud. Sources/Effects.swift använder inbyggda macOS-ljud. Spelets tester kontrollerar ljudhändelser, lådornas placering, ersättning efter fall och vägen genom Spiralen. Ljudnivåerna behöver bedömas under spel.

## Samspel och hinder

Varje bana har minst tre lådor, och ingen låda har sin ursprungsplats i kugghjulens väg. Dubbelverket (7) har fem lådor. På Tidsätaren (8) finns lådorna på startsidan av hålet. Använd uppåtpil, X eller Ta / lägg för att bära, släppa och kasta dem som på Muren. En träff förstör både hjulet och lådan. Lådan återkommer på sin ursprungsplats när den är ledig. Takfesten (13–15) har två till fyra fladdermöss med varierande cirkelbanor. En träff skickar spelaren till start.

I Pulsverket måste alla utom Sköld undvika laserstrålar. Hoppa som Sköld mitt i strålen så kan en annan spelare gå under. När Skytt är vald fungerar mellanslag, A och mobilens hoppknapp som avtryckare. Mobilknappen växlar automatiskt mellan Hoppa och Skjut för varje spelare.

## Spelartorn

Hoppa upp på en lagkamrat för att följa med när spelaren går, springer och hoppar. Flera spelare kan stå på varandra. Gå åt sidan eller hoppa för att lämna tornet. Om en spelare i mitten hoppar följer de som står ovanpå med.

## Banornas kanter

Startgolvet fortsätter bakåt till en markerad vägg. På Motvind ligger väggen till höger om starten och på Tvillingtopparna går det att gå åt båda håll. För att vinna måste någon stå på den gröna målknappen. Hoppar man över den kan man falla ner på andra sidan, där lägre plattformar kan fånga upp spelaren.

Alla banor har golv vid båda ytterväggarna. På Muren, Takfesten och Pulsverket leder fasta trappsteg med pilar tillbaka till målplattformen. Hål mellan plattformar inne på banorna finns kvar.

## Hjärtan och spöken

Varje spelare börjar med tre hjärtan. Dödsfall kostar ett hjärta. Liv följer med till nästa bana. R, direktval av bana och en ny spelomgång efter finalen ger tre hjärtan igen.

Vid noll hjärtan blir spelaren ett spöke. Spöket får utforska, hoppa, hantera lådor och byta figur i Pulsverket. Som skytt kan spöket varken hoppa eller skjuta. Det kan inte vinna, skjuta eller bära andra spelare. Monster, kugghjul och laser skadar inte spöken. Fall i avgrunden flyttar spöket till start.

Varje ny låda ger 25 % chans till ett hjärta första gången den lyfts från sin startplats. Hoppa upp till hjärtat för att få ett liv. Med tre liv lämnar du hjärtat kvar. Spöken återupplivas med ett liv. Lådorna splittras med ett kras när ett kast dödar ett monster, vid kollision med kugghjul eller vid fall på minst 264 spelpunkter (tre lådhöjder) och ersätts på ursprungsplatsen när den är ledig. På banor som tidigare saknade lådor finns en strax bakom starten.

Ta eller släpp med ↑ eller X. I Pulsverket används ↑ eller styrkors ned för lådor och ↓ eller X för figurbyte. Mobilen har Ta / lägg på alla banor.

Landa på fladdermöss ovanifrån för att besegra dem och studsa uppåt. Fladdermöss och skjutna markmonster försvinner i tio sekunder och syns sedan halvgenomskinliga och ofarliga i tre sekunder innan de blir farliga igen.


På bana 5, 6, 9, 13–15 och 17–19 finns lådan till vänster utanför startbilden. På bana 11 ligger den till höger. Vid dödsfall tappar spelaren sin låda på plats. Både levande spelare och spöken kan slå ut fladdermöss och markmonster med kastade eller glidande lådor. Hjärtan och lådor som går sönder har egna ljud.
