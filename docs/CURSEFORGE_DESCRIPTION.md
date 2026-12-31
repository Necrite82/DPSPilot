# DPS-Pilot

**The rotation helper made for WoW Forever.** DPS-Pilot shows your next spell, for all nine classes. Its priorities come from the Forever simulator, so Forever's new spells and talents are part of every rotation. And you decide what happens with your cooldowns: on a boss, on trash, while questing.

Deutsche Beschreibung weiter unten · [Discord](https://discord.gg/39QMDEuZAk) · [GitHub](https://github.com/Necrite82/DPSPilot)

Languages: English, German. Bugs and ideas: the [feedback form](https://forms.gle/Y7hq7YbWRnqmLHDs6) (no login needed), our Discord **Pilot Addons** or an [issue on GitHub](https://github.com/Necrite82/DPSPilot/issues).

**Still an early version.** The hunter has been played in the game, and the shaman while leveling. The other classes play the lists of the simulator and are new: if a suggestion looks wrong, `/dpp report` gives you a text for the [feedback form](https://forms.gle/Y7hq7YbWRnqmLHDs6).

## Features

### The next spell
- **Made for Forever:** Strider Kick, Arcane Wrath, Wrack and Forever's other new spells and talents are in the rotations from the start.
- **Real data:** the priorities come from the rotation lists of the WoWSims Forever simulator, not from old guides or guesswork.
- **All nine classes:** damage dealers and tanks. The addon picks the right list by your talents, weapons and form: Fury or Arms, cat or bear, melee hunter or ranged. A druid's list changes with the form, also in a fight.
- **Easy to follow:** an icon on screen with the spell to cast now, and a turquoise frame on its action button.
- **Out of mana, rage or energy?** The icon shows the next spell in grey instead of nothing.

### Cooldowns your way
For **boss**, **trash** and **questing/solo**, and for every cooldown on its own if you like:
- **In the rotation:** the cooldown is suggested like any other spell.
- **As a hint:** a small icon beside the suggestion and a gold frame on the button. You fire it when you want.
- **Hidden:** not shown at all.

Preset: boss in the rotation, trash hidden, solo as a hint. The addon tells a boss by the boss frames, the skull level or the boss rank of your target, trash by your group or the instance. A click on the plate under the icon changes it by hand, a key binding does too.

### A flight computer for settings
- `/dpp` opens a cockpit instrument: your cooldowns as a table of spells and situations, a preview of the icon, the spells of your rotation in their order.
- A knob sets the situation, lamps show which one applies right now.
- Markers round or square, to match your action bars. A minimap button, if you want one.

### Your own rotation
- **Import from the simulator:** set talents and rotation in WoWSims Forever, export as JSON, paste it in the game with `/dpp import`.
- **You see what was taken over** and what was left out or assumed, and you choose which spells count as cooldowns.

### Hunter extras
- Melee, melee weave and ranged, with traps, shared cooldowns and the number of enemies.
- One word tells the feet what to do when weaving: in, out, shoot, hit.

## Getting started
1. Log in and target an enemy. The icon appears below your character.
2. `/dpp` opens the settings. On the page Display, switch "Locked in place" off to move the icon.
3. Turn on enemy nameplates (V): the addon counts enemies by them.

## Commands
| Command | What it does |
|---|---|
| `/dpp` | Open or close the settings |
| `/dpp boss`, `trash`, `solo`, `auto` | Fix the situation, or let the addon decide again |
| `/dpp mode <name>` | Choose the rotation by hand |
| `/dpp import` | Paste a rotation from the simulator |
| `/dpp test` | Show what the game lets the addon read, and record your next fight |
| `/dpp report` | A text about that fight for the feedback form, with the link to it. No names in it. |
| `/dpp on`, `off`, `lock`, `unlock` | Switch the addon, lock or unlock the icon |

## Good to know
- In a fight the game hides a lot from addons: cooldown times, buffs and debuffs, the health of your target, your mana, rage and energy. DPS-Pilot keeps clocks of its own from what you cast. A spell that misses still counts as cast.
- Where a list of the simulator asks for something no addon can see (how long the fight still lasts, a buff someone else brings), DPS-Pilot uses a fixed stand-in. So it follows the simulator closely, not exactly.
- **Leveling:** below the level cap the eight classes with simulator lists play a rotation of their own that follows your talents: the filler fits your tree, talent spells come with their conditions, and spells that wait for a proc only show with it. So you get a next spell from level 1. At the cap your talents pick the simulator's list.
- **Trinkets with a use effect are experimental:** they show up as a row of their own on the page Cooldowns and stay off until you switch one on. We could not try this in the game ourselves, so a `/dpp report` after a few fights with one helps a lot. Potions are not suggested.
- **Help the lists get better:** DPS-Pilot counts for every fight what it suggested and what you cast. Numbers of spells only, no names, and nothing leaves the game by itself. `/dpp report` shows the count as one line of text for the feedback form. Switch it off on the page Display if you prefer.
- The addon never casts anything. It only shows.

## Data & license
Rotations from [WoWSims Forever](https://github.com/wowsims/forever) (MIT), details in [DATA_SOURCES](https://github.com/Necrite82/DPSPilot/blob/main/DATA_SOURCES.md). DPS-Pilot itself: GPL-3.0, source on [GitHub](https://github.com/Necrite82/DPSPilot).

## Pilot Addons
**[GearPilot Forever](https://www.curseforge.com/wow/addons/gearpilot-forever)** – better gear and the quests worth doing. **[CraftPilot](https://www.curseforge.com/wow/addons/craftpilot)** – professions at the lowest cost. **[LegacyPilot](https://www.curseforge.com/wow/addons/legacypilot)** – Legacy challenges, rewards and exploration map. **[HunterPilot](https://www.curseforge.com/wow/addons/hunterpilot)** and **[ShamanPilot](https://www.curseforge.com/wow/addons/shamanpilot)** – for hunters and shamans.

---

# Deutsch

**Die Rotationshilfe, die für WoW Forever gemacht ist.** DPS-Pilot zeigt dir den nächsten Zauber, für alle neun Klassen. Die Prioritäten stammen aus dem Forever-Simulator, Forevers neue Zauber und Talente gehören also zu jeder Rotation. Und du bestimmst, was mit deinen Cooldowns passiert: beim Boss, beim Trash, beim Questen.

**Noch eine frühe Fassung.** Der Jäger wurde im Spiel gespielt, der Schamane beim Leveln. Die anderen Klassen spielen die Listen des Simulators ab und sind neu: Sieht ein Vorschlag falsch aus, gibt dir `/dpp report` einen Text für das [Rückmelde-Formular](https://forms.gle/Y7hq7YbWRnqmLHDs6) (ohne Anmeldung). Fehler und Ideen nehmen wir auch im Discord **Pilot Addons** und auf GitHub entgegen.

## Funktionen

### Der nächste Zauber
- **Für Forever gemacht:** Streichertritt, Arkaner Zorn, Zermürben und Forevers andere neue Zauber und Talente sind von Anfang an in den Rotationen.
- **Echte Daten:** Die Prioritäten stammen aus den Rotationslisten des Simulators WoWSims Forever, nicht aus alten Guides oder aus dem Bauch.
- **Alle neun Klassen:** Schadensklassen und Tanks. Das Addon wählt die passende Liste nach deinen Talenten, Waffen und deiner Gestalt: Furor oder Waffen, Katze oder Bär, Nahkampf-Jäger oder Fernkampf. Beim Druiden wechselt die Liste mit der Gestalt, auch im Kampf.
- **Leicht zu folgen:** ein Symbol auf dem Bildschirm mit dem Zauber, der jetzt dran ist, und ein türkiser Rahmen auf seiner Aktionstaste.
- **Mana, Wut oder Energie leer?** Das Symbol zeigt den nächsten Zauber grau statt gar nichts.

### Cooldowns nach deinem Geschmack
Für **Boss**, **Trash** und **Questen/Solo**, auf Wunsch für jeden Cooldown einzeln:
- **In der Rotation:** Der Cooldown wird wie jeder andere Zauber vorgeschlagen.
- **Als Hinweis:** ein kleines Symbol neben dem Vorschlag und ein goldener Rahmen auf der Taste. Du zündest ihn, wann du willst.
- **Ausgeblendet:** Er wird gar nicht gezeigt.

Voreingestellt: Boss in der Rotation, Trash ausgeblendet, Solo als Hinweis. Einen Boss erkennt das Addon an den Boss-Rahmen, der Totenkopf-Stufe oder dem Boss-Rang deines Ziels, Trash an deiner Gruppe oder der Instanz. Ein Klick auf die Plakette unter dem Symbol stellt von Hand um, eine Taste ebenso.

### Ein Bordcomputer für die Einstellungen
- `/dpp` öffnet ein Cockpit-Instrument: deine Cooldowns als Tabelle aus Zaubern und Lagen, eine Vorschau des Symbols, die Zauber deiner Rotation in ihrer Reihenfolge.
- Ein Drehknopf stellt die Lage, Lampen zeigen, welche gerade gilt.
- Markierung rund oder eckig, passend zu deinen Leisten. Ein Knopf an der Minimap, wenn du einen willst.

### Deine eigene Rotation
- **Import aus dem Simulator:** in WoWSims Forever Talente und Rotation einstellen, als JSON exportieren, im Spiel mit `/dpp import` einfügen.
- **Du siehst, was übernommen wurde** und was ausgelassen oder angenommen wurde, und legst fest, welche Zauber als Cooldown gelten.

### Für Jäger
- Nahkampf, Melee-Weave und Fernkampf, mit Fallen, gemeinsamen Abklingzeiten und der Zahl der Gegner.
- Ein Wort sagt den Füßen beim Weaven, was zu tun ist: rein, raus, Schuss, Schlag.

## Loslegen
1. Einloggen und einen Gegner anwählen. Das Symbol erscheint unter deiner Figur.
2. `/dpp` öffnet die Einstellungen. Auf der Seite Anzeige „Fixiert“ ausschalten, um das Symbol zu verschieben.
3. Namensplaketten der Gegner einschalten (V): Darüber zählt das Addon die Gegner.

## Befehle
| Befehl | Wirkung |
|---|---|
| `/dpp` | Einstellungen öffnen oder schließen |
| `/dpp boss`, `trash`, `solo`, `auto` | Lage festlegen oder wieder dem Addon überlassen |
| `/dpp mode <Name>` | Rotation von Hand wählen |
| `/dpp import` | Eine Rotation aus dem Simulator einfügen |
| `/dpp test` | Zeigen, was das Spiel das Addon lesen lässt, und den nächsten Kampf aufzeichnen |
| `/dpp report` | Ein Text zu diesem Kampf fürs Rückmelde-Formular, mit dem Link dorthin. Ohne Namen. |
| `/dpp on`, `off`, `lock`, `unlock` | Addon schalten, Symbol fixieren oder lösen |

## Gut zu wissen
- Im Kampf verbirgt das Spiel vieles vor Addons: Abklingzeiten, Buffs und Debuffs, das Leben deines Ziels, dein Mana, deine Wut und Energie. DPS-Pilot führt eigene Uhren ab dem, was du wirkst. Ein verfehlter Zauber zählt trotzdem als gewirkt.
- Fragt eine Liste des Simulators nach etwas, das kein Addon sehen kann (wie lange der Kampf noch dauert, ein Buff eines anderen), setzt DPS-Pilot einen festen Ersatzwert ein. Es folgt dem Simulator also eng, nicht genau.
- **Leveln:** Unter der Höchststufe spielen die acht Klassen mit Simulator-Listen eine eigene Rotation, die sich nach deinen Talenten richtet: Der Füllzauber passt zu deinem Baum, Talent-Zauber kommen mit ihren Bedingungen dazu, und was auf einen Proc wartet, kommt nur mit Proc. So bekommst du ab Stufe 1 einen nächsten Zauber. Auf der Höchststufe wählen deine Talente die Liste des Simulators.
- **Schmuckstücke mit Benutzen-Effekt sind experimentell:** Sie erscheinen als eigene Zeile auf der Seite Cooldowns und bleiben aus, bis du eines anschaltest. Wir konnten das nicht selbst im Spiel testen, ein `/dpp report` nach ein paar Kämpfen damit hilft uns sehr. Tränke werden nicht vorgeschlagen.
- **Hilf, die Listen besser zu machen:** DPS-Pilot zählt bei jedem Kampf mit, was es vorgeschlagen und was du gewirkt hast. Nur Zaubernummern, keine Namen, und von selbst verlässt nichts das Spiel. `/dpp report` zeigt die Zählung als eine Textzeile fürs Rückmelde-Formular. Abschalten kannst du es auf der Seite Anzeige.
- Das Addon wirkt nie selbst etwas. Es zeigt nur an.

## Daten & Lizenz
Rotationen aus [WoWSims Forever](https://github.com/wowsims/forever) (MIT), Details in [DATA_SOURCES](https://github.com/Necrite82/DPSPilot/blob/main/DATA_SOURCES.md). DPS-Pilot selbst: GPL-3.0, Quelltext auf [GitHub](https://github.com/Necrite82/DPSPilot).

## Pilot-Addons
**[GearPilot Forever](https://www.curseforge.com/wow/addons/gearpilot-forever)** – bessere Ausrüstung und die Quests, die sich lohnen. **[CraftPilot](https://www.curseforge.com/wow/addons/craftpilot)** – Berufe zu den geringsten Kosten. **[LegacyPilot](https://www.curseforge.com/wow/addons/legacypilot)** – Legacy-Herausforderungen, Belohnungen und Erkundungskarte. **[HunterPilot](https://www.curseforge.com/wow/addons/hunterpilot)** und **[ShamanPilot](https://www.curseforge.com/wow/addons/shamanpilot)** – für Jäger und Schamanen.
