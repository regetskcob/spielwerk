# Leitfaden

Spielwerk ist aus Bahnbaron abgeleitet und gilt für jedes Spiel von Kalkar IT. Was hier nicht
steht, regelt Horizont (`CLAUDE.md` und `docs/flutter.md` dort).

## Verhältnis zu Horizont

Von Horizont bleiben Abstände (`HzSpace`), Schriftskala (`HzType`), Mona Sans zum Bedienen,
Monaspace für alles Gemessene, Statusfarben mit Wort und Zeichen, Bewegung (`HzMotion`,
`resolveMotion`), Fokus und die Fernseher-Maße (`HzTv`). Ein Spiel ist ein `HorizontProduct`.

Spielwerk weicht an vier Stellen ab, und nur dort:

| Horizont | Spielwerk | Warum |
| --- | --- | --- |
| Linien statt Schatten, nichts schwebt | `SwPlate` schwebt mit Schatten und heller Kante | Über einem bewegten Bild trägt eine Haarlinie nicht. Die Platte muss sich vom Bild lösen, sonst liest man sie nicht. |
| Flächen deckend | Platte zu 94 % gefüllt | Die Welt bleibt unter den Ecken ahnbar; kein Weichzeichner, der kostet bei jedem Bild Akku. |
| Radien 8 und 14 | 20 (Platte, Karte), 28 (Menüplatte), Pille | Eine Platte ist ein Gegenstand über der Welt, kein Bereich einer Seite. |
| Literata für Überschriften | Playfair Display als Hausschrift (`SwTheme.wordmark`), im Paket | Die Titelschrift aus Bahnbaron ist das Erkennungszeichen aller Spiele von Kalkar IT, wenig und gezielt gesetzt: Sie schreibt den Namen des Spiels auf der Startseite, bei jedem Spiel, und sonst nichts (Daniel, 10.12.2026). Überschriften im Spiel sprechen in der Titelschrift des Spiels (`SwGame.display`): Bahnbaron behält dort Playfair, Panzergefecht nimmt `SwDisplay.sans` (Mona Sans, extrafett). Alles andere bleibt Mona Sans und Monaspace. |
| Kennungen in Versalien | keine Versalien | Texte stehen, wie man sie schreibt; kein Baustein schreibt groß, auch nicht `uppercase` in `SwDisplay` ohne Not (Daniel, 09.12.2026: „CAPSLOCK weitestgehend vermeiden“). Die Serife nur für den Namen des Spiels auf der Startseite und, wo ein Spiel sie als Titelschrift führt, für seine Überschriften. |

Dazu kommt Touch-Dichte auf jeder Plattform: Menüs eines Spiels werden mit Daumen, Controller
oder Fernbedienung so oft bedient wie mit der Maus.

Seiten ohne Welt dahinter (Konto, Rechtliches, lange Listen) bleiben reines Horizont.

## Regeln

- **Eine Kartenform.** Spielarten, Spielstände, Geräte in der Nähe und die Antworten auf „Wer
  spielt?“ sind alle `SwCard`: Zeichen, Name, eine Zeile, am Ende höchstens ein Wert.
- **Nichts springt.** Eine Platte ist so hoch wie ihr höchster Zustand (`SwOnboarding`), ein
  leerer Platz bleibt frei (`SwNearby`, „Zurück“ in der Einführung, der Hinweis im HUD).
- **Menüs mittig.** Eine Menüplatte wird höchstens `SwSize.menu` (420) breit, ab Tablet
  `SwSize.menuWide` (480) und wächst dann als Ganzes mit `SwForm.scale`.
- **Ein Akzent.** Er markiert die Hauptaktion und die Auswahl. Der Name des Spiels über der Welt
  steht im Akzent des dunklen Grunds (`SwTheme.onWorld`), weil die Welt dort abgedunkelt ist.
- **Alle Formfaktoren.** `SwForm` kennt Handy, breit und Fernseher. Die Form folgt dem Platz,
  nicht dem Gerät; nur den Fernseher nennt die App (`SwScope`). Menüs und HUD wachsen über
  `SwScaled` als ein Stück: 1,25 ab Tablet, 1,5 am Fernseher, dort mit dem sicheren Rand 80/60.
