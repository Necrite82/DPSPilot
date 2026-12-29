"""Write the rotations of WoWSims Forever into the class modules that play them as they are.

python tools/build_lists.py <checkout of github.com/wowsims/forever>
"""
import json
import pathlib
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import siml  # noqa: E402

CLASSES = {
    "Warrior": [
        ("arms", "ui/specs/warrior/dps/apls/arms.apl.json"),
        ("fury", "ui/specs/warrior/dps/apls/fury.apl.json"),
        ("fury2h", "ui/specs/warrior/dps/apls/fury_2h.apl.json"),
        ("protection", "ui/specs/warrior/protection/apls/default.apl.json"),
    ],
    "Rogue": [("default", "ui/specs/rogue/dps/apls/default.apl.json")],
    "Mage": [
        ("arcane", "ui/specs/mage/dps/apls/arcane.apl.json"),
        ("arcaneFire", "ui/specs/mage/dps/apls/arcaneFireFill.apl.json"),
        ("fire", "ui/specs/mage/dps/apls/deepFire.apl.json"),
        ("frostfire", "ui/specs/mage/dps/apls/ffb.apl.json"),
        ("frost", "ui/specs/mage/dps/apls/frost.apl.json"),
    ],
    "Warlock": [
        ("affliction", "ui/specs/warlock/dps/builds/aff_wrack.build.json"),
        ("demoFire", "ui/specs/warlock/dps/builds/demo_fire_brand.build.json"),
        ("demoShadow", "ui/specs/warlock/dps/builds/demo_shadow_brand.build.json"),
        ("destruction", "ui/specs/warlock/dps/builds/destro.build.json"),
    ],
}
# The simulator keeps these four classes as SIML text: tools/siml.py reads them. (class in its name table, list, file)
TEXT = {
    "Paladin": ("paladin", [
        ("retribution", "ui/specs/paladin/retribution/apls/default.apl.siml"),
        ("holyShock", "ui/specs/paladin/retribution/apls/holy_shock.apl.siml"),
        ("sealTwist", "ui/specs/paladin/retribution/apls/uw_sor_sof.apl.siml"),
        ("protection", "ui/specs/paladin/protection/apls/default.apl.siml"),
    ]),
    "Druid": ("druid", [
        ("cat", "ui/specs/druid/feralcat/apls/adaptive.apl.siml"),
        ("bear", "ui/specs/druid/feralbear/apls/adaptive.apl.siml"),
        ("balance", "ui/specs/druid/balance/defaults.siml"),
    ]),
    "Priest": ("priest", [("shadow", "ui/specs/priest/dps/defaults.siml")]),
    "Shaman": ("shaman", [
        ("elemental", "ui/specs/shaman/elemental/defaults.siml"),
        ("enhancement", "ui/specs/shaman/enhancement/defaults.siml"),
    ]),
}
KEEP = ("priorityList", "groups", "valueVariables")


def find(node):
    if isinstance(node, dict):
        if "priorityList" in node:
            return node
        node = list(node.values())
    if isinstance(node, list):
        for value in node:
            found = find(value)
            if found:
                return found


def lua(node, depth=1):
    pad = "\t" * depth
    if isinstance(node, dict):
        parts = ['%s[%s] = %s,' % (pad, json.dumps(key), lua(value, depth + 1)) for key, value in node.items() if key != "uuid"]
        return "{\n" + "\n".join(parts) + "\n" + "\t" * (depth - 1) + "}" if parts else "{}"
    if isinstance(node, list):
        parts = [pad + lua(value, depth + 1) + "," for value in node]
        return "{\n" + "\n".join(parts) + "\n" + "\t" * (depth - 1) + "}" if parts else "{}"
    if isinstance(node, bool):
        return "true" if node else "false"
    if isinstance(node, (int, float)):
        return repr(node)
    return json.dumps(node, ensure_ascii=False)


def main(checkout):
    checkout = pathlib.Path(checkout)
    commit = subprocess.run(["git", "-C", str(checkout), "rev-parse", "--short", "HEAD"], capture_output=True, text=True).stdout.strip()
    root = pathlib.Path(__file__).resolve().parent.parent
    names = json.loads((checkout / "sim/siml/names.json").read_text(encoding="utf8"))
    rotations = {}
    for name, (player, lists) in TEXT.items():
        CLASSES[name] = lists
        for key, path in lists:
            rotations[path] = siml.read(str(checkout / path), names, player)
    for name, lists in CLASSES.items():
        out = ["-- Rotations of WoWSims Forever (MIT, see LICENSE-WoWSims.txt), commit %s, unchanged." % commit,
               "-- Written by tools/build_lists.py: do not edit by hand.", "local _, ns = ...", "ns.lists = {}"]
        for key, path in lists:
            rotation = rotations.get(path) or find(json.loads((checkout / path).read_text(encoding="utf8")))
            out.append("\n-- %s\nns.lists.%s = %s" % (path, key, lua({k: rotation[k] for k in KEEP if k in rotation})))
        folder = root / ("DPSPilot_" + name)
        folder.mkdir(exist_ok=True)
        (folder / "Lists.lua").write_text("\n".join(out) + "\n", encoding="utf8", newline="\n")
        (folder / "LICENSE-WoWSims.txt").write_text((checkout / "LICENSE").read_text(encoding="utf8"), encoding="utf8", newline="\n")
        print(name, len(lists), "lists")


main(sys.argv[1])
