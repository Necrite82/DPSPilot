-- Rotations exported from the simulator, read in and played against tests/client.lua.
assert(loadfile(TESTS .. "/client.lua"))()
Reset()
local DP = {}
for line in io.lines(ROOT .. "/DPSPilot/DPSPilot.toc") do
    local file = line:match("^(%S+%.lua)%s*$")
    if file then assert(loadfile(ROOT .. "/DPSPilot/" .. file))("DPSPilot", DP) end
end
local core = frames[#frames]
local function Event(e, ...) core.scripts.OnEvent(core, e, ...) end
local function Cast(id) Event("UNIT_SPELLCAST_SUCCEEDED", "player", "x", id) end
local function Fight() now = now + 100; Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED") end
Event("ADDON_LOADED", "DPSPilot"); Event("PLAYER_LOGIN")
assert(DP.module == nil)

local count, plates = 0, {}
local function S(id) return "Spell " .. id end
local function Next(what, world_, id, hints)
    Reset(world_)
    DP.ForgetSpells()
    for unit in pairs(plates) do Event("NAME_PLATE_UNIT_REMOVED", unit) end
    plates = {}
    for unit in pairs(world.units) do plates[unit] = true; Event("NAME_PLATE_UNIT_ADDED", unit) end
    local main, list = DP.Decide()
    assert(main == (id and S(id) or nil), what .. ": got " .. tostring(main))
    if hints then assert(table.concat(list, ",") == hints, what .. ": hints " .. table.concat(list, ",")) end
    DP.Refresh()
    count = count + 1
end

-- JSON
local data = DP.Json('{"a":[1,-2.5,true,false,null,"x\\"y\\n"],"b":{"c":{}},"d":"\\u0041"}')
assert(data.a[1] == 1 and data.a[2] == -2.5 and data.a[3] == true and data.a[4] == false and data.a[6] == 'x"y\n' and data.d == "A")
assert(DP.Json("{") == nil and DP.Json('{"a" 1}') == nil and DP.Json("") == nil)

-- what cannot be taken over says why
assert(DP.Import("", FILES.frost) == "importName")
assert(DP.Import("x", "not json at all") == "importNoJson")
assert(DP.Import("x", '{"a":{"b":[1,2]}}') == "importNoList")
assert(DP.Import("x", '{"priorityList":[{"action":{"castSpell":{"spellId":{"itemId":5}}}}]}') == "importEmpty")
assert(next(DP.db.custom) == nil and DP.module == nil)
-- broken lists: a variable that asks for itself, a group inside itself, steps without a name
local function Spell(id, when) return { action = { castSpell = { spellId = { spellId = id } }, condition = when } } end
DP.db.custom.Bad = { marks = {}, apl = {
    valueVariables = { { name = "A", value = { variableRef = { name = "B" } } }, { name = "B", value = { variableRef = { name = "A" } } },
        { name = "C", value = { variableRef = { name = "C" } } } },
    groups = { { name = "G", actions = { Spell(7), { action = { groupReference = { groupName = "G" } } }, { action = { groupReference = { groupName = "G" } } } } } },
    priorityList = { { action = { resetSequence = {} } }, { action = { sequence = { actions = { { castSpell = { spellId = { spellId = 8 } } } } } } },
        Spell(5, { variableRef = { name = "A" } }), Spell(6, { variableRef = { name = "C" } }), { action = { groupReference = { groupName = "G" } } } },
} }
DP.UseCustom("Bad")
assert(DP.module and #DP.module.rows == 5, "broken list still ends: " .. #DP.module.rows)
Reset(); assert(DP.Decide() == "Spell 8")
Reset({ cooling = { [8] = true } }); assert(DP.Decide() == "Spell 7", "loops answer no")
DP.RemoveCustom("Bad")

-- frost mage; 400669 is a proc, not a spell of the player
local function S(id) return "Spell " .. id end
world.known[S(400669)] = false
assert(DP.Import("Frost", FILES.frost) == nil)
local frost = DP.module
assert(frost.custom and DP.db.mode == "custom:Frost" and #frost.rows >= 12, "frost is in use")
assert(frost.notes.effects and not frost.notes.fight, "notes say what was assumed")
Fight()
Next("frost: barrier first", {}, 13033)
Next("frost: frostbolt", { cooling = { [13033] = true } }, 10181)
Next("frost: no mana", { mana = 3 }, 1259705)
Next("frost: evocation", { mana = 3, cooling = { [1259705] = true } }, 12051)
local three = { a = {}, b = {}, c = {} }
Next("frost: three targets", { units = three, aurasHidden = true }, 13033)
Cast(13033)
Next("frost: barrier is up by our own clock", { units = three, aurasHidden = true }, 10187)
Next("frost: one target again", { aurasHidden = true, cooling = { [13033] = true } }, 10181)

-- arcane: a chain of two spells
assert(DP.Import("Arcane", FILES.arcane) == nil)
Fight()
Next("arcane: chain starts", {}, 12043, "")
Cast(12043)
Next("arcane: chain goes on", { cooling = { [12043] = true } }, 1326082)
Cast(1326082); now = now + 5
Next("arcane: filler", { cooling = { [12043] = true, [1326082] = true } }, 10199)

-- warrior: stances come from the stance bar, the execute phase from the health while it shows
assert(DP.Import("Fury", FILES.fury) == nil)
local fury = DP.module
assert(fury.notes.health and fury.notes.fight and fury.skipped.items, "fury: notes and left out")
Fight()
local stances = { 2457, 71, 2458 }
-- five Sunder Armor on the target; trinkets, racials and the big cooldowns are away
local function Warrior(extra, ...)
    local w = { forms = stances, form = 3, rage = 60, auras = { [S(11597)] = 20 }, stacks = { [S(11597)] = 5 },
        cooling = { [29602] = true, [1259813] = true, [1259799] = true, [12328] = true, [1719] = true } }
    for key, value in pairs(extra or {}) do w[key] = value end
    for _, id in ipairs({ ... }) do w.cooling[id] = true end
    return w
end
Next("fury: sunder armor first", Warrior({ auras = {} }), 11597)
Next("fury: bloodthirst in berserker stance", Warrior({}, 1680), 23894)
Next("fury: execute at low health", Warrior({ health = 10 }, 1680), 20662)
Next("fury: whirlwind first on two", Warrior({ units = { a = {}, b = {} } }, 12723), 1680)

-- every list plays through many states without an error
local lists = { "frost", "arcane", "fury", "arms", "warrior_protection", "rogue", "warlock_destro", "warlock_aff_wrack" }
local seed = 7
local function Random(n) seed = (seed * 1103515245 + 12345) % 2147483648; return seed % n end
for _, file in ipairs(lists) do
    assert(DP.Import(file, FILES[file]) == nil, file)
    local rotation, seen = DP.module, {}
    assert(#rotation.rows > 5 and #rotation.order > 3, file .. ": rows")
    for round = 1, 150 do
        local cooling = {}
        for _, key in ipairs(rotation.order) do
            if Random(3) == 0 then cooling[rotation.spells[key]] = true end
        end
        if round % 10 == 1 then Fight() end
        Reset({ cooling = cooling, rage = Random(101), energy = Random(101), mana = Random(101), combo = Random(6),
            hide = Random(5) == 0, aurasHidden = Random(2) == 0, health = Random(2) == 0 and Random(101) or nil,
            forms = stances, form = Random(4), melee = Random(2) == 0, chased = Random(2) == 0 })
        DP.ForgetSpells()
        local main = DP.Decide()
        DP.Refresh()
        if main then
            seen[main] = true
            if Random(2) == 0 then Cast(rotation.spells[main]) end
        end
        now = now + Random(4)
    end
    local different = 0
    for _ in pairs(seen) do different = different + 1 end
    assert(different >= 3, file .. ": only " .. different .. " different spells suggested")
    count = count + 1
end
assert(DP.module.skipped.moves, "warlock: target changes are left out and counted")

-- a named sequence and its reset; cooldown marks
local function Cast_(id, when) return { action = { castSpell = { spellId = { spellId = id } }, condition = when } } end
local own = { priorityList = {
    { action = { resetSequence = { sequenceName = "AAB" }, condition = { sequenceIsComplete = { sequenceName = "AAB" } } } },
    { action = { sequence = { name = "AAB", actions = { { castSpell = { spellId = { spellId = 11 } } }, { castSpell = { spellId = { spellId = 11 } } }, { castSpell = { spellId = { spellId = 22 } } } } } } },
    Cast_(33), Cast_(44, { cmp = { op = "OpGe", lhs = { currentComboPoints = {} }, rhs = { const = { val = "5" } } } }), Cast_(55),
} }
DP.db.custom.Own = { apl = own, marks = {} }
DP.UseCustom("Own")
Fight()
for _, id in ipairs({ 11, 11, 22, 11 }) do
    Next("sequence", {}, id)
    Cast(id)
end
Next("sequence waits for its spell", { cooling = { [11] = true } }, 33)
Next("solo: nothing marked", { cooling = { [11] = true, [22] = true } }, 33, "")
DP.MarkCooldown(DP.module, S(33), true)
assert(DP.db.custom.Own.marks[33] == true, "marks are kept by spell number")
Next("solo: marked spell is a hint", { cooling = { [11] = true, [22] = true } }, 55, S(33))
Next("boss: marked spell in the rotation", { cooling = { [11] = true, [22] = true }, rank = "worldboss" }, 33, "")
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED")
Next("trash: marked spell hidden", { cooling = { [11] = true, [22] = true }, members = 3 }, 55, "")
Next("combo points", { cooling = { [11] = true, [22] = true, [33] = true }, combo = 5 }, 44)
Next("a long cooldown counts as one by itself", { cooling = { [11] = true, [22] = true, [33] = true }, length = { [S(55)] = 120 } }, nil, S(55))
Next("hidden combo points count as none", { cooling = { [11] = true, [22] = true, [33] = true }, combo = 5, hide = true }, 55)

-- a real export names the element of a totem and the DoT for several targets
DP.db.custom.Totems = { marks = {}, apl = { priorityList = {
    { action = { castSpell = { spellId = { spellId = 77 } }, condition = { cmp = { op = "OpLe",
        lhs = { totemRemainingTime = { totemType = "Air" } }, rhs = { const = { val = "2s" } } } } } },
    { action = { multidot = { spellId = { spellId = 88 }, maxDots = 3 } } },
    Cast_(99),
} } }
DP.UseCustom("Totems"); DP.KnownTotem(S(77))
Fight()
Next("air totem missing", { aurasHidden = true }, 77); Cast(77); Event("PLAYER_TOTEM_UPDATE", 4)
Next("air totem stands: the DoT", { aurasHidden = true }, 88); Cast(88)
Next("DoT runs: the filler", { aurasHidden = true }, 99)
now = now + 3; Event("PLAYER_TOTEM_UPDATE", 4)
Next("air totem gone", { aurasHidden = true }, 77)

-- the windows
DP.Options(3); assert(DPSPilotMenu.shown)
SlashCmdList.DPSPILOT("import")
local window = DPSPilotImport
assert(window.shown)
assert(window.site.text:find("wowsims.com/forever", 1, true), "the simulator's address is there to copy")
window.take.scripts.OnClick(window.take); assert(window.shown and window.status.text ~= "", "no name: says so and stays open")
window.name:SetText("Pasted"); window.text:SetText(FILES.frost)
window.take.scripts.OnClick(window.take)
assert(not window.shown and DP.db.mode == "custom:Pasted" and DP.module.name == "Pasted", "pasted rotation is in use")
-- the screen lists its spells: a click says whether one counts as a cooldown
local function Press(text, fits)
    for _, f in ipairs(frames) do
        local owner = f.parent
        if f.text == text and owner and owner.scripts.OnClick and owner:IsVisible() and (not fits or fits(owner)) then
            return owner.scripts.OnClick(owner, "LeftButton")
        end
    end
    error("no part reads " .. text)
end
local first = DP.module.order[1]
local was = DP.module.cooldowns[first]
local function Click(text, button)
    for _, f in ipairs(frames) do
        local owner = f.parent
        if f.text == text and owner and owner.scripts.OnClick and owner:IsVisible() then return owner.scripts.OnClick(owner, button) end
    end
    error("no part reads " .. text)
end
Click(first, "RightButton"); assert(DP.module.cooldowns[first] == not was, "right click: marked the other way")
Click(first, "RightButton"); assert(DP.module.cooldowns[first] == was)
Click(first, "LeftButton"); assert(DP.Off(first), "left click: out of the rotation")
Click(first, "LeftButton"); assert(not DP.Off(first))
-- logging in again finds it
DP.module = nil; Event("PLAYER_LOGIN"); assert(DP.module and DP.module.name == "Pasted")
assert(DP.db.profiles["custom:Pasted"], "the imported rotation has settings of its own")
Press("X", function(drop) return rawget(drop.parent, "entry").own == "Pasted" end)
assert(DP.db.profiles["custom:Pasted"] == nil, "and they go with it"); assert(DP.db.custom.Pasted == nil and DP.db.mode == "auto" and DP.module == nil, "deleted from the list on the screen")
SlashCmdList.DPSPILOT("test")
RESULT = count .. " checks"
