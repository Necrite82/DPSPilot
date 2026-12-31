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
    -- Frostfire: points in fire and frost, none in arcane. Every mage learns the bolt itself.
    MAGE = { { { 6057, 11237, 28574, 11210, 29441, 11213, 400588, 11247, 11242, 11252, 11255, 18462, 11232, 15058 }, "frostfire" },
        { {}, "arcaneFire" }, { { 401502 }, "arcaneFire" }, { { 401502, 11366 }, "arcane" }, { { 401502, 1326079 }, "fire" },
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

-- Below the level cap "auto" plays the class's short list for the way up; at the cap the talents pick again.
SlashCmdList.DPSPILOT("mode auto")
Reset({ level = 59 })
assert(class.Mode("auto") == "leveling", CLASS .. ": level 59 plays " .. class.Mode("auto"))
Reset()
assert(class.Mode("auto") ~= "leveling", CLASS .. ": the cap plays the talents' list")
Reset({ level = 2 })
DP.Select()
assert(DP.Mode() == "leveling" and DP.RotationId() == CLASS .. ":leveling", "leveling is in use: " .. DP.RotationId())
assert(class.words.leveling == (LOCALE == "deDE" and "Leveln" or "Leveling"))
-- a character that knows nothing but these
local function Young(level, ...)
    local known, keep = {}, {}
    for _, id in ipairs({ ... }) do keep[S(id)] = true end
    for _, key in ipairs(DP.module.order) do
        if not keep[key] then known[key] = false end
    end
    -- every spell takes its time unless a test says a proc shortened it
    return { level = level, aurasHidden = true, known = known, cast = setmetatable({}, { __index = function() return 9 end }) }
end
now = now + 500; Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED")
local function Gone(young, ...)
    for _, list in ipairs({ ... }) do
        for _, id in ipairs(list) do young.known[S(id)] = false end
    end
    return young
end
local function Fresh() now = now + 600; Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED") end
local function Beside(world_, id)
    Reset(world_); DP.ForgetSpells()
    local _, hints = DP.Decide()
    for _, key in ipairs(hints) do
        if key == S(id) then return true end
    end
    return false
end
if CLASS == "WARLOCK" then
    local young = Young(2, 348, 686)
    Next("level 2: Immolate is not on the target", young, 348); Cast(348)
    Next("then Shadow Bolt", young, 686); Cast(686)
    Next("and again", young, 686)
    now = now + 40
    Next("Immolate ran out", young, 348)
    young.cast = { [686] = 0 }
    Next("Nightfall made Shadow Bolt instant: that goes first", young, 686)
    Fresh()
    young = Young(8, 348, 686, 172, 980)
    Next("level 8: Immolate", young, 348); Cast(348)
    Next("Corruption", young, 172); Cast(172)
    Next("Bane of Agony", young, 980); Cast(980)
    Next("all three run: Shadow Bolt", young, 686)
    Fresh()
    young = Young(40, 348, 686, 172, 980, 18265, 1316697, 689)
    for _, dot in ipairs({ 348, 172, 980, 18265 }) do Next("affliction: DoT " .. dot, young, dot); Cast(dot) end
    Next("affliction fills with Wrack", young, 1316697)
    young = Young(30, 348, 686, 172, 980, 689)
    Next("Drain Life only with Improved Drains", young, 686)
    young = Young(30, 348, 686, 172, 980, 689, 403511)
    Next("with them it is the filler", young, 689)
    Fresh()
    young = Gone(Young(40, 348, 686, 412758, 1293817, 17877), { 426316 })
    Next("destruction: Immolate", young, 348); Cast(348)
    Next("no Conflagrate before Shadow and Flame is full: it would eat Immolate", young, 412758)
    young = Young(40, 348, 686, 412758, 1293817, 17877, 426316)
    Next("with all five points Conflagrate comes", young, 1293817)
    young.cooling = { [1293817] = true }
    Next("and Shadowburn", young, 17877)
    Fresh()
    young = Young(30, 686, 980, 18288)
    assert(Beside(young, 18288), "Amplify Curse shows ahead of a new Bane of Agony")
    Cast(980)
    assert(not Beside(young, 18288), "not while the bane runs")
    young = Young(20, 686, 1454)
    young.starved = { [S(686)] = true }
    Next("no mana for Shadow Bolt: Life Tap", young, 1454)
elseif CLASS == "PALADIN" then
    -- a Judgement leaves the seal standing: seal once, then judge on cooldown and strike in between
    local young = Young(6, 21084, 20271, 679)
    Next("a seal first", young, 21084); Cast(21084)
    Next("judge it", young, 20271); Cast(20271)
    young.cooling = { [20271] = true }
    Next("the seal stays: Holy Strike", young, 679); Cast(679)
    young.cooling = { [20271] = true, [679] = true }
    Next("both cool: nothing to press", young, nil)
    now = now + 40
    Next("the seal ran out", young, 21084)
    young = Young(30, 21084, 20271, 20375, 679)
    Next("with Seal of Command learned it is that one", young, 20375)
    young = Young(30, 21084, 20271, 679, 1311649, 20127)
    Next("who took Redoubt seals with Fury", young, 1311649)
    young = Young(30, 21084, 20271, 679, 20127)
    Next("until Fury is trained it is Righteousness", young, 21084); Cast(21084)
    young = Young(40, 21084, 20271, 679, 1311606, 20216)
    young.cooling = { [20271] = true }
    Next("Divine Favor goes ahead of Holy Shock", young, 20216); Cast(20216)
    young.cooling = { [20271] = true, [20216] = true }
    Next("then the shock", young, 1311606)
    young.cooling = { [20271] = true, [1311606] = true }
    Next("no Divine Favor while Holy Shock cools", young, 679)
elseif CLASS == "MAGE" then
    local ARCANE = { 6057, 11237, 28574, 11210, 29441, 11213, 400588, 11247, 11242, 11252, 11255, 18462, 11232, 15058 }
    local FIRE = { 18459, 11069, 11119, 11100, 11103, 11083, 11108, 11078, 11095, 11094, 400624, 29074, 11115, 11124 }
    local FROST = { 11189, 11070, 29438, 11207, 11071, 11165, 11175, 11160, 11185, 16757, 11170, 11190, 400647, 11180 }
    Next("level 1: Fireball", Gone(Young(1, 133), ARCANE, FIRE, FROST), 133)
    Next("level 4: Frostbolt", Gone(Young(4, 133, 116), ARCANE, FIRE, FROST), 116)
    local young = Gone(Young(6, 133, 116, 2136), ARCANE, FIRE, FROST)
    Next("level 6: Fire Blast when ready", young, 2136)
    young.cooling = { [2136] = true }
    Next("Fire Blast cools", young, 116)
    -- the filler follows the tree
    Next("points in fire: Fireball", Gone(Young(20, 133, 116), ARCANE, FROST), 133)
    Next("points in frost: Frostbolt", Gone(Young(20, 133, 116), ARCANE, FIRE), 116)
    Next("points in arcane: Arcane Missiles", Gone(Young(20, 133, 116, 5143), FIRE, FROST), 5143)
    Next("Arcane Missiles learned, points in frost: Frostbolt", Gone(Young(20, 133, 116, 5143), ARCANE, FIRE), 116)
    young = Gone(Young(30, 133, 116, 11366), ARCANE, FROST)
    Next("Pyroblast with its six seconds stays away", young, 133)
    young.cast = { [11366] = 3 }
    Next("Heating Up shortened it", young, 11366)
    young = Gone(Young(30, 116, 1312002), ARCANE, FIRE)
    Next("Ice Lance waits for its proc", young, 116)
    young.lit = { [1312002] = true }
    Next("the button lights: Ice Lance", young, 1312002)
    young = Gone(Young(30, 116, 12051), ARCANE, FIRE)
    young.starved = { [S(116)] = true }
    Next("no mana for Frostbolt: Evocation", young, 12051)
elseif CLASS == "WARRIOR" then
    local young = Young(4, 78, 6673, 772)
    Next("the shout", young, 6673); Cast(6673)
    Next("Rend", young, 772); Cast(772)
    Next("Heroic Strike", young, 78)
    young.queued = true
    Next("it already waits for the swing", young, nil)
    Fresh()
    young = Young(40, 78, 6673, 772, 12294)
    Cast(6673); Cast(772)
    Next("Mortal Strike", young, 12294)
    young.starved = { [S(12294)] = true }
    Reset(young); DP.ForgetSpells()
    local main, _, _, _, wish = DP.Decide()
    assert(main == nil and wish == S(12294), "Mortal Strike waits for rage, and Heroic Strike does not eat it: " .. tostring(main))
    young.starved, young.cooling = nil, { [12294] = true }
    Next("Mortal Strike cools: Heroic Strike", young, 78)
    young = Young(40, 78, 2687)
    young.starved = { [S(78)] = true }
    Next("no rage at all: Bloodrage", young, 2687)
    young = Young(40, 78, 1240193)
    Next("Slam only with Improved Slam", young, 78)
    Next("with it", Young(40, 78, 1240193, 12862), 1240193)
elseif CLASS == "ROGUE" then
    local young = Young(10, 1752, 2098, 5171)
    young.combo = 0
    Next("no points: Sinister Strike", young, 1752)
    young.combo = 2
    Next("two points: Slice and Dice", young, 5171); Cast(5171)
    Next("it runs: Sinister Strike", young, 1752)
    young.combo = 4
    Next("four points: Eviscerate", young, 2098)
    young = Young(40, 1752, 2098, 399956)
    young.combo = 0
    Next("Mutilate is the builder once learned", young, 399956)
    young.starved = { [S(399956)] = true }
    Next("it waits for energy: Sinister Strike does not eat it", young, nil)
    young.starved, young.usable = nil, { [S(399956)] = false }
    Next("no two daggers: Sinister Strike", young, 1752)
    young = Young(30, 1752, 2098, 14183)
    young.combo = 0
    Next("Premeditation for its two points", young, 14183)
    young.combo = 4
    Next("not with four", young, 2098)
    young = Young(30, 1752, 1329283)
    young.combo, young.starved = 0, { [S(1752)] = true }
    Next("energy is short: Shank", young, 1329283)
elseif CLASS == "PRIEST" then
    local young = Young(10, 585, 589, 8092)
    Next("the DoT first", young, 589); Cast(589)
    Next("Mind Blast", young, 8092)
    young.cooling = { [8092] = true }
    Next("Smite while it cools", young, 585)
    -- with Mind Flay learned Smite and Holy Fire go
    young = Young(20, 585, 589, 8092, 15407, 14914)
    young.cooling = { [8092] = true }
    Next("shadow: Mind Flay fills", young, 15407)
    young = Young(20, 585, 589, 8092, 14914)
    young.cooling = { [8092] = true }
    Next("without it: Holy Fire for its DoT", young, 14914); Cast(14914)
    Next("then Smite", young, 585)
    young = Young(40, 585, 589, 8092, 15407, 15473, 15286, 2944)
    now = now + 60
    Next("Shadowform first", young, 15473)
    young = Young(40, 589, 8092, 15407, 2944)
    now = now + 60
    Next("the DoT", young, 589); Cast(589)
    Next("Devouring Plague only with its talent", young, 8092)
    young = Young(40, 589, 8092, 15407, 2944, 1309950)
    Next("with Devouring Contagion it is worth it", young, 2944)
elseif CLASS == "SHAMAN" then
    local MELEE = { 16043, 16255, 17485, 16258, 415140, 16261, 16266, 1223030, 16254, 16252, 16256, 17364, 16262, 16268, 30812, 1223031,
        408498, 425336 }
    local CASTER = { 16039, 35, 30160, 16040, 16578, 16038, 16164, 28996, 16086, 29062, 1222988, 28999, 16120, 408438, 16089, 16166 }
    CASTER[2] = 16035
    local function Keep(young, ...)
        for _, id in ipairs({ ... }) do young.known[S(id)] = nil end
        return young
    end
    -- nobody has points yet: the shield, a shock, Lightning Bolt in between
    local young = Gone(Young(10, 403, 8042, 8050, 324), MELEE, CASTER)
    young.cast = { [403] = 2.5 }
    Next("the shield", young, 324); Cast(324)
    Next("Flame Shock", young, 8050); Cast(8050)
    young.cooling = { [8050] = true, [8042] = true }
    Next("shocks cool: Lightning Bolt", young, 403)
    -- points in Enhancement: Lightning Bolt only with a full Maelstrom Weapon
    local busy = { [8050] = true, [8042] = true, [17364] = true }
    young = Keep(Gone(Young(40, 403, 8042, 8050, 324, 17364), MELEE, CASTER), 16255, 16256, 17364)
    young.cast, young.cooling = { [403] = 2.5 }, busy
    Next("melee without a full Maelstrom Weapon: no Lightning Bolt", young, nil)
    young.cast = { [403] = 0 }
    Next("Lightning Bolt goes off at once", young, 403)
    young.cast, young.cooling = { [403] = 2.5 }, { [8042] = true }
    Next("Stormstrike", young, 17364)
    -- totems in the gaps: fire for everybody, earth and air of melee for melee
    young = Keep(Gone(Young(40, 403, 8042, 8050, 324, 17364, 8075, 8071, 3599, 8512), MELEE, CASTER), 16255, 16256, 17364)
    young.cast, young.cooling = { [403] = 2.5 }, busy
    Next("a gap: the fire totem", young, 3599); Cast(3599); Event("PLAYER_TOTEM_UPDATE", 1)
    Next("Strength of Earth, not Stoneskin", young, 8075); Cast(8075); Event("PLAYER_TOTEM_UPDATE", 2)
    Next("Windfury", young, 8512); Cast(8512); Event("PLAYER_TOTEM_UPDATE", 4)
    Next("all of them stand", young, nil)
    now = now + 3; Event("PLAYER_TOTEM_UPDATE", 1)
    Next("the fire totem burnt out", young, 3599)
    Fresh()
    for totem = 1, 4 do Event("PLAYER_TOTEM_UPDATE", totem) end
    young = Keep(Gone(Young(40, 403, 8042, 324, 8075, 8071, 8512), MELEE, CASTER), 16039, 16035)
    young.cast, young.cooling = { [403] = 2.5 }, { [8042] = true }
    Next("the shield again", young, 324); Cast(324)
    Next("a caster gets Stoneskin, not the totems of melee", young, 8071); Cast(8071); Event("PLAYER_TOTEM_UPDATE", 2)
    Next("then Lightning Bolt, ahead of Earth Shock", young, 403)
    -- Rage of the Farseer is in no list of the simulator: it shows as a cooldown beside the rotation
    young = Keep(Gone(Young(40, 403, 8042, 8050, 324, 17364, 425336), MELEE, CASTER), 16255, 16256, 17364, 425336)
    young.cast, young.cooling = { [403] = 2.5 }, busy
    assert(Beside(young, 425336) and DP.module.cooldowns[S(425336)] == true, "Rage of the Farseer is a hint when solo")
elseif CLASS == "DRUID" then
    -- one list for every form: caster spells are held back while in cat or bear
    local shapes = { 5487, 9634, 768 }
    local young = Young(10, 5176, 8921, 1082, 1822, 6807, 770)
    young.forms, young.form = shapes, 0
    young.usable = { [S(1082)] = false, [S(1822)] = false, [S(6807)] = false }
    Next("caster: Moonfire", young, 8921); Cast(8921)
    Next("caster: Wrath", young, 5176)
    Fresh()
    young.form, young.usable = 3, { [S(6807)] = false }
    Next("cat: Rake", young, 1822); Cast(1822)
    Next("cat: Claw", young, 1082)
    young.starved = { [S(1082)] = true }
    Next("no energy: Faerie Fire, which is free in a form", young, 770); Cast(770)
    Next("then nothing: Wrath would drop the form", young, nil)
    Fresh()
    young.starved, young.form, young.usable = nil, 1, { [S(1082)] = false, [S(1822)] = false }
    Next("bear: Faerie Fire for the pull", young, 770); Cast(770)
    Next("bear: Maul", young, 6807)
    young.queued = true
    Next("Maul already waits for the swing", young, nil)
    young = Young(24, 1082, 1079, 1328618)
    young.forms, young.form, young.combo = shapes, 3, 3
    Next("Ferocious Bite waits for four points, and Rip is over once it is learned", young, 1082)
    young.combo = 4
    Next("four points", young, 1328618)
end
Event("PLAYER_REGEN_ENABLED")
Reset()
DP.Select()
assert(DP.Mode() ~= "leveling", "back at the cap")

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
