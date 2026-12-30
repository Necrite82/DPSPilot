-- The class modules that play the simulator's lists: every list of the class, many random fights.
assert(loadfile(TESTS .. "/client.lua"))()
Reset()
local DP = {}
for line in io.lines(ROOT .. "/DPSPilot/DPSPilot.toc") do
    local file = line:match("^(%S+%.lua)%s*$")
    if file then assert(loadfile(ROOT .. "/DPSPilot/" .. file))("DPSPilot", DP) end
end
local core = frames[#frames]
local function Event(e, ...) core.scripts.OnEvent(core, e, ...) end
local function S(id) return "Spell " .. id end
local function Without(...)
    Reset()
    for _, id in ipairs({ ... }) do world.known[S(id)] = false end
end
Event("ADDON_LOADED", "DPSPilot"); Event("PLAYER_LOGIN")
local class = DP.classModule
assert(class and class.lists and DP.module and DP.module.custom, CLASS .. ": module with lists is in use")

-- which list the talents pick
local picks = {
    WARRIOR = { { {}, "protection" }, { { 23922 }, "fury2h" }, { { 23922 }, "fury", true }, { { 23922, 23881 }, "arms" } },
    MAGE = { { {}, "frostfire" }, { { 401502 }, "arcaneFire" }, { { 401502, 11366 }, "arcane" }, { { 401502, 1326079 }, "fire" },
        { { 401502, 1326079, 11366 }, "frost" } },
    WARLOCK = { { {}, "affliction" }, { { 1316697 }, "destruction" }, { { 1316697, 17962, 412758 }, "demoShadow" },
        { { 1316697, 17962, 412758, 17793 }, "demoFire" }, { { 1316697, 17962, 412758, 1293695 }, "affliction" } },
    ROGUE = { { {}, "default" } },
    PALADIN = { { {}, "protection" }, { { 1239570 }, "holyShock" }, { { 1239570, 25902 }, "retribution" } },
    DRUID = { { {}, "balance" }, { { 24858, 24977 }, "cat" }, { {}, "bear", nil, 1 }, { {}, "cat", nil, 3 } },
    PRIEST = { { {}, "shadow" } },
    SHAMAN = { { {}, "enhancement" }, { { 17364 }, "elemental" } },
}
for _, pick in ipairs(picks[CLASS]) do
    Without(unpack(pick[1]))
    world.dual = pick[3]
    world.forms, world.form = { 5487, 9634, 768 }, pick[4]
    assert(class.Mode("auto") == pick[2], CLASS .. ": picked " .. class.Mode("auto") .. ", not " .. pick[2])
end

local seed, count = 11, 0
-- the high bits: the low ones of this generator repeat too soon
local function Random(n) seed = (seed * 1103515245 + 12345) % 2147483648; return math.floor(seed / 65536) % n end
for index = 2, #class.modes do
    local mode = class.modes[index]
    SlashCmdList.DPSPILOT("mode " .. mode)
    local rotation, seen, different = DP.module, {}, 0
    assert(rotation and rotation.Mode() == mode and DP.Mode() == mode, mode .. " is in use")
    assert(#rotation.order > 3, mode .. ": spells")
    for round = 1, 200 do
        local cooling = {}
        for _, key in ipairs(rotation.order) do
            if Random(3) == 0 then cooling[rotation.spells[key]] = true end
        end
        if round % 10 == 1 then now = now + 50; Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED") end
        Reset({ cooling = cooling, rage = Random(101), energy = Random(101), mana = Random(101), combo = Random(6),
            hide = Random(4) == 0, aurasHidden = Random(2) == 0, health = Random(2) == 0 and Random(101) or nil,
            forms = { 2457, 71, 2458 }, form = Random(4), melee = Random(2) == 0, chased = Random(2) == 0,
            rank = Random(3) == 0 and "worldboss" or nil, members = Random(3) == 0 and 5 or nil })
        DP.ForgetSpells()
        local main = DP.Decide()
        DP.Refresh()
        if main then
            if not seen[main] then seen[main], different = true, different + 1 end
            if Random(2) == 0 then Event("UNIT_SPELLCAST_SUCCEEDED", "player", "x", rotation.spells[main]) end
        end
        now = now + Random(4)
    end
    local names = {} for key in pairs(seen) do names[#names + 1] = key end
    assert(different >= 3, mode .. ": only " .. table.concat(names, ",") .. " suggested")
    count = count + 1
end

local function Cast(id) Event("UNIT_SPELLCAST_SUCCEEDED", "player", "x", id) end
local function Next(what, world_, id)
    Reset(world_)
    DP.ForgetSpells()
    local main = DP.Decide()
    assert(main == (id and S(id) or nil), what .. ": got " .. tostring(main))
end
if CLASS == "SHAMAN" then
    -- totems by our own clock: each one once, then the rotation
    SlashCmdList.DPSPILOT("mode enhancement")
    now = now + 500; Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED")
    local dark = { aurasHidden = true, known = nil }
    -- its length was seen before, outside of a fight
    DP.db.lengths[S(408510)] = 600
    Next("water shield first", dark, 408510); Cast(408510)
    -- the game only says that a slot changed: air, earth, water, fire
    for slot, totem in pairs({ [4] = 10614, [2] = 10442, [3] = 10497, [1] = 10587 }) do
        Reset({ aurasHidden = true }); DP.ForgetSpells()
        assert(DP.Decide() ~= nil)
    end
    for _, pair in ipairs({ { 10614, 4 }, { 10442, 2 }, { 10497, 3 }, { 10587, 1 } }) do
        Next("totem " .. pair[1], { aurasHidden = true }, pair[1]); Cast(pair[1]); Event("PLAYER_TOTEM_UPDATE", pair[2])
    end
    Next("totems stand: flame shock", { aurasHidden = true }, 10448); Cast(10448)
    Next("then stormstrike", { aurasHidden = true }, 17364)
    now = now + 19
    Next("magma totem ran out", { aurasHidden = true, cooling = { [10448] = true } }, 10587)
    Cast(10587); Event("PLAYER_TOTEM_UPDATE", 1)
    Next("standing again", { aurasHidden = true, cooling = { [10448] = true } }, 17364)
    now = now + 2; Event("PLAYER_TOTEM_UPDATE", 2)
    Next("the earth totem was destroyed", { aurasHidden = true, cooling = { [10448] = true } }, 10442)
elseif CLASS == "DRUID" then
    -- shifting in a fight changes the list
    SlashCmdList.DPSPILOT("mode auto")
    Event("PLAYER_REGEN_DISABLED")
    for _, want in ipairs({ { 1, "bear" }, { 3, "cat" } }) do
        for _ = 1, 12 do Reset({ forms = { 5487, 9634, 768 }, form = want[1] }); DP.Refresh() end
        assert(DP.Mode() == want[2], "form " .. want[1] .. " plays " .. DP.Mode())
    end
elseif CLASS == "PALADIN" then
    -- the opener: judge, then the seal, then the rotation takes over
    SlashCmdList.DPSPILOT("mode holyshock")
    now = now + 500; Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED")
    Next("judgement opens", {}, 20271); Cast(20271)
    Next("then judgement by the list or what follows", { cooling = { [20271] = true } }, 20924)
end

-- what the module names a cooldown is one, whatever its length
local named = { WARRIOR = { 12328, 2687 }, MAGE = { 12043, 12051 }, WARLOCK = { 18288, 603 }, ROGUE = { 13877, 14183 },
    SHAMAN = { 16166, 1325256 }, PALADIN = { nil, 20216 }, DRUID = { nil, 29166 }, PRIEST = { nil, 14751 } }
SlashCmdList.DPSPILOT("mode " .. class.modes[2])
Reset({ length = { [S(named[CLASS][2])] = 300 } })
assert(DP.module.cooldowns[S(named[CLASS][2])] == false, "named as part of the rotation")
if named[CLASS][1] then assert(DP.module.cooldowns[S(named[CLASS][1])] == true, "named cooldown") end
SlashCmdList.DPSPILOT("mode auto"); assert(DP.db.mode == "auto")
DP.Options(1); DP.Options(3); SlashCmdList.DPSPILOT("test")
RESULT = count .. " lists"
