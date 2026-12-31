# DPS-Pilot 0.3.2

The rotations for leveling are rewritten for all eight classes that use the simulator's lists. Each one was checked against the simulator's source and now follows your talents.

- **Your tree decides:** the filler fits the tree with the most points, talent spells come in with their conditions, and Forever's own spells and talents are part of it.
- **Procs:** a spell that waits for a proc only shows with it. The addon sees a proc when it shortens the cast time or lights the button.
- **Rage and energy:** filler attacks such as Heroic Strike or Sinister Strike wait while a better spell above them only waits for rage or energy.
- **Shaman:** Lightning Bolt in melee only when it goes off without a cast time, so with a full Maelstrom Weapon. Totems come in the gaps, those of melee only for melee. Rage of the Farseer shows as a cooldown.
- **Paladin:** a Judgement leaves the seal standing in Forever, so one seal is kept up and judged on cooldown. Holy Strike, Holy Shock and Seal of Fury are in.
- **Druid:** spells of the caster are held back in cat and bear form, where the game would let them through and drop the form.
- **Missing cooldowns, also at the level cap:** what the simulator presses by itself stood in none of its lists. Rage of the Farseer, Nature's Swiftness, Arcane Power, Combustion and Power Infusion now show as cooldowns.
- **Mage at the level cap:** "Automatic" picked the Frostfire list for every mage from level 40, because every mage learns Frostfire Bolt. Now only with points in fire and frost.
- **`/dpp test`** also shows cast times, lit buttons, spells that are not usable right now and the talents that were read.

Measured in the game on a shaman: the cast time can be read in a fight and goes down with the stacks of Maelstrom Weapon. The other classes' leveling rotations ran in the simulated client only, each with every combination of learned spells and talents. If a suggestion looks wrong, `/dpp report` gives you a text for the feedback form.

`/reload` is enough for this update if you already run 0.3.0 or 0.3.1.

Deutsch: Die Level-Rotationen der acht Klassen mit Simulator-Listen sind neu geschrieben, gegen den Quelltext des Simulators abgeglichen und richten sich nach deinen Talenten. Der Füllzauber folgt dem Baum mit den meisten Punkten, Talent-Zauber kommen mit ihren Bedingungen dazu, Forevers eigene Zauber und Talente sind dabei. Was auf einen Proc wartet, kommt nur mit Proc; sichtbar ist er, wenn er die Zauberzeit verkürzt oder die Taste aufleuchten lässt. Füllangriffe wie Heldenhafter Stoß oder Finsterer Stoß warten, solange ein besserer Zauber nur auf Wut oder Energie wartet. Schamane: Blitzschlag im Nahkampf nur ohne Zauberzeit, also mit voller Waffe des Mahlstroms; Totems in den Lücken, die des Nahkampfs nur im Nahkampf; Zorn des Scharfsehers als Cooldown. Paladin: Ein Richturteil verbraucht das Siegel nicht, also ein Siegel halten und richten; Heiliger Stoß, Heiliger Schock und Siegel des Furors sind dabei. Druide: Zauber werden in Katzen- und Bärengestalt zurückgehalten, sonst beendet das Spiel die Gestalt. Auch auf der Höchststufe: Cooldowns, die der Simulator von selbst drückt, standen in keiner Liste und erscheinen jetzt (Zorn des Scharfsehers, Schnelligkeit der Natur, Arkane Macht, Verbrennung, Seele der Macht); und „Automatisch“ wählt die Frostfeuer-Liste des Magiers nur noch mit Punkten in Feuer und Frost. `/dpp test` zeigt zusätzlich Zauberzeiten, leuchtende Tasten, nicht nutzbare Zauber und die gelesenen Talente. Im Spiel gemessen am Schamanen: Die Zauberzeit ist im Kampf lesbar und sinkt mit den Stapeln der Waffe des Mahlstroms. Die Level-Rotationen der anderen Klassen liefen nur im simulierten Client. Wer schon 0.3.0 oder 0.3.1 hat, braucht nur `/reload`.
