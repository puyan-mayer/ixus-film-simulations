# IXUS Film Simulations

Kostenlose Filmsimulationen für die **Canon IXUS 85 IS / PowerShot SD770 IS**: elf Filmlooks, Korn und Bloom direkt im normalen Kameramenü. Die Fotos kommen fertig aus der Kamera (SOOC, Straight out of Camera), ganz ohne Bearbeitung.
Jedes Foto wird zweimal gespeichert: als entwickeltes JPG und als unveränderte RAW-Datei (DNG).

Die Software läuft von der Speicherkarte. In den Speicher der Kamera wird nichts geschrieben. Mit einer anderen Karte hast du wieder die originale Kamera.

[English](README.md) · [Animierte Anleitung](https://puyan.de/ixus-film-simulations/de/)

> Sample images coming soon.

## Was mit einem Foto passiert

- **Weiche Lichter.** Ist ein Film gewählt, belichtet die Kamera bis zu eine Blende knapper und hellt das Bild beim Entwickeln wieder auf. Helle Stellen laufen dadurch weich aus wie auf Film, statt hart weiß zu werden. Die RAW-Datei ist entsprechend dunkler: Beim Bearbeiten die Belichtung etwa um eine Blende anheben.
- **Rote Augen.** Nach einem Blitz sucht die Kamera rote Pupillen und macht sie im JPG dunkel. Das dauert ein bis drei Sekunden länger.
- **Einstellungen in der Datei.** Film, Korn und Bloom stehen in den Metadaten des JPG, im Feld „User Comment“ (Benutzerkommentar).

Ohne Film („My Colors“ aus) passiert nichts davon.

## Einrichten

Du brauchst die Kamera, eine SD- oder SDHC-Karte mit 4 bis 32 GB und einen Computer mit Kartenleser.

1. **Kamera prüfen.** Vorne muss IXUS 85 IS oder PowerShot SD770 IS stehen. Andere Modelle gehen nicht.
2. **Alles von der Karte kopieren.** Sie wird gleich komplett gelöscht.
3. **Kartendatei laden**, und zwar aus dem [neuesten Release](https://github.com/puyan-mayer/ixus-film-simulations/releases/latest). Nicht entpacken.
   - Karte mit 4 oder 8 GB: `ixus85-film-simulations-4gb.img.xz`
   - Karte mit 16 oder 32 GB: `ixus85-film-simulations-16gb.img.xz`
4. **Auf die Karte schreiben**, mit dem kostenlosen [balenaEtcher](https://etcher.balena.io/): **Flash from file** (geladene Datei), **Select target** (SD-Karte), **Flash!** Achte darauf, dass du wirklich die SD-Karte auswählst. Will Windows die Karte danach formatieren, klick auf Abbrechen.
5. **Schieber an der Karte nach unten auf Lock.** Nur von einer gesperrten Karte startet die Kamera die Filmsimulationen. Fotos speichern kann sie trotzdem.
6. **Karte einlegen und einschalten.** Den Modusschalter auf Fotografieren stellen, FUNC./SET drücken und **Manuell** statt Auto wählen, denn Auto versteckt die Farbeinstellungen. Dann steht oben im Bild der Name des Films.
7. **FUNC./SET drücken** und die drei Einträge einmal durchgehen:
   - Film, dort wo sonst „My Colors“ ist
   - Bloom (Aus, Normal, Stark), dort wo sonst die Lichtmessung ist
   - Korn (Aus, Normal, Stark), dort wo sonst die Kompression ist
8. **Foto machen.** Das Entwickeln dauert etwa acht Sekunden, mit Blitz bis zu zwölf. Warte, bis der Filmstreifen auf dem Bildschirm weg ist, bevor du ausschaltest oder die Karte herausnimmst.

Deine Fotos liegen auf dem Laufwerk `FOTOS`. Das kleine Laufwerk `START` in Ruhe lassen, darauf ist das Programm.

## Wenn etwas nicht klappt

- **Die Kamera sagt, die Karte sei gesperrt:** Die Startdatei fehlt oder ist kaputt. Schritte 3 bis 5 wiederholen.
- **Die Kamera geht aus oder blinkt beim Start:** Vermutlich hat sie eine andere Firmware. Die Software ist für 1.00A gemacht und akzeptiert auch 1.00B. Nachsehen: Schieber nach oben, Wiedergabe einschalten, FUNC./SET halten und DISP drücken.
- **Keine Filmnamen im Menü:** Die Kamera ist im Auto-Modus. Auch bei Videos gibt es keine Filme.
- **Karte nicht in der Kamera formatieren.** Dann sind die Filmsimulationen weg. Zum Löschen von Fotos die Löschfunktion der Kamera nehmen.
- **Farbige Punkte, immer an derselben Stelle:** Einzelne Pixel des Sensors sind verschlissen, das ist in dem Alter normal. Schreib ihre Positionen in der RAW-Datei in eine Textdatei `PIXEL.TXT` im Ordner `CHDK` auf `FOTOS`, pro Zeile `x y`, höchstens 64. Die Kamera füllt sie dann beim Entwickeln mit einem Film aus den Nachbarpixeln.
- **Kamera ohne Filmsimulationen benutzen:** eine andere Karte nehmen. Mit dem Schieber nach oben startet auch diese Karte die normale Kamera, dann ist aber nur in den 64 MB von `START` Platz für Fotos.

Getestet auf einer Kamera mit Firmware 1.00A. Du nutzt es auf eigene Gefahr und ohne Garantie.

Filmliste, Selberbauen, Quellen und Lizenzen stehen in der [englischen README](README.md).
