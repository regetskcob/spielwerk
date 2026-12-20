# Änderungen

## 0.3.0

`SwCard` trägt den Look der Platte: helle Fläche, Plattenrand und Schatten statt der flachen,
getönten Fläche. Karten in Blättern sehen damit aus wie die Platten daneben. Die gewählte Karte ist
nur noch getönt, ohne dicken Akzentrand.

## 0.2.1

`SwOnboarding.onChoose`: Das Spiel kann eine Antwort auf „Wer spielt?“ ablehnen, bevor die Karten
aufgehen. So fragt ein Spiel, das den Kindermodus nur von Erwachsenen verlassen lässt, gleich bei der
Wahl und nicht erst nach der letzten Karte.

## 0.2.0

Playfair Display ist die Hausschrift der Spiele und wird wenig und gezielt gesetzt: Der Name des
Spiels auf der Startseite steht bei jedem Spiel in ihr (`SwTheme.wordmark`), auch wenn das Spiel
seine Überschriften serifenlos schreibt. `SwTheme.display` ist nur noch die größte Überschrift in
der Titelschrift des Spiels. Wer `SwTheme` selbst baut, gibt `wordmark` mit an.

## 0.1.0

Erste Fassung, abgeleitet aus Bahnbaron: Theme auf Horizont 0.26.2, schwebende Platte, Pille,
Werkzeugleiste, HUD-Rahmen, eine Kartenform, und die geteilten Abläufe Startseite, Einführung
mit „Wer spielt?“, Einstellungen mit Kindermodus, Kopplung. Beispielseite mit zwei Musterspielen.
