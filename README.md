# Spielwerk

Das Designsystem für die Spiele von Kalkar IT (Bahnbaron, Panzergefecht). Es setzt auf
[Horizont](https://github.com/regetskcob/horizont) auf und ergänzt, was ein Spiel braucht und
Horizont bewusst ausschließt: Platten, die über einer lebenden Welt schweben, eine Titelschrift
je Spiel und die Abläufe, die in jedem Spiel gleich sein sollen.

Ziel: Wer eines der Spiele kennt, findet sich im anderen sofort zurecht. Einrichten, Starten,
Einstellen und Koppeln sehen gleich aus und liegen an derselben Stelle. Verschieden sind nur
Farbe, Titelschrift, Welt und das HUD der Runde.

## Einbinden

```yaml
dependencies:
  horizont:
    git: { url: https://github.com/regetskcob/horizont.git, path: flutter, ref: v0.26.2 }
  spielwerk:
    git: { url: https://github.com/regetskcob/spielwerk.git, ref: v0.1.0 }
```

Beide Pakete müssen auf denselben Horizont-Tag zeigen.

```dart
const game = SwGame(
  product: myProduct,                 // HorizontProduct: Akzent, Neutrale, Marke
  display: SwDisplay(family: 'Playfair', variable: true),
  inkLight: Color(0xFF1C2541),        // getönte Tinte auf hellem Grund, optional
);

MaterialApp(
  theme: buildSpielwerkTheme(game, Brightness.light),
  darkTheme: buildSpielwerkTheme(game, Brightness.dark),
  builder: (context, child) => SwScope(tv: onTv, child: child!),
);
```

## Was drin ist

| Teil | Bausteine |
| --- | --- |
| Theme | `SwGame`, `SwDisplay`, `buildSpielwerkTheme`, `SwTheme`, `SwForm`, `SwScope`, `SwRadius`, `SwSize` |
| Über der Welt | `SwPlate`, `SwPill`, `SwPillRow`, `SwValue`, `SwRoundButton`, `SwToast`, `SwToolBar`, `SwHud`, `SwScaled` |
| In Menüs | `SwCard`, `SwBackdrop` |
| Startseite | `SwStartPage`, `SwMode`, `SwStartAction`, `showSwModes` |
| Einführung | `SwOnboarding`, `SwAudience`, `SwIntroPage` |
| Einstellungen | `SwSettings`, `SwSettingsList`, `showSwSettings`, `SwKidsNotice` |
| Kopplung | `showSwPairing`, `SwPairingOption`, `SwNearby`, `SwPeer`, `SwCodeCard`, `SwCodeField`, `SwSeats` |
| Texte | `SwStrings.de`, `SwStrings.en` |

Regeln und Begründungen: [docs/leitfaden.md](docs/leitfaden.md).

## Beispielseite

`example/` zeigt jeden Baustein und jeden Ablauf mit zwei Musterspielen (hell und dunkel, Serife
und Versalien), auf Deutsch und Englisch, auch als Fernseher.

```sh
cd example && flutter run -d chrome
```

Die Bilder unter `example/test/goldens/` sind die Sichtreferenz des Systems.

## Prüfen

```sh
tool/verify.sh
```

Format, Analyse, Tests des Pakets, Bilder der Beispielseite, Web-Build der Beispielseite.
