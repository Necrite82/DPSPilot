# DPS-Pilot

Die Rotationshilfe, die für WoW Forever gemacht ist: DPS-Pilot zeigt den nächsten Zauber, als Symbol auf dem Bildschirm
und als Rahmen auf der Aktionstaste, für alle neun Klassen.

- **Für Forever gemacht:** Streichertritt, Arkaner Zorn, Zermürben und Forevers andere neue Zauber und Talente sind von
  Anfang an in den Rotationen.
- **Echte Daten:** Die Prioritäten stammen aus den Rotationslisten des Simulators WoWSims Forever.
- **Alle neun Klassen:** Schadensklassen und Tanks, gewählt nach Talenten, Waffen und Gestalt.
- **Cooldowns nach Lage:** getrennt für Boss, Trash und Questen.

Aufbau: ein Hauptaddon, dazu ein Modul pro Klasse, das nur für deine Klasse geladen wird.

Stand 0.3.2: Hauptaddon, Module für alle neun Klassen und der Import eigener Rotationen. Im Spiel gespielt wurden
bisher der Jäger und, beim Leveln, der Schamane.

## Cooldowns je nach Lage

Für Boss, Trash und Questen/Solo stellst du getrennt ein, was mit den Cooldowns passiert, auf Wunsch für jeden
Cooldown einzeln:

| Einstellung | Wirkung |
| --- | --- |
| In der Rotation | Der Cooldown wird wie jeder andere Zauber vorgeschlagen. |
| Als Hinweis | Kleines Symbol neben dem Vorschlag, goldener Rahmen auf der Taste. Du zündest ihn, wann du willst. |
| Ausgeblendet | Er wird gar nicht gezeigt. |

Voreinstellung: Boss in der Rotation, Trash ausgeblendet, Solo als Hinweis. Auf der Seite „Cooldowns“ stehen deine
Cooldowns als Zeilen und die drei Lagen als Spalten: Ein Klick auf ein Feld stellt diesen einen Zauber für diese eine
Lage um, ein Klick auf Boss, Trash oder Solo die ganze Spalte.

Die Lage erkennt DPS-Pilot so:

- **Boss:** ein Boss-Rahmen ist da, ein Bosskampf läuft, oder dein Ziel hat den Rang „Boss“ oder die Totenkopf-Stufe.
  Ein Bosskampf bleibt ein Bosskampf, auch wenn du auf ein Add wechselst.
- **Trash:** du bist in einer Gruppe oder in einem Dungeon oder Schlachtzug.
- **Solo:** alles andere.

Schneller Wechsel von Hand: der Drehknopf im Einstellungsfenster, ein Klick auf die Plakette unter dem Symbol, eine
Taste (Tastaturbelegung → Addons) oder
`/dpp boss`, `/dpp trash`, `/dpp solo`. Eine feste Wahl bleibt, bis du mit `/dpp auto` zurückstellst.

## Befehle

`/dpp` öffnet die Einstellungen. `/dpp boss | trash | solo | auto`, `/dpp on | off`, `/dpp lock | unlock`,
`/dpp mode <Name>`, `/dpp import`, `/dpp test`, `/dpp report` (zeigt, was das Spiel gerade lesen lässt).

## Jäger

Vier Listen, gewählt nach Talenten und Waffen oder von Hand (`/dpp mode auto | weave | melee | turret`):

- **Nahkampf** (Streichertritt gelernt, zwei Waffen): Raptorstoß, Fallen, Mungobiss, Streichertritt, Falke, Zurechtstutzen;
  Schlangenbiss und Schüsse auf dem Weg ins Ziel.
- **Melee-Weave** (Streichertritt gelernt, Zweihandwaffe): Schüsse und Schläge im Wechsel, mit Lauf-Hinweis REIN, RAUS,
  SCHUSS, SCHLAG.
- **Fernkampf** (ohne Streichertritt): Mal, Salve ab vier Gegnern, Mehrfachschuss ab zwei, Schlangenbiss, Falke,
  Arkaner Schuss, Gezielter Schuss, Scharfschützenschuss.
- Hängt der Gegner an dir, gilt immer die Nahkampf-Liste.

Sprengfalle ab zwei Gegnern in Reichweite, Salve ab fünf (Fernkampf: ab vier). Cooldowns: Schnellfeuer, Zorn des
Wildtiers, Kochendes Blut, Berserker.

