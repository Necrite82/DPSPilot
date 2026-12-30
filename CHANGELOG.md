# Changelog

## 0.3.1

- Leveln: Unter der Höchststufe spielt „Automatisch“ bei den acht Klassen mit Simulator-Listen eine eigene kurze Level-Rotation aus den Grundzaubern der Klasse. Bisher kam mit wenigen Zaubern oft gar kein Vorschlag. Was du noch nicht gelernt hast, wird übersprungen; auf der Seite Rotation steht sie als „Leveln“ und lässt sich wie jede andere von Hand wählen. Der Jäger braucht das nicht, seine Listen spielen schon ab Stufe 1.

## 0.3.0

- Beim ersten Öffnen der Einstellungen nach einem Spielstart fehlten die Zaubernamen auf der Seite Cooldowns. Die Schriften werden jetzt schon beim Einloggen geladen.
- Maus über einem Zauber im Fenster: Der Tooltip des Spiels erscheint seitlich neben dem Fenster.
- Seite Rotation: Ein Linksklick nimmt einen Zauber aus der Rotation und wieder hinein. Beim Einloggen erinnert eine Chatzeile an ausgeschaltete Zauber. Bei importierten Listen legt jetzt der Rechtsklick fest, ob ein Zauber als Cooldown gilt.
- Import-Fenster: Adresse des Simulators zum Kopieren und drei Schritte, wie man zur eigenen Rotation kommt.
- Jede Rotation hat eigene Einstellungen: Cooldown-Tabelle und ausgeschaltete Zauber gelten nur für die Rotation, in der sie gesetzt wurden. So lassen sich mehrere importierte Rotationen wie Profile nutzen. Bisherige Einstellungen gehen an die gerade aktive Rotation.
- Seite Rotation: Der Eintrag „+ Eigene“ öffnet das Import-Fenster.
- Experimentell: Schmuckstücke mit Benutzen-Effekt erscheinen als eigene Zeile auf der Seite Cooldowns. Sie sind aus, bis du sie für eine Lage anschaltest. Wir konnten das nicht selbst im Spiel testen: Bitte schick nach ein paar Kämpfen `/dpp report`.
- Die Plakette unter dem Symbol zeigt nur noch die Lage (Boss, Trash, Solo), nicht mehr die Cooldown-Art.
- Kämpfe mitzählen: Je Kampf und Rotation wird gezählt, was vorgeschlagen und was gewirkt wurde. `/dpp report` zeigt das als eine gepackte Zeile für das Rückmelde-Formular; nach etwa 40 Kämpfen erinnert eine Chatzeile daran. Keine Namen, nichts verlässt das Spiel von selbst, abschaltbar auf der Seite Anzeige.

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