- **Texte.** Die Wörter der geteilten Abläufe liegen in `SwStrings` (DE und EN). Alles
  Spielspezifische reicht das Spiel herein.

## Die geteilten Abläufe

**Startseite** (`SwStartPage`): die Welt des Spiels im Hintergrund, der Name darüber, eine
Platte mit höchstens drei Spielarten. Alles Weitere liegt hinter „Weitere Spielarten“
(`showSwModes`), dort heftet die Nadel eine Spielart auf die Startseite. Darunter die Reihe der
Zeichen, in dieser Reihenfolge: Spielspezifisches, Einführung, Einstellungen. `header` ist das
eigene Stück des Spiels (Spielstand, Pilot, letzte Runde).

**Einführung** (`SwOnboarding`): zuerst „Wer spielt?“, dann wenige Seiten mit je einem Gedanken,
während die Welt dahinter mitwächst. Überspringen ab dem zweiten Besuch.

**Einstellungen** (`showSwSettings`): Töne, Musik, Kindermodus, Sprache, immer in dieser
Reihenfolge und beschriftet. Eigene Zeilen des Spiels davor (Konto, Kauf) oder danach
(Rechtliches).

**Kindermodus:** Der Schalter gehört dem System, die Bedeutung dem Spiel (`kidsHint` sagt sie in
einer Zeile). Einschalten ist frei. Ob Ausschalten eine Eltern-Abfrage braucht, entscheidet das
Spiel in `onKids`. Ist er an, zeigt die Startseite `SwKidsNotice`: Eltern sehen es, ohne die
Einstellungen zu öffnen, und ein Kind liest darin nichts, was ihm fehlt. Ein Spiel ohne
Kinderfassung lässt `onKids` weg und fragt in der Einführung nicht.

**Kopplung:** „Zusammen spielen“ öffnet `showSwPairing` mit den Rollen (einladen, beitreten, am
Fernseher) und darunter `SwNearby`, damit Beitreten ein Tipp ist, wenn im Zimmer schon jemand
angefangen hat. Der wartende Bildschirm zeigt `SwCodeCard` (Code groß, Bild zum Scannen) und
`SwSeats` (wer sitzt wo, frei oder verbunden in Wort und Zeichen). Wer einen Code hat, tippt ihn
in `SwCodeField` oder scannt. Die Technik dahinter (Multipeer, Realtime, QR) bleibt im Spiel.

## HUD

Das HUD ist je Spiel verschieden, der Rahmen nicht. `SwHud` hat sieben Plätze um die Runde und
keinen in der Mitte:

```
topStart        top        topEnd
start                         end
             (toast)
bottomStart   bottom    bottomEnd
```

- `topStart` verlassen oder pausieren, `top` worum es geht (Werte, Ziel, Uhr), `topEnd`
  Nebensächliches (Tempo, Ton, Karte).
- `bottom` die Werkzeuge des Augenblicks (`SwToolBar`, drei bis sechs, nie umbrechend),
  `bottomStart` und `bottomEnd` die Daumen (Stick, Feuer).
- Die mittigen Plätze werden höchstens `SwSize.hud` breit.
- Auf dem Handy rückt `top` unter die Eckknöpfe, statt sich dazwischen zu quetschen.
- Werte als `SwPill`, mehrere auf engem Raum als `SwPillRow` mit `SwValue`.
- Ein Hinweis ist ein `SwToast` über der Leiste: Umkehrfarbe, verschwindet von selbst.

So wenig wie möglich: Was nicht in jeder Sekunde der Runde gebraucht wird, gehört hinter einen
Knopf, nicht aufs Bild.

## Stand und Grenzen

- Horizont 0.26.2 und Flutter 3.47, weil beide Spiele dort stehen. Horizont 0.27 verlangt
  `material_ui`; das Heben geht nur für Spielwerk und beide Spiele zusammen.
- Playfair Display liegt im Paket (OFL, `fonts/Playfair-OFL.txt`). Kein QR-Zeichner: das
  QR-Widget bringt das Spiel mit.
- Eine Schrift des Spiels immer mit `package` angeben oder nicht erben lassen: Beim Mischen in
  einen Horizont-Stil sucht Flutter sie sonst im Paket `horizont`.
