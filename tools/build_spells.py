"""Write what the simulator knows about each class's spells for the tests: ids, ranks and the level they are learned at.

python tools/build_spells.py <checkout of github.com/wowsims/forever>

The leveling rotations are written by hand; tests/leveling.lua checks every spell they name against this file.
"""
import json
import pathlib
import re
import sys

CLASSES = ("warrior", "rogue", "mage", "warlock", "paladin", "druid", "priest", "shaman", "hunter")
RACIALS = {20572: "Blood Fury", 20554: "Berserking"}


def store(sim):
    """id -> (name, level learned, seconds of cooldown) of every spell in the simulator's store"""
    text = (sim / "sim/core/spelldata/spells_auto_gen.go").read_text(encoding="utf8")
    spells = {}
    for line in text.splitlines():
        found = re.match(r'\s*\{ID: (\d+), Name: "((?:[^"\\]|\\.)*)"', line)
        if found:
            level = re.search(r"\bSpellLevel: (\d+)", line)
            cooling = max([int(number) for number in re.findall(r"\b(?:Category)?CooldownMs: (\d+)", line)] or [0])
            spells[int(found.group(1))] = (found.group(2).replace('\\"', '"'), int(level.group(1)) if level else 0, cooling // 1000)
    return spells


def ladders(sim, name):
    text = (sim / "sim" / name / "spell_data_auto_gen.go").read_text(encoding="utf8")
    for found in re.finditer(r"^\s*(\w+):\s*spelldata\.(Ranked|Talent)\(([^)]*)\)", text, re.M):
        yield found.group(1), found.group(2), [int(number) for number in re.findall(r"\d+", found.group(3))]


def main():
    sim = pathlib.Path(sys.argv[1])
    spells, out = store(sim), {}
    for name in CLASSES:
        ranked, talents = {}, {}
        for _, kind, ids in ladders(sim, name):
            if kind == "Talent":
                talents[str(ids[0])] = spells[ids[0]][0]
            else:
                # every rank answers to the name; the level is the one of the first rank
                for spell in ids:
                    ranked[str(spell)] = [spells[ids[0]][0], spells[ids[0]][1], ids[0], spells[spell][2]]
        for spell, title in RACIALS.items():
            ranked[str(spell)] = [title, 1, spell, 120]
        out[name.upper()] = {"spells": ranked, "talents": talents}
    target = pathlib.Path(__file__).resolve().parent.parent / "tests" / "data" / "spells.json"
    target.parent.mkdir(exist_ok=True)
    target.write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":"), sort_keys=True) + "\n", encoding="utf8", newline="\n")
    print(f"{target.name}: " + ", ".join(f"{name} {len(data['spells'])}+{len(data['talents'])}" for name, data in out.items()))


if __name__ == "__main__":
    main()
