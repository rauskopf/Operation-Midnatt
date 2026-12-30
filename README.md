# Operation Midnatt

Ett samarbetsspel för macOS med 20 banor i Swift och SpriteKit. Spela med tangentbord, handkontroll eller mobil. Var fjärde bana har en boss. Träffa den med fem lådor för att få fram målknappen. Även spöken kan kasta lådor, men en levande spelare måste nå målet.

## Bygg och spela

Öppna Terminal i projektmappen på en Mac med Swift och macOS SDK (Xcode eller Command Line Tools). Kör

```sh
./Starta.command
```

Skriptet bygger och öppnar Operation Midnatt.app. För att bara bygga, kör `./Bygg.command`. Appen och byggcachen skapas lokalt.

Använd piltangenterna för att gå, mellanslag för att hoppa och uppåtpil för att interagera. Mobilspelare kan skanna QR-koden på samma betrodda lokala nätverk.

Se [projektguiden](PROJECT.md) för alla kontroller, banor och tester.
