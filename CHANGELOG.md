# Changelog

## 0.3.2

- Leveln, alle acht Klassen mit Simulator-Listen: Die Level-Rotationen sind gegen den Quelltext des Simulators abgeglichen und richten sich jetzt nach deinen Talenten. Forevers eigene Zauber und Talente sind drin, der Füllzauber folgt dem Baum mit den meisten Punkten, und Zauber, die auf einen Proc warten, kommen nur mit Proc.
- Schamane: Blitzschlag im Nahkampf nur noch, wenn er ohne Zauberzeit losgeht (volle Waffe des Mahlstroms oder Schnelligkeit der Natur). Ob Nahkampf oder Zauberer, entscheiden die Punkte in Verstärkung und Elementar. Totems kommen in den Lücken: Verbrennung für alle, Erdstärke und Windzorn nur im Nahkampf, sonst Steinhaut; dazu Manaquelle. Feuernova ab zwei Gegnern, Kettenblitzschlag für Zauberer ab zwei Gegnern, Wasserschild statt Blitzschlagschild.
- Schamane, Magier, Priester, Druide: Cooldowns, die der Simulator von selbst drückt und die deshalb in keiner Liste standen, erscheinen jetzt als Cooldown, auch auf der Höchststufe: Zorn des Scharfsehers, Schnelligkeit der Natur, Arkane Macht, Verbrennung, Seele der Macht.
- Paladin: Ein Richturteil verbraucht in Forever das Siegel nicht. Die Rotation hält ein Siegel und richtet bei jeder Gelegenheit: Befehl, mit Verschanzen Furor, sonst Rechtschaffenheit. Neu dabei: Heiliger Stoß, Schnelles Richturteil, Heiliger Schock mit Göttlicher Gunst davor, Heiliger Schild, Weihe ab zwei Gegnern.
- Priester: Gedankenschlag vor Heiliger Pein für jeden Baum. Mit Gedankenschinden fallen Heilige Pein und Heiliges Feuer weg. Schattengestalt, Vampirumarmung, Verschlingende Seuche (nur mit ihrem Talent), Sühne und Sternensplitter sind dabei. Schattenwort: Tod bleibt draußen, es kostet ein Drittel des eigenen Lebens.
- Magier: Der Füllzauber folgt dem Baum: Arkane Geschosse, Feuerball oder Frostblitz. Pyroschlag kommt, sobald sein Talent (Heating Up) oder Geistesgegenwart ihn verkürzt haben, Eislanze und Arkane Geschosse auf ihren Proc. Arkanschlag einmal je Ladungsdauer, Arkaner Zorn, Eisbarriere, Hervorrufung, wenn das Mana für nichts anderes reicht.
- Magier auf der Höchststufe: „Automatisch“ wählte die Frostfeuer-Liste für jeden Magier ab Stufe 40, weil jeder den Frostfeuerblitz lernt. Jetzt nur noch mit Punkten in Feuer und Frost und ohne Arkan.
- Hexenmeister: Alle DoTs zuerst (Feuerbrand, Verderbnis, Omen der Pein, Lebensentzug), dann der Füllzauber des Baums: Zermürben, Verbrennen, Blutsauger mit seinem Talent, sonst Schattenblitz. Ein Schattenblitz ohne Zauberzeit geht vor. Feuersbrunst und Schattenbrand erst mit allen fünf Punkten im Talent Shadow and Flame. Aderlass, wenn das Mana für nichts anderes reicht.
- Krieger: Eine Liste für alle Haltungen. Siegesrausch, Überwältigen, Rache, Hinrichten, dann die Schläge des Baums, Zerschmettern nur mit seinem Talent, Wirbelwind, Aufspießender Stoß. Heldenhafter Stoß und Spalten warten, solange ein Schlag darüber auf Wut wartet, und kommen nicht doppelt, wenn sie schon für den nächsten Schlag anstehen.
- Schurke: Finisher ab vier Punkten, Zerhäckseln aus den zwei oder drei übrigen. Verstümmeln, Blutsturz, Geisterhafter Stoß, Todesmal, Konzentration, Erdrosseln mit Gemeinheiten, Fieser Trick aus der Verstohlenheit. Finsterer Stoß frisst Verstümmeln und Blutsturz keine Energie weg; Scharfe Klinge kommt, wenn die Energie knapp ist.
- Druide: Zauber der Zaubergestalt werden in Katzen- und Bärengestalt zurückgehalten: Das Spiel würde sie durchlassen und die Gestalt beenden. Katze: Wilder Biss ab vier Punkten, Krallenhieb, Klaue, Feenfeuer, Machtverschiebung. Bär: Urtümlicher Biss, Aufschlitzen, Prankenhieb, Zermalmen, Wutanfall. Zauberer: Moonkingestalt, Mondfeuer, Insektenschwarm, Zorn.
- `/dpp test` zeigt zusätzlich, was die neuen Zeilen brauchen: die Zauberzeit jedes Zaubers, welche Tasten das Spiel aufleuchten lässt, was gerade nicht nutzbar ist und welche Talente gelesen wurden. Im Spiel gemessen (Schamane): Die Zauberzeit ist im Kampf lesbar und sinkt mit den Stapeln der Waffe des Mahlstroms.
- Tests: Jede Klasse wird mit jeder Kombination gelernter Zauber und Talente durchgespielt, je ein Kampf mit und einer ohne Procs. Geprüft wird, dass ab Stufe 1 immer etwas zu drücken ist, nie ein ungelernter Zauber kommt, Proc-Zauber nicht ohne Proc kommen und jede Zeile einen Charakter hat, für den sie gilt. Alle Zaubernummern werden gegen die Daten des Simulators geprüft.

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
