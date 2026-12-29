# DPS-Pilot

**Shows the next spell of your rotation, and lets you decide what happens with your cooldowns: on a boss, on trash, while questing.** For all nine classes in WoW Forever. Needs no other addon.

Deutsche Beschreibung weiter unten · [Discord](https://discord.gg/DpsBkHtQS) · [GitHub](https://github.com/Necrite82/DPSPilot)

Languages: English, German. Bugs and ideas: our Discord **Pilot Addons** or an [issue on GitHub](https://github.com/Necrite82/DPSPilot/issues).

**Version 0.1 is a first release.** The hunter has been played in the game. The other eight classes play the lists of the simulator and are new: if a suggestion looks wrong, `/dpp report` gives you a text to send us.

## Features

### The next spell
- **An icon on screen** with the spell to cast now, and a turquoise frame on its action button.
- **From the simulator:** the priorities come from the rotation lists of WoWSims Forever, not from guesswork.
- **Picked by your talents:** Fury or Arms, cat or bear, melee hunter or ranged. A druid's list changes with the form, also in a fight.
- **Out of mana, rage or energy?** The icon shows the next spell in grey instead of nothing.

### Cooldowns your way
One setting each for **boss**, **trash** and **questing/solo**:
- **In the rotation:** the cooldown is suggested like any other spell.
- **As a hint:** a small icon beside the suggestion and a gold frame on the button. You fire it when you want.
- **Hidden:** not shown at all.

Preset: boss in the rotation, trash hidden, solo as a hint. The addon tells a boss by the boss frames, the skull level or the boss rank of your target, trash by your group or the instance. One click on the word under the icon changes it by hand, a key binding does too.

### Your own rotation
- **Import from the simulator:** set talents and rotation in WoWSims Forever, export as JSON, paste it in the game with `/dpp import`.
- **You see what was taken over** and what was left out or assumed, and you choose which spells count as cooldowns.

### Hunter extras
- Melee, melee weave and ranged, with traps, shared cooldowns and the number of enemies.
- One word tells the feet what to do when weaving: in, out, shoot, hit.

## Getting started
1. Log in and target an enemy. The icon appears below your character.
2. `/dpp` opens the settings. Unlock the icon there to move it.
3. Turn on enemy nameplates (V): the addon counts enemies by them.

## Commands
| Command | What it does |
|---|---|
| `/dpp` | Open or close the settings |
| `/dpp boss`, `trash`, `solo`, `auto` | Fix the situation, or let the addon decide again |
| `/dpp mode <name>` | Choose the rotation by hand |
| `/dpp import` | Paste a rotation from the simulator |
| `/dpp test` | Show what the game lets the addon read, and record your next fight |
| `/dpp report` | A text about that fight to copy into your feedback. No names in it. |
| `/dpp on`, `off`, `lock`, `unlock` | Switch the addon, lock or unlock the icon |

## Good to know
- In a fight the game hides a lot from addons: cooldown times, buffs and debuffs, the health of your target, your mana, rage and energy. DPS-Pilot keeps clocks of its own from what you cast. A spell that misses still counts as cast.
- Where a list of the simulator asks for something no addon can see (how long the fight still lasts, a buff someone else brings), DPS-Pilot uses a fixed stand-in. So it follows the simulator closely, not exactly.
- Trinkets and potions are not suggested.
- If MaxDps is loaded too, DPS-Pilot offers to switch it off for this character. Two addons lighting the same buttons help nobody.
- The addon never casts anything. It only shows.

## Data & license
Rotations from [WoWSims Forever](https://github.com/wowsims/forever) (MIT), details in [DATA_SOURCES](https://github.com/Necrite82/DPSPilot/blob/main/DATA_SOURCES.md). DPS-Pilot itself: GPL-3.0, source on [GitHub](https://github.com/Necrite82/DPSPilot).

## Pilot Addons
**[GearPilot Forever](https://www.curseforge.com/wow/addons/gearpilot-forever)** – better gear and the quests worth doing. **[CraftPilot](https://www.curseforge.com/wow/addons/craftpilot)** – professions at the lowest cost. **[LegacyPilot](https://www.curseforge.com/wow/addons/legacypilot)** – Legacy challenges, rewards and exploration map. **[HunterPilot](https://www.curseforge.com/wow/addons/hunterpilot)** and **[ShamanPilot](https://www.curseforge.com/wow/addons/shamanpilot)** – for hunters and shamans.

---

# Deutsch

**Zeigt den nächsten Zauber deiner Rotation, und du bestimmst, was mit deinen Cooldowns passiert: beim Boss, beim Trash, beim Questen.** Für alle neun Klassen in WoW Forever. Braucht kein anderes Addon.

**Version 0.1 ist eine erste Fassung.** Der Jäger wurde im Spiel gespielt. Die anderen acht Klassen spielen die Listen des Simulators ab und sind neu: Sieht ein Vorschlag falsch aus, gibt dir `/dpp report` einen Text, den du uns schicken kannst.

## Funktionen

### Der nächste Zauber
- **Ein Symbol auf dem Bildschirm** mit dem Zauber, der jetzt dran ist, und ein türkiser Rahmen auf seiner Aktionstaste.
- **Aus dem Simulator:** Die Prioritäten stammen aus den Rotationslisten von WoWSims Forever, nicht aus dem Bauch.
- **Nach deinen Talenten gewählt:** Furor oder Waffen, Katze oder Bär, Nahkampf-Jäger oder Fernkampf. Beim Druiden wechselt die Liste mit der Gestalt, auch im Kampf.
- **Mana, Wut oder Energie leer?** Das Symbol zeigt den nächsten Zauber grau statt gar nichts.

### Cooldowns nach deinem Geschmack
Je eine Einstellung für **Boss**, **Trash** und **Questen/Solo**:
- **In der Rotation:** Der Cooldown wird wie jeder andere Zauber vorgeschlagen.
- **Als Hinweis:** ein kleines Symbol neben dem Vorschlag und ein goldener Rahmen auf der Taste. Du zündest ihn, wann du willst.
- **Ausgeblendet:** Er wird gar nicht gezeigt.

Voreingestellt: Boss in der Rotation, Trash ausgeblendet, Solo als Hinweis. Einen Boss erkennt das Addon an den Boss-Rahmen, der Totenkopf-Stufe oder dem Boss-Rang deines Ziels, Trash an deiner Gruppe oder der Instanz. Ein Klick auf das Wort unter dem Symbol stellt von Hand um, eine Taste ebenso.

### Deine eigene Rotation
- **Import aus dem Simulator:** in WoWSims Forever Talente und Rotation einstellen, als JSON exportieren, im Spiel mit `/dpp import` einfügen.
- **Du siehst, was übernommen wurde** und was ausgelassen oder angenommen wurde, und legst fest, welche Zauber als Cooldown gelten.

### Für Jäger
- Nahkampf, Melee-Weave und Fernkampf, mit Fallen, gemeinsamen Abklingzeiten und der Zahl der Gegner.
- Ein Wort sagt den Füßen beim Weaven, was zu tun ist: rein, raus, Schuss, Schlag.

## Loslegen
1. Einloggen und einen Gegner anwählen. Das Symbol erscheint unter deiner Figur.
2. `/dpp` öffnet die Einstellungen. Dort lässt sich das Symbol lösen und verschieben.
3. Namensplaketten der Gegner einschalten (V): Darüber zählt das Addon die Gegner.

## Befehle
| Befehl | Wirkung |
|---|---|
| `/dpp` | Einstellungen öffnen oder schließen |
| `/dpp boss`, `trash`, `solo`, `auto` | Lage festlegen oder wieder dem Addon überlassen |
| `/dpp mode <Name>` | Rotation von Hand wählen |
| `/dpp import` | Eine Rotation aus dem Simulator einfügen |
| `/dpp test` | Zeigen, was das Spiel das Addon lesen lässt, und den nächsten Kampf aufzeichnen |
| `/dpp report` | Ein Text zu diesem Kampf zum Kopieren für deine Rückmeldung. Ohne Namen. |
| `/dpp on`, `off`, `lock`, `unlock` | Addon schalten, Symbol fixieren oder lösen |

## Gut zu wissen
- Im Kampf verbirgt das Spiel vieles vor Addons: Abklingzeiten, Buffs und Debuffs, das Leben deines Ziels, dein Mana, deine Wut und Energie. DPS-Pilot führt eigene Uhren ab dem, was du wirkst. Ein verfehlter Zauber zählt trotzdem als gewirkt.
- Fragt eine Liste des Simulators nach etwas, das kein Addon sehen kann (wie lange der Kampf noch dauert, ein Buff eines anderen), setzt DPS-Pilot einen festen Ersatzwert ein. Es folgt dem Simulator also eng, nicht genau.
- Schmuckstücke und Tränke werden nicht vorgeschlagen.
- Ist MaxDps ebenfalls geladen, bietet DPS-Pilot an, es für diesen Charakter auszuschalten. Zwei Addons, die dieselben Tasten aufleuchten lassen, helfen niemandem.
- Das Addon wirkt nie selbst etwas. Es zeigt nur an.

## Daten & Lizenz
Rotationen aus [WoWSims Forever](https://github.com/wowsims/forever) (MIT), Details in [DATA_SOURCES](https://github.com/Necrite82/DPSPilot/blob/main/DATA_SOURCES.md). DPS-Pilot selbst: GPL-3.0, Quelltext auf [GitHub](https://github.com/Necrite82/DPSPilot).

## Pilot-Addons
**[GearPilot Forever](https://www.curseforge.com/wow/addons/gearpilot-forever)** – bessere Ausrüstung und die Quests, die sich lohnen. **[CraftPilot](https://www.curseforge.com/wow/addons/craftpilot)** – Berufe zu den geringsten Kosten. **[LegacyPilot](https://www.curseforge.com/wow/addons/legacypilot)** – Legacy-Herausforderungen, Belohnungen und Erkundungskarte. **[HunterPilot](https://www.curseforge.com/wow/addons/hunterpilot)** und **[ShamanPilot](https://www.curseforge.com/wow/addons/shamanpilot)** – für Jäger und Schamanen.