## Eigene Rotationen importieren

Für abweichende Skillungen, für Klassen ohne eigenes Modul oder für eine Rotation, die du im Simulator selbst gebaut
hast:

1. Den Simulator [WoWSims Forever](https://wowsims.com/forever/) im Browser öffnen, die Klasse wählen, Talente und
   Rotation einstellen, dann Export → JSON und den Text kopieren. Die Adresse steht auch im Import-Fenster zum
   Kopieren. Die Dateien `*.apl.json` und `*.build.json` aus dem Simulator gehen genauso.
2. Im Spiel `/dpp import`, einen Namen vergeben, den Text einfügen, „Übernehmen“.
3. Auf der Seite „Rotation“ steht, wie viele Zeilen übernommen wurden und was ausgelassen oder angenommen wurde. Ein
   Rechtsklick auf einen Zauber legt dort fest, ob er als Cooldown gilt; vorbelegt ist alles mit einer Abklingzeit ab
   einer Minute.

Jede Rotation hat ihre eigenen Einstellungen, importierte wie die der Klassenmodule: die Cooldown-Tabelle und die
ausgeschalteten Zauber. Zwischen den Rotationen wechselst du auf der Seite „Rotation“ mit einem Klick; „+ Eigene“
öffnet dort das Import-Fenster.

**Schmuckstücke (experimentell):** Ein angelegtes Schmuckstück mit Benutzen-Effekt bekommt auf der Seite „Cooldowns“
eine eigene Zeile. Es ist in allen Lagen aus, bis du es anschaltest. Im Kampf verbirgt das Spiel seine Abklingzeit,
dann läuft eine eigene Uhr ab der Benutzung. Im Spiel getestet ist das nicht: `/dpp report` enthält dazu eigene Zeilen.

Einen Zauber, den du gerade nicht in der Rotation haben willst, nimmst du auf der Seite „Rotation“ mit einem Linksklick
heraus und mit einem weiteren wieder hinein. Das geht bei jeder Rotation, auch bei denen der Klassenmodule.

Das funktioniert für jede Klasse, auch ohne Klassenmodul. Übernommen werden Zauber, Bedingungen, Gruppen und Ketten.
Nicht übernommen werden Gegenstände, Tränke, Schmuckstücke, Laufwege und Zielwechsel. Was das Spiel im Kampf verbirgt,
bekommt einen festen Ersatzwert: Die Restdauer des Kampfes gilt als lang, fremde Buffs gelten als fehlend, Procs sind
nur außerhalb von Kämpfen zu sehen. Eine importierte Rotation ist deshalb nie ganz die des Simulators.

DPS-Pilot rechnet selbst nichts aus. Welche Rotation für eine Skillung die beste ist, entscheidet der Simulator; das
Addon spielt ab, was du ihm gibst.

## Die übrigen acht Klassen

Diese Module spielen die Listen des Simulators unverändert ab, mit denselben Grenzen wie ein Import: Was das Spiel im
Kampf verbirgt, bekommt einen festen Ersatzwert. Welche Liste gilt, entscheiden deine Talente und Waffen; von Hand
geht es mit `/dpp mode <Name>` oder auf der Seite „Rotation“. Wut und Energie gibt der Client im Kampf nicht als Zahl heraus:
Schwellen wie „ab 60 Energie“ gelten dann als erfüllt, sobald der Zauber bezahlbar ist. Combopunkte sind lesbar.

Der Druide wechselt die Liste mit der Gestalt, der Schamane führt für seine Totems eigene Uhren. Die Listen von
Paladin, Druide, Priester und Schamane liegen im Simulator als Text vor; `tools/siml.py` liest sie ein.

**Leveln:** Die Listen des Simulators sind für die Höchststufe geschrieben. Unterwegs fehlen die meisten ihrer Zauber,
und der Rest wartet oft auf einen davon. Unter der Höchststufe spielt „Automatisch“ deshalb eine eigene Level-Rotation
je Klasse, von uns geschrieben und gegen den Quelltext des Simulators abgeglichen. Auf der Seite „Rotation“ heißt sie
„Leveln“; wer lieber eine Liste des Simulators spielt, wählt sie dort von Hand. Passt ein Zauber nicht zu deiner
Spielweise, nimmt ihn ein Linksklick heraus.

- Sie richtet sich nach deinen Talenten: Der Füllzauber folgt dem Baum mit den meisten Punkten, Talent-Zauber kommen
  mit ihren Bedingungen dazu. Was noch nicht gelernt ist, wird übersprungen.
- Zauber, die auf einen Proc warten, kommen nur mit Proc. Sichtbar ist ein Proc für das Addon, wenn er die Zauberzeit
  verkürzt (Blitzschlag mit voller Waffe des Mahlstroms, Pyroschlag mit seinem Talent) oder das Spiel die Taste aufleuchten
  lässt. Stapel und Buffs selbst verbirgt das Spiel im Kampf.
- Wut, Energie und Mana sind im Kampf keine Zahlen. Füllangriffe wie Heldenhafter Stoß oder Finsterer Stoß warten
  deshalb, solange ein wichtigerer Zauber darüber nur auf Wut oder Energie wartet.
- Bewusst weggelassen ist, was sich nicht prüfen lässt oder beim Leveln schadet: Angriffe von hinten (Meucheln,
  Schreddern), Zauber gegen bestimmte Gegnerarten (Exorzismus), Schattenwort: Tod, lange Boss-Cooldowns.

`tests/leveling.lua` spielt jede Klasse mit jeder Kombination gelernter Zauber und Talente durch;
`python tests/run.py walk <klasse>` zeigt, wie oft jeder Zauber dabei an die Reihe kam. Die Zauberdaten dafür schreibt
`tools/build_spells.py` aus dem Simulator nach `tests/data/spells.json`.

Von diesen acht Klassen wurde bisher nur der Schamane im Spiel gespielt, und nur seine Level-Rotation. Alles andere ist
simuliert.

## Rückmeldung

DPS-Pilot zählt bei jedem Kampf ab sechs Sekunden mit, was vorgeschlagen und was gewirkt wurde, getrennt je Rotation.
Gespeichert werden nur Zähler und Zaubernummern, keine Namen von Charakter, Realm oder Ziel, und von selbst verlässt
nichts das Spiel. `/dpp report` zeigt die Zählung als eine gepackte Zeile; wer sie ins Rückmelde-Formular kopiert,
hilft, die Listen der Klassen zu verbessern, die wir nicht selbst spielen können. „Abgeschickt“ beginnt die Zählung
neu. Abschalten: Seite „Anzeige“, „Kämpfe mitzählen“. Ausgewertet wird mit `tools/read_reports.py`.

Für einen einzelnen Kampf im Detail: `/dpp test`, einmal kämpfen, dann `/dpp report`: Das Fenster zeigt einen Bericht zum Kopieren mit Klasse, Talenten, den
vorgeschlagenen und den gewirkten Zaubern. Er enthält keine Namen. Der Text gehört ins
[Rückmelde-Formular](https://forms.gle/Y7hq7YbWRnqmLHDs6), das ohne Anmeldung auskommt; die Adresse steht im Fenster zum Kopieren.

## Abdeckung

Die Rotationen kommen aus den Prioritätslisten von [WoWSims Forever](https://github.com/wowsims/forever)
(`ui/specs/<Klasse>/<Spec>/`, Stand 29.12.2026, Commit 30d602a). Wo dort keine Liste liegt, gibt es hier keine Rotation.

| Klasse / Spec | Liste im Simulator | In DPS-Pilot |
| --- | --- | --- |
| Jäger: Nahkampf, Weave, Fernkampf | `apls/melee`, `default`, `normal_weave`, `clean_weave`, `turret` | gebaut, Nahkampf im Spiel gesehen |
| Krieger: Waffen, Furor, Furor Zweihand | `apls/arms`, `fury`, `fury_2h` | gebaut, simuliert |
| Krieger: Schutz | `apls/default` | gebaut, simuliert |
| Schurke | `apls/default` (eine Liste für alle Bäume) | gebaut, simuliert |
| Magier: Arkan, Feuer, Frost | `apls/arcane`, `arcaneFireFill`, `deepFire`, `ffb`, `frost` | gebaut, simuliert |
| Hexenmeister: Gebrechen, Dämonologie, Zerstörung | nur in den Builds: `aff_wrack`, `demo_fire_brand`, `demo_shadow_brand`, `destro` | gebaut, simuliert |
| Priester: Schatten | in `defaults.siml` | gebaut, simuliert |
| Priester: Pein (Smite) | keine Rotation, nur Wertegewichte | Lücke |
| Paladin: Vergeltung | `apls/default`, `holy_shock`, `uw_sor_sof` | gebaut, simuliert |
| Paladin: Schutz | `apls/default` | gebaut, simuliert |
| Druide: Katze, Bär | `apls/adaptive` je Form | gebaut, simuliert |
| Druide: Gleichgewicht | in `defaults.siml` | gebaut, simuliert |
| Schamane: Elementar, Verstärkung | in `defaults.siml` | gebaut, simuliert |
| Heiler aller Klassen | nur Heil-Listen oder nichts | nicht geplant |

Nicht übernommen wird, was der Simulator vor dem Kampf tut (Tränke, Aufspüren, Aspekte), Tränke und Runen im Kampf
und alles, was die Restdauer des Kampfes braucht: Die kennt im Spiel niemand.

### Was das Spiel im Kampf lesen lässt

Der Forever-Client verbirgt im Kampf viele Werte vor Addons. Die Spalten stammen aus Blizzards eigener
API-Beschreibung (Build 1.60.1); im Spiel bestätigt ist nur, was unten so genannt wird.

| Frage | Im Kampf | Wie DPS-Pilot damit umgeht |
| --- | --- | --- |
| Ist der Zauber benutzbar, reicht die Ressource | lesbar | direkt |
| Reichweite, Nahkampf- und Schussreichweite zum Ziel | lesbar | direkt |
| Eigene Zauber, eigene Schwünge und Schüsse | lesbar | Grundlage aller eigenen Uhren |
| Rang und Stufe des Ziels, Boss-Rahmen, Gegner im Kampf | lesbar | Lage und Gegnerzahl (über Namensplaketten) |
| Abklingzeiten als Zahl | verborgen (im Spiel gesehen) | „läuft oder läuft nicht“ ist lesbar und reicht für die Rotation; Restzeiten über eigene Uhren |
| Gemeinsame Abklingzeiten | verborgen | eigene Uhr je Gruppe |
| Buffs, Debuffs, DoTs, Stapel | verborgen | eigene Uhr ab dem Wirken; ein verfehlter Zauber zählt fälschlich als gesetzt |
| Debuffs anderer Spieler (Rüstung zerreißen, Feenfeuer) | verborgen | nur, was vor dem Kampf zu sehen war |
| Leben des Ziels, Restdauer des Kampfes | verborgen | Hinrichten und Ähnliches über „benutzbar“ |
| Mana, Wut, Energie als Zahl | verborgen (im Spiel gesehen: Mana beim Jäger; Wut und Energie gleich eingestuft) | nur „reicht für diesen Zauber oder nicht“; reicht es nicht, zeigt das Symbol den Zauber grau |
| Combopunkte | lesbar (laut Client nie verborgen) | direkt |
| Procs (Freizauber, Überwältigen, Finsternis) | verborgen | über „benutzbar“ oder das Aufleuchten der Taste, je Zauber zu prüfen |

Für die offenen Klassen heißt das: Listen mit festen Schwellen für Energie, Wut oder Combopunkte (Schurke, Katze,
Krieger) hängen daran, ob der Client diese Zahlen im Kampf herausgibt. Das zeigt der erste Test im Spiel.

## Stand der Prüfung

Simuliert (`python tests/run.py`, braucht `lupa`): 107 Kampfsituationen des Jägers in Deutsch und Englisch, darunter die
drei Cooldown-Einstellungen, die Erkennung der Lage, verborgene Werte und die Tasten. Dazu der Import mit acht Listen
aus dem Simulator und die acht Klassenmodule mit ihren 24 Listen, jede über 150 bis 200 zufällige Kampflagen ohne
Fehler. `tests/leveling.lua` spielt dazu jede Level-Rotation mit jeder Kombination gelernter Zauber und Talente durch.
Im Spiel gespielt wurden bisher der Jäger und, beim Leveln, der Schamane.

## Lizenz

DPS-Pilot steht unter der GPL-3.0 (`LICENSE`). Die Prioritäten folgen den Listen von WoWSims Forever (MIT); der
Lizenztext liegt in `ThirdParty/WoWSims-LICENSE.txt` und in jedem Klassenordner. Die Schrift Barlow steht unter der
SIL Open Font License (`DPSPilot/Media/Fonts/OFL-Barlow.txt`). Woher was stammt, steht in
[DATA_SOURCES.md](DATA_SOURCES.md).
