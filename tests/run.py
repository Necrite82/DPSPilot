"""Run the simulated client: python tests/run.py (needs lupa)"""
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


def run(locale, player="HUNTER", others=None):
    lua = lua51.LuaRuntime(encoding="utf8")
    g = lua.globals()
    g.LOCALE, g.CLASS, g.OTHERS = locale, player, others
    g.ROOT, g.TESTS = here.parent.as_posix(), here.as_posix()
    lua.execute((here / "run.lua").read_text(encoding="utf8"))
    print("PASS", locale, player, others or "", g.RESULT)


for locale in ("enUS", "deDE"):
    run(locale)
run("enUS", "DEATHKNIGHT")
run("deDE", others="MaxDps WeavePilot")
imports()
for player in ("WARRIOR", "ROGUE", "MAGE", "WARLOCK", "PALADIN", "DRUID", "PRIEST", "SHAMAN"):
    classes(player)

# both languages must name the same texts
keys = []
for locale in ("enUS", "deDE"):
    lua = lua51.LuaRuntime(encoding="utf8")
    lua.execute("function GetLocale() return '%s' end" % locale)
    ns = lua.table()
    lua.eval("function(f, ns) assert(loadfile(f))('DPSPilot', ns) end")((here.parent / "DPSPilot/Locale.lua").as_posix(), ns)
    keys.append(set(ns.L.keys()))
assert keys[0] == keys[1], keys[0] ^ keys[1]
print("PASS locales", len(keys[0]))
