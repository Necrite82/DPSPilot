# Changelog

## 0.2.1

- Die Schriftdateien im Paket von 0.2.0 waren beschädigt: Zaubernamen erschienen als Kästchen, Beschriftungen in der Standardschrift des Spiels. Jetzt kommen sie unverändert ins Paket.

## 0.2.0

- Knopf an der Minimap: Linksklick öffnet die Einstellungen, Rechtsklick wechselt die Lage. Abschaltbar.
- Berichtsfenster: Ein Klick in das Feld mit der Formular-Adresse löst keinen Lua-Fehler mehr aus.
- Markierung wahlweise rund statt eckig, auf den Tasten und beim Symbol.
- Die Lage steht als Plakette unter dem Symbol; ein Klick öffnet die Auswahl Automatisch, Boss, Trash, Solo. Abschaltbar.
- Lauf-Hinweis des Jägers als farbige Plakette.
- Einstellungen als Cockpit-Instrument: Bildschirm mit den Seiten Cooldowns, Anzeige und Rotation, Tasten am Gehäuse, Drehknopf für die Lage, Hauptschalter.
- Cooldowns lassen sich je Zauber und Lage einstellen: in der Rotation, als Hinweis oder aus. Ein Klick auf Boss, Trash oder Solo stellt die ganze Spalte um.
- Die Seite Rotation zeigt die Zauber der aktiven Rotation in ihrer Reihenfolge.
- Eigene Schriften für Fenster, Plakette und Lauf-Hinweis (Barlow, SIL Open Font License).

## 0.1.1

- Das Berichtsfenster zeigt die Adresse des Rückmelde-Formulars zum Kopieren.
- Hexenmeister und Druide: Zaubernamen in den Hinweisen der Klassenseite kommen aus dem Spiel.

## 0.1.0

- Erste Fassung: nächster Zauber als Symbol und als Rahmen auf der Aktionstaste, für alle neun Klassen.
- Cooldowns getrennt für Boss, Trash und Questen: in der Rotation, als Hinweis oder ausgeblendet.
- Rotationen aus den Listen von WoWSims Forever, gewählt nach Talenten, Waffen und Gestalt.
- Import eigener Rotationen aus dem Simulator (`/dpp import`).
- Aufzeichnung eines Kampfes und Bericht zum Kopieren (`/dpp test`, `/dpp report`).
