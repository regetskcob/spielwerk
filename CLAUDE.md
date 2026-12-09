# Spielwerk – Hinweise für Claude

Designsystem für die Spiele von Kalkar IT, auf Horizont. Zuerst `README.md`, dann
`docs/leitfaden.md` lesen: dort steht, wo Spielwerk von Horizont abweicht und warum.

- Code und Dartdoc Englisch (wie Horizont), README und `docs/` Deutsch.
- Jede öffentliche Klasse hat ein `///`; `flutter analyze` muss ohne Befund sein.
- Ein Baustein kommt erst ins Paket, wenn beide Spiele ihn brauchen. Spielspezifisches bleibt im
  Spiel und baut aus den Bausteinen.
- Keine rohen Farben, Abstände, Dauern: Tokens aus Horizont (`HzSpace`, `HzType`, `HzMotion`),
  eigene Maße nur in `SwRadius` und `SwSize`.
- Neue Wörter der geteilten Abläufe in `SwStrings`, immer DE und EN.
- Jede Änderung auf der Beispielseite zeigen (`example/`) und die Bilder neu erzeugen:
  `cd example && flutter test --update-goldens`, dann ansehen.
- Vor jedem Commit `tool/verify.sh`. Flutter 3.47 (`~/flutter/3.47.1/bin`).
- Version in `pubspec.yaml`, `CHANGELOG.md` und Git-Tag gehören zusammen; die Spiele hängen an
  einem Tag und müssen denselben Horizont-Tag tragen wie dieses Paket.
