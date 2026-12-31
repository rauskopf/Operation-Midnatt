# Operation Midnatt

Ett samarbetsspel för macOS och Apple TV med 20 banor i Swift och SpriteKit. Var fjärde bana har en boss. Träffa den med fem lådor för att få fram målknappen. Även spöken kan kasta lådor, men en levande spelare måste nå målet.

## Bygg och spela

Öppna Terminal i projektmappen på en Mac med Swift och macOS SDK (Xcode eller Command Line Tools). Kör

```sh
./Starta.command
```

Skriptet bygger och öppnar Operation Midnatt.app. För att bara bygga, kör `./Bygg.command`. Appen och byggcachen skapas lokalt.

Använd piltangenterna för att gå, mellanslag för att hoppa och uppåtpil för att interagera. Mobilspelare kan skanna QR-koden på samma betrodda lokala nätverk.

## Installera på Apple TV

1. Installera fullständiga Xcode med tvOS-stöd. Öppna `Operation Midnatt.xcodeproj` och välj **Operation Midnatt tvOS**.
2. Lägg till ditt Apple-konto i **Xcode → Settings → Accounts**. Välj ditt team under målets **Signing & Capabilities**. Om bundle-ID:t redan används, välj ett unikt ID.
3. Öppna **Inställningar → Fjärrkontroller och enheter → Fjärrapp och enheter** på Apple TV:n. Parkoppla den från **Window → Devices and Simulators** i Xcode. Aktivera utvecklarläge på Apple TV om du uppmanas att göra det.
4. Välj Apple TV:n som kördestination i Xcode och tryck **Run** (⌘R). Appen kräver tvOS 15 eller senare.

På Siri Remote: vänster/höger går, spela/paus hoppar eller skjuter, mitten hanterar lådor eller byter figur på bana 17–20 (då hanterar nedåt lådan). Uppåt går till nästa bana efter vinst. Med en handkontroll används styrkorset/vänsterspaken, A, X, nedåt och Y. Tryck på mitten, spela/paus eller A för att gå med, eller skanna QR-koden med en mobil på samma nätverk.

Håll in B i tre sekunder för att lämna spelomgången med en handkontroll. För att gå till Apple TV:s hemskärm, använd TV-knappen på Siri Remote.

Se [projektguiden](PROJECT.md) för alla kontroller, banor och tester.
