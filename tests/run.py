"""Run the simulated client: python tests/run.py (needs lupa)"""
import json
import pathlib
import sys

here = pathlib.Path(__file__).resolve().parent
tools = here.parent.parent / "tools" / "luachk"
if tools.exists():
    sys.path.insert(0, str(tools))
from lupa import lua51


def imports():
    lua = lua51.LuaRuntime(encoding="utf8")
    g = lua.globals()
    g.LOCALE, g.CLASS, g.ANYSPELL = "deDE", "DEATHKNIGHT", True
    g.ROOT, g.TESTS = here.parent.as_posix(), here.as_posix()
    files = lua.table()
    for path in sorted((here / "fixtures").glob("*.json")):
        files[path.name.split(".")[0]] = path.read_text(encoding="utf8")
    g.FILES = files
    lua.execute((here / "import.lua").read_text(encoding="utf8"))
    print("PASS import", g.RESULT)


def classes(player):
    lua = lua51.LuaRuntime(encoding="utf8")
    g = lua.globals()
    g.LOCALE, g.CLASS, g.ANYSPELL = "deDE", player, True
    g.ROOT, g.TESTS = here.parent.as_posix(), here.as_posix()
    lua.execute((here / "classes.lua").read_text(encoding="utf8"))
    print("PASS", player, g.RESULT)


def leveling(player, sample=None):
    """Every set of spells and talents against the list for the way up; `python tests/run.py walk` prints what came up."""
    lua = lua51.LuaRuntime(encoding="utf8")
    g = lua.globals()
    g.LOCALE, g.CLASS, g.ANYSPELL, g.SAMPLE = "enUS", player, True, sample
    g.ROOT, g.TESTS = here.parent.as_posix(), here.as_posix()
    data = json.loads((here / "data" / "spells.json").read_text(encoding="utf8"))[player]
    valid = lua.table()
    for spell, (name, level, _first, cooling) in data["spells"].items():
        valid[int(spell)] = lua.table(name=name, level=level, talent=False, cooling=cooling)
    for spell, name in data["talents"].items():
        valid[int(spell)] = lua.table(name=name, level=10, talent=True)
    g.VALID = valid
    lua.execute((here / "leveling.lua").read_text(encoding="utf8"))
    print("PASS", player, g.RESULT)
    return g.REPORT


def run(locale, player="HUNTER", others=None):
    lua = lua51.LuaRuntime(encoding="utf8")
    g = lua.globals()
    g.LOCALE, g.CLASS, g.OTHERS = locale, player, others
    g.ROOT, g.TESTS = here.parent.as_posix(), here.as_posix()
    lua.execute((here / "run.lua").read_text(encoding="utf8"))
    print("PASS", locale, player, others or "", g.RESULT)
    return g.DATA


def reports(line):
    """What the game hands out must come apart again here, plain and packed in each of the three wrappers."""
    import base64
    import json
    import zlib
    sys.path.insert(0, str(here.parent / "tools"))
    import read_reports
    plain = list(read_reports.found("some answer\n" + line + "\nmore text"))
    assert len(plain) == 1 and plain[0]["class"] == "HUNTER" and plain[0]["fights"] == 2, plain
    text = json.dumps(plain[0]).encode()
    for wrapper in (15, -15, 31):
        packer = zlib.compressobj(9, zlib.DEFLATED, wrapper)
        packed = "DPSP1:" + base64.b64encode(packer.compress(text) + packer.flush()).decode()
        assert list(read_reports.found("x " + packed + " y")) == plain, wrapper
    later = dict(plain[0], till=plain[0]["till"] + 60)
    assert read_reports.newest(plain + [later]) == [later], "the same fights sent twice count once"
    groups = read_reports.gather(plain)
    group = groups["HUNTER", "HUNTER:turret"]
    assert group["fights"] == 2 and group["swaps"]["3044>19434"] == 1 and group["names"]["3044"] == "Arcane Shot", group
    read_reports.show(groups)
    print("PASS reports")


LISTS = ("WARRIOR", "ROGUE", "MAGE", "WARLOCK", "PALADIN", "DRUID", "PRIEST", "SHAMAN")
if sys.argv[1:2] == ["walk"]:
    for player in [name.upper() for name in sys.argv[2:]] or LISTS:
        print(leveling(player, 6000))
    sys.exit()

for locale in ("enUS", "deDE"):
    line = run(locale)
reports(line)
run("enUS", "DEATHKNIGHT")
run("deDE", others="MaxDps WeavePilot")
imports()
for player in LISTS:
    classes(player)
for player in LISTS:
    leveling(player)

# both languages must name the same texts
keys = []
LISTS = ("WARRIOR", "ROGUE", "MAGE", "WARLOCK", "PALADIN", "DRUID", "PRIEST", "SHAMAN")
if sys.argv[1:2] == ["walk"]:
    for player in [name.upper() for name in sys.argv[2:]] or LISTS:
        print(leveling(player, 6000))
    sys.exit()

for locale in ("enUS", "deDE"):
    lua = lua51.LuaRuntime(encoding="utf8")
    lua.execute("function GetLocale() return '%s' end" % locale)
    ns = lua.table()
    lua.eval("function(f, ns) assert(loadfile(f))('DPSPilot', ns) end")((here.parent / "DPSPilot/Locale.lua").as_posix(), ns)
    keys.append(set(ns.L.keys()))
assert keys[0] == keys[1], keys[0] ^ keys[1]
print("PASS locales", len(keys[0]))
