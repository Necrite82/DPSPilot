-- Simulated fights: the real addon files run against tests/client.lua.
assert(loadfile(TESTS .. "/client.lua"))()
Reset()

local DP = {}
for line in io.lines(ROOT .. "/DPSPilot/DPSPilot.toc") do
    local file = line:match("^(%S+%.lua)%s*$")
    if file then assert(loadfile(ROOT .. "/DPSPilot/" .. file))("DPSPilot", DP) end
end
local core = frames[#frames]
local function Event(e, ...) core.scripts.OnEvent(core, e, ...) end
local function Said(part)
    for _, line in ipairs(printed) do if line:find(part, 1, true) then return true end end
end

Event("ADDON_LOADED", "Other"); assert(not DP.db)
Event("ADDON_LOADED", "DPSPilot"); Event("PLAYER_LOGIN")

if OTHERS then
    local notice = DPSPilotNotice
    assert(notice and notice.shown, "MaxDps loaded: the window comes up")
    notice.later.scripts.OnClick(notice.later); assert(not notice.shown and not switchedOff.MaxDps, "not now")
    DP.MaxDpsNotice(); assert(notice.shown)
    Reset({ fighting = true }); notice.off.scripts.OnClick(notice.off); assert(not switchedOff.MaxDps, "not in a fight")
    Reset(); notice.off.scripts.OnClick(notice.off)
    assert(switchedOff.MaxDps == "Player-1-0A" and reloads == 1, "MaxDps off for this character only, then reload")
    RESULT = "MaxDps window"
    return
end
assert(not DPSPilotNotice, "no MaxDps, no window")
if CLASS and CLASS ~= "HUNTER" then
    assert(DP.module == nil, "a class without a module has no rotation")
    assert(DP.Decide() == nil)
    DP.Refresh(); SlashCmdList.DPSPILOT("test"); SlashCmdList.DPSPILOT("mode weave"); DP.Options(3)
    RESULT = "no module, no errors"
    return
end
assert(DP.module and DP.module.title == (LOCALE == "deDE" and "Jäger" or "Hunter"), "hunter module loaded on demand")
assert(DP.db.cdBoss == "rotation" and DP.db.cdTrash == "hidden" and DP.db.cdSolo == "hint", "suggested defaults")

local count, shownPlates = 0, {}
local function Plates()
    for u in pairs(shownPlates) do Event("NAME_PLATE_UNIT_REMOVED", u) end
    shownPlates = {}
    for u in pairs(world.units) do shownPlates[u] = true; Event("NAME_PLATE_UNIT_ADDED", u) end
end
local function Hints(list)
    local out = {}
    for i, key in ipairs(list) do out[i] = DP.Name(key) end
    return table.concat(out, ",")
end
-- cue: false = not checked. hints: nil = not checked.
local function Expect(what, world_, spell, cue, hints, keep)
    Reset(world_)
    -- learning or losing a spell tells the addon so
    DP.ForgetSpells()
    if not keep then Plates() end
    local main, list = DP.Decide()
    local got = main and DP.Name(main) or nil
    assert(got == spell, what .. ": got " .. tostring(got))
    if hints then assert(Hints(list) == hints, what .. ": hints " .. Hints(list)) end
    DP.Refresh()
    if cue ~= false then
        local f = DPSPilotIcon
        local shown = f.shown and f.cue.shown and f.cue.text.text or nil
        assert(shown == cue, what .. ": cue " .. tostring(shown))
    end
    count = count + 1
end
local function Fight() now = now + 100; Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED") end
local function Cast(id) Event("UNIT_SPELLCAST_SUCCEEDED", "player", "x", id) end
local all = { "Raptor Strike", "Strider Kick", "Mongoose Bite", "Counterattack", "Immolation Trap", "Explosive Trap", "Serpent Sting",
    "Hunter's Mark", "Arcane Shot", "Aimed Shot", "Multi-Shot", "Volley", "Summon Hawk", "Rapid Fire", "Wing Clip", "Sniper Shot",
    "Bestial Wrath" }
local pack2 = { a = { near = true }, b = { near = true } }
local pack5 = { a = {}, b = {}, c = {}, d = {}, e = {} }
local english = LOCALE ~= "deDE"
local IN, OUT, SHOOT, HIT, STING = english and "IN" or "REIN", english and "OUT" or "RAUS", english and "SHOOT" or "SCHUSS",
    english and "HIT" or "SCHLAG", english and "OUT: STING" or "RAUS: STICH"

-- weave with a two-hander
Fight()
Expect("no target", { ready = all, notarget = true }, nil, nil)
assert(not DPSPilotIcon.shown, "no target, no icon")
Expect("mark first", { ready = all, marked = false }, "Hunter's Mark", SHOOT)
assert(DPSPilotIcon.shown and DPSPilotIcon.main.art.texture == 1000 + 1130, "icon shows the spell")
Expect("sting", { ready = all, stung = false }, "Serpent Sting", SHOOT)
Expect("hawk", { ready = all }, "Summon Hawk", SHOOT)
Event("PLAYER_SWING", 2.7, 2)
Expect("shot off: walk in", { ready = { "Aimed Shot" } }, "Aimed Shot", IN)
Expect("in melee, no swing yet", { ready = all, melee = true, ranged = false }, "Raptor Strike", HIT)
Expect("raptor queued", { ready = all, melee = true, ranged = false, queued = true }, "Strider Kick", HIT)
now = now + 1; Cast(1317257)
Expect("kick used", { ready = { "Mongoose Bite", "Immolation Trap" }, melee = true, ranged = false }, "Mongoose Bite", HIT)
now = now + 2; Event("PLAYER_SWING", 3, 1)
Expect("off hand does not count", { ready = {}, melee = true, ranged = false }, nil, HIT)
Event("PLAYER_SWING", 3, 0)
Expect("swung: out", { ready = { "Wing Clip" }, melee = true, ranged = false }, "Wing Clip", OUT)
Expect("dead zone on the way out", { ready = {}, ranged = false }, nil, OUT)
Expect("back at range", { ready = {} }, nil, SHOOT)
Expect("instant when a strike waits", { ready = { "Raptor Strike", "Aimed Shot", "Multi-Shot" } }, "Multi-Shot", SHOOT)
Expect("explosive for two", { ready = all, melee = true, ranged = false, units = pack2 }, "Explosive Trap", false)
Expect("immolation for one", { ready = { "Explosive Trap", "Immolation Trap" }, melee = true, ranged = false }, "Immolation Trap", false)
Expect("no trap at range", { ready = { "Explosive Trap", "Immolation Trap" }, units = pack2 }, nil, false)
Expect("volley for five", { ready = all, units = pack5 }, "Volley", false, "Bestial Wrath")
Expect("chased: no way out", { ready = { "Wing Clip" }, melee = true, ranged = false, chased = true }, "Wing Clip", nil)
now = now + 5
Expect("kick due in a second: no wing clip", { ready = { "Wing Clip" }, melee = true, ranged = false }, nil, false)
now = now + 2
Expect("hidden values do no harm", { ready = { "Wing Clip" }, melee = true, ranged = false, hide = true, units = pack5 }, "Wing Clip", false)
Event("PLAYER_SWING", SECRET, SECRET); Cast(SECRET)
SlashCmdList.DPSPILOT("test")

-- two hawks, then a shot
now = now + 60
for _ = 1, 2 do
    Expect("hawk", { ready = { "Summon Hawk", "Arcane Shot" } }, "Summon Hawk", false)
    Cast(1293527); now = now + 6
end
Expect("third is the shot", { ready = { "Summon Hawk", "Arcane Shot" } }, "Arcane Shot", false)
now = now + 6
Expect("hawk again", { ready = { "Summon Hawk", "Arcane Shot" } }, "Summon Hawk", false)

-- two weapons: automatic means melee
Fight()
Expect("raptor", { dual = true, ready = all, melee = true, ranged = false }, "Raptor Strike", nil)
assert(DP.Mode() == "melee")
Expect("mark", { dual = true, ready = all, marked = false, queued = true, melee = true, ranged = false }, "Hunter's Mark", nil)
Expect("trap", { dual = true, ready = all, queued = true, melee = true, ranged = false }, "Immolation Trap", nil)
Expect("bite", { dual = true, ready = { "Mongoose Bite", "Strider Kick" }, melee = true, ranged = false }, "Mongoose Bite", nil)
Expect("kick", { dual = true, ready = { "Strider Kick", "Summon Hawk", "Wing Clip" }, melee = true, ranged = false }, "Strider Kick", nil)
Cast(1317257)
Expect("out for the sting", { dual = true, stung = false, ready = { "Summon Hawk" }, melee = true, ranged = false }, "Summon Hawk", STING)
Expect("sting", { dual = true, stung = false, ready = { "Serpent Sting" } }, "Serpent Sting", nil)
Expect("walk in", { dual = true, ready = { "Arcane Shot" } }, "Arcane Shot", IN)
now = now + 4
Expect("speed over: stay", { dual = true, stung = false, ready = { "Wing Clip" }, melee = true, ranged = false }, "Wing Clip", nil)
DP.db.cue = false
Expect("cue switched off", { dual = true, ready = { "Arcane Shot" } }, "Arcane Shot", nil)
DP.db.cue = true

-- two weapons, weave chosen by hand
SlashCmdList.DPSPILOT("mode weave"); assert(DP.db.mode == "weave")
Fight()
Expect("aimed first", { dual = true, ready = all }, "Aimed Shot", SHOOT)
Cast(19434); Cast(1293527); Event("PLAYER_SWING", 2.7, 2)
Expect("shots cooling: in", { dual = true, ready = { "Raptor Strike" } }, nil, IN)
now = now + 1.5
Expect("dead zone on the way in", { dual = true, ready = {}, ranged = false }, nil, IN)
Expect("stay for the trap", { dual = true, ready = { "Immolation Trap" }, melee = true, ranged = false }, "Immolation Trap", nil)
Event("PLAYER_SWING", 2, 0)
Expect("done: out", { dual = true, ready = { "Wing Clip" }, melee = true, ranged = false }, "Wing Clip", OUT)
SlashCmdList.DPSPILOT("mode nonsense"); assert(DP.db.mode == "weave")
SlashCmdList.DPSPILOT("mode auto")

-- no Strider Kick: shooting from a spot
Fight()
local noKick = { "Strider Kick" }
Expect("turret: sting", { unknown = noKick, ready = all, stung = false }, "Serpent Sting", nil)
assert(DP.Mode() == "turret")
Expect("turret: arcane before aimed", { unknown = noKick, ready = { "Arcane Shot", "Aimed Shot", "Sniper Shot" } }, "Arcane Shot", nil)
Expect("turret: aimed", { unknown = noKick, ready = { "Aimed Shot", "Sniper Shot" } }, "Aimed Shot", nil)
Expect("turret: sniper last", { unknown = noKick, ready = { "Sniper Shot" } }, "Sniper Shot", nil)
Expect("turret: volley for four", { unknown = noKick, ready = all, units = { a = {}, b = {}, c = {}, d = {} } }, "Volley", nil)
Expect("turret: nothing in the dead zone", { unknown = noKick, ready = { "Aimed Shot", "Arcane Shot" }, ranged = false }, nil, nil)
Expect("turret: it is on me", { unknown = noKick, ready = all, melee = true, ranged = false, chased = true }, "Raptor Strike", nil)

-- situations
Fight(); now = now + 6
local burst = { "Rapid Fire", "Bestial Wrath", "Arcane Shot" }
local function Is(what, world_, situation)
    Reset(world_)
    local got = DP.Situation()
    assert(got == situation, what .. ": " .. got)
    count = count + 1
end
Is("alone", {}, "solo")
Is("in a group", { members = 3 }, "trash")
Is("in a dungeon", { instance = "party" }, "trash")
Is("battleground is not trash", { instance = "pvp" }, "solo")
Is("boss rank", { rank = "worldboss" }, "boss")
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED")
Is("skull level", { level = -1 }, "boss")
Is("add in a boss fight", { group = true }, "boss")
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED")
Is("next pack", { group = true }, "trash")
Is("boss frame", { group = true, bossFrame = true }, "boss")
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED")
Is("boss flag", { bossMob = true }, "boss")
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED")
Event("ENCOUNTER_START", 1, "x"); Is("encounter", { instance = "raid" }, "boss")
Event("ENCOUNTER_END", 1, "x"); Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED")
Is("encounter over", { instance = "raid" }, "trash")

-- the three cooldown settings
now = now + 6
Expect("solo: cooldowns as hints", { ready = burst }, "Arcane Shot", false, "Rapid Fire,Bestial Wrath")
assert(DPSPilotIcon.hints[1].shown and DPSPilotIcon.hints[2].shown and not DPSPilotIcon.hints[3].shown, "two hint icons")
assert(DPSPilotIcon.label.text.text == "SOLO", "the plate names the situation")
assert(DPSPilotIcon.label.mode.text == (english and "AS A HINT" or "ALS HINWEIS"), "and what the cooldowns do")
Expect("trash: cooldowns hidden", { ready = burst, group = true }, "Arcane Shot", false, "")
assert(not DPSPilotIcon.hints[1].shown)
Expect("boss: cooldowns in the rotation", { ready = burst, rank = "worldboss" }, "Rapid Fire", false, "")
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED"); now = now + 6
Expect("boss: next cooldown", { ready = { "Bestial Wrath", "Arcane Shot" }, rank = "worldboss" }, "Bestial Wrath", false, "")
Expect("boss: then the rotation", { ready = { "Arcane Shot" }, rank = "worldboss" }, "Arcane Shot", false, "")
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED")
Expect("rapid fire waits five seconds, the others go at the pull", { ready = burst, rank = "worldboss" }, "Bestial Wrath", false, "")
now = now + 6
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED"); now = now + 6
DP.Set("cdTrash", "rotation")
Expect("trash set to rotation", { ready = burst, group = true }, "Rapid Fire", false, "")
DP.Set("cdTrash", "hint")
Expect("trash set to hint", { ready = burst, group = true }, "Arcane Shot", false, "Rapid Fire,Bestial Wrath")
DP.Set("cdTrash", "hidden"); DP.Set("cdSolo", "hidden")
Expect("solo set to hidden", { ready = burst }, "Arcane Shot", false, "")
DP.Set("cdSolo", "hint")
Expect("orc: racial with the others", { ready = { "Blood Fury", "Arcane Shot" }, known = nil }, "Arcane Shot", false, "")
Reset({ ready = { "Blood Fury", "Arcane Shot" } }); world.known["Blood Fury"] = true; DP.ForgetSpells()
local _, list = DP.Decide(); assert(Hints(list) == "Blood Fury", "racial as a hint: " .. Hints(list))
DP.ForgetSpells()
Expect("weave: no rapid fire in melee", { ready = burst, melee = true, ranged = false, rank = "worldboss" }, nil, false, "")
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED"); now = now + 6

-- the quick switch
SlashCmdList.DPSPILOT("boss")
Expect("fixed to boss while alone", { ready = burst }, "Rapid Fire", false, "")
assert(DPSPilotIcon.label.text.text:find(english and "FIXED" or "FEST", 1, true), "the plate says it is fixed")
SlashCmdList.DPSPILOT("trash")
Expect("fixed to trash on a boss", { ready = burst, rank = "worldboss" }, "Arcane Shot", false, "")
SlashCmdList.DPSPILOT("auto")
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED"); now = now + 6
Expect("automatic again", { ready = burst }, "Arcane Shot", false, "Rapid Fire,Bestial Wrath")

-- one cooldown can go its own way
DP.SetSpellMode("rapidFire", "solo", "hidden")
Expect("rapid fire hidden, the other one a hint", { ready = burst }, "Arcane Shot", false, "Bestial Wrath")
DP.SetSpellMode("rapidFire", "solo", "rotation")
Expect("rapid fire in the rotation, the other one a hint", { ready = burst }, "Rapid Fire", false, "Bestial Wrath")
assert(DPSPilotIcon.label.mode.text == (english and "MIXED" or "GEMISCHT"), "the plate says they differ")
Expect("on a boss nothing changed", { ready = burst, rank = "worldboss" }, "Rapid Fire", false, "")
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED"); now = now + 6
DP.SetSpellMode("rapidFire", "solo", "hint"); assert(next(DP.db.cds) == nil, "back to what the situation says: nothing kept")
DP.SetSpellMode("bestialWrath", "solo", "rotation")
DP.SetCooldownMode("solo", "hint"); assert(next(DP.db.cds) == nil and DP.db.cdSolo == "hint", "one mode for the whole situation")
Expect("all as hints again", { ready = burst }, "Arcane Shot", false, "Rapid Fire,Bestial Wrath")
for _, want in ipairs({ "boss", "trash", "solo", "auto" }) do
    DPSPilot_NextSituation(); assert(DP.db.situation == want, "key cycles to " .. want)
end
-- a click on the plate below the icon opens the choice
local plate = DPSPilotIcon.label
plate.scripts.OnClick(plate, "LeftButton"); assert(DPSPilotSituation.shown, "click on the plate: the choice opens")
plate.scripts.OnClick(plate, "LeftButton"); assert(not DPSPilotSituation.shown, "a second click closes it")
plate.scripts.OnEnter(plate); plate.scripts.OnLeave(plate)
DP.Set("situation", "auto")

-- cooldowns hidden by the client: the duration object answers
Fight()
Expect("object: ready", { cooldowns = "object", ready = { "Aimed Shot", "Arcane Shot" } }, "Arcane Shot", false)
Expect("object: cooling", { cooldowns = "object", ready = { "Aimed Shot" } }, "Aimed Shot", false)
assert(DP.seen.cooldown == "object")
-- only "running or not" readable
Fight(); now = now + 6
Expect("flag: ready", { cooldowns = "flags", ready = { "Arcane Shot", "Aimed Shot" } }, "Arcane Shot", false)
assert(DP.seen.cooldown == "flag")
Expect("flag: cooling without a known length", { cooldowns = "flags", ready = { "Aimed Shot" }, rank = "worldboss" }, "Aimed Shot", false, "")
Cast(19434)
Expect("flag: global cooldown after a cast is not a cooldown", { cooldowns = "flags", ready = { "Arcane Shot" }, rank = "worldboss" }, "Arcane Shot", false, "")
Event("PLAYER_REGEN_ENABLED"); Event("PLAYER_REGEN_DISABLED")
-- nothing readable at all: our own clocks
Fight()
local blind = { cooldowns = "hidden", length = { ["Raptor Strike"] = 6, ["Rapid Fire"] = 300 } }
local function Blind(extra) local t = {} for k, v in pairs(blind) do t[k] = v end for k, v in pairs(extra or {}) do t[k] = v end return t end
Expect("clock: everything looks ready", Blind({ stung = true }), "Summon Hawk", false)
assert(DP.seen.cooldown == "clock")
Cast(1293527); now = now + 2
-- Raptor Strike is ready as far as we know: the instant shot of the shared pair
Expect("clock: hawk and arcane share", Blind(), "Multi-Shot", false)
Cast(19434); now = now + 2
Expect("clock: aimed and multi share", Blind(), nil, false)
now = now + 2.5
Expect("clock: quick is back", Blind(), "Summon Hawk", false)
now = now + 2
Expect("clock: strong is back", Blind({ ready = {} }), "Summon Hawk", false)
Reset(Blind({ melee = true, ranged = false })); Cast(14266); now = now + 3
Expect("clock: raptor by its own cooldown", Blind({ melee = true, ranged = false }), "Strider Kick", false)
now = now + 4
Expect("clock: raptor back", Blind({ melee = true, ranged = false }), "Raptor Strike", false)
Reset(Blind()); Cast(13795); now = now + 10
Expect("clock: traps share", Blind({ melee = true, ranged = false, queued = true, units = pack2, usable = { ["Strider Kick"] = false, ["Mongoose Bite"] = false, ["Counterattack"] = false } }), "Wing Clip", false)
Expect("not usable: skipped", { ready = all, melee = true, ranged = false, usable = { ["Raptor Strike"] = false } }, "Strider Kick", false)

-- in an instance the client hides who the target attacks: the threat state answers
Expect("instance: it is on me", { ready = { "Wing Clip", "Raptor Strike" }, melee = true, ranged = false, instance = "party", threat = 3 }, "Raptor Strike", nil)
Expect("instance: it is on the tank", { ready = { "Wing Clip" }, melee = true, ranged = false, instance = "party", threat = 1 }, "Wing Clip", false)
Reset({ ready = {} }); DP.Cooldown("aimed"); assert(DP.db.learned["Aimed Shot"] == nil, "shared cooldowns are not learned")
-- out of mana: nothing to cast, the icon shows grey what comes next
Reset({ ready = { "Wing Clip", "Mongoose Bite" }, melee = true, ranged = false, starved = { ["Wing Clip"] = true }, usable = { ["Mongoose Bite"] = false } })
DP.ForgetSpells()
local none, _, _, _, wish = DP.Decide()
assert(none == nil and wish == "wingClip", "the spell that only waits for mana")
DP.Refresh(); assert(DPSPilotIcon.shown and DPSPilotIcon.main.shown and DPSPilotIcon.main.art.texture == 1000 + 2974)
Expect("mana for one of them", { ready = { "Wing Clip", "Raptor Strike" }, melee = true, ranged = false, starved = { ["Raptor Strike"] = true } }, "Wing Clip", false)
-- cooldown lengths learned while the client shows them
Reset({ ready = {} }); DP.Cooldown("rapidFire"); assert(DP.db.learned["Rapid Fire"] == 300, "length learned")

-- buffs and debuffs hidden: our own clock, per nameplate
Fight()
local dark = { aurasHidden = true, units = { a = {}, b = {} }, plate = "a" }
local function Dark(extra) local t = {} for k, v in pairs(dark) do t[k] = v end for k, v in pairs(extra or {}) do t[k] = v end return t end
Expect("dark: mark and sting unknown", Dark({ ready = { "Serpent Sting", "Arcane Shot", "Hunter's Mark" } }), "Hunter's Mark", false)
Cast(1130)
Expect("dark: marked by our clock", Dark({ ready = { "Serpent Sting", "Arcane Shot", "Hunter's Mark" } }), "Serpent Sting", false, nil, true)
Cast(1978); now = now + 10
Expect("dark: stung", Dark({ ready = { "Serpent Sting", "Arcane Shot" } }), "Arcane Shot", false, nil, true)
Event("PLAYER_TARGET_CHANGED")
Expect("dark: other target", Dark({ ready = { "Serpent Sting", "Arcane Shot" }, plate = "b" }), "Serpent Sting", false, nil, true)
Event("PLAYER_TARGET_CHANGED")
Expect("dark: back on the first", Dark({ ready = { "Serpent Sting", "Arcane Shot" } }), "Arcane Shot", false, nil, true)
now = now + 6
Expect("dark: sting ran out", Dark({ ready = { "Serpent Sting", "Arcane Shot" } }), "Serpent Sting", false, nil, true)
Cast(1978); Event("NAME_PLATE_UNIT_REMOVED", "a"); Event("PLAYER_TARGET_CHANGED"); Event("NAME_PLATE_UNIT_ADDED", "a")
Expect("dark: plate gone, clock gone", Dark({ ready = { "Serpent Sting", "Arcane Shot", }, marked = true }), "Serpent Sting", false, nil, true)
-- seen while auras were open, remembered when they close
Fight()
Expect("open: marked by someone else", { ready = { "Hunter's Mark", "Arcane Shot" }, marked = true, units = { a = {} }, plate = "a" }, "Arcane Shot", false)
Expect("then hidden: still marked", { ready = { "Hunter's Mark", "Arcane Shot" }, aurasHidden = true, units = { a = {} }, plate = "a" }, "Arcane Shot", false, nil, true)

-- action buttons
local function Lit(button)
    local n = 0
    for _, f in ipairs(frames) do if f.parent == button and f.kind == "Frame" and f.shown then n = n + 1 end end
    return n
end
local raptor, rapid, other = CreateFrame("CheckButton", "ActionButton1"), CreateFrame("CheckButton", "EABButton7"), CreateFrame("CheckButton", "ActionButton2")
raptor.action, rapid.attributes, other.action = 1, { action = 7 }, 2
Fight(); now = now + 6
Reset(); world.bar = { [1] = { "spell", 14266 }, [7] = { "macro", 3045, "spell" }, [2] = { "spell", 3044 } }
Event("ACTIONBAR_SLOT_CHANGED", 1)
Expect("button: raptor", { dual = true, ready = { "Raptor Strike", "Rapid Fire" }, melee = true, ranged = false }, "Raptor Strike", false, "Rapid Fire")
assert(Lit(raptor) == 1 and Lit(rapid) == 1 and Lit(other) == 0, "next and hint light their buttons")
assert(DP.ButtonCount() == 3)
world.bar[7], world.macros = { "macro", 5 }, { [5] = 3045 }; Event("UPDATE_MACROS"); DP.Refresh()
assert(Lit(rapid) == 1, "macro by its number")
Expect("button: next one", { dual = true, ready = { "Arcane Shot" } }, "Arcane Shot", false, "")
assert(Lit(raptor) == 0 and Lit(rapid) == 0 and Lit(other) == 1, "lights follow")
DP.Set("glow", false); DP.Refresh(); assert(Lit(other) == 0 and DPSPilotIcon.shown, "lights off, icon stays")
DP.Set("glow", true); DP.Refresh(); assert(Lit(other) == 1, "lights on again")

-- switches
SlashCmdList.DPSPILOT("off")
Expect("switched off", { ready = all }, nil, false); assert(not DPSPilotIcon.shown)
SlashCmdList.DPSPILOT("on")
DP.Set("icon", false); Expect("icon off", { ready = all }, "Summon Hawk", false); assert(not DPSPilotIcon.shown); DP.Set("icon", true)
Event("PLAYER_REGEN_ENABLED")
Expect("before the pull", { ready = all, marked = false }, "Hunter's Mark", false); assert(DPSPilotIcon.shown)
DP.Set("always", false); DP.Refresh(); assert(not DPSPilotIcon.shown, "only in fights"); DP.Set("always", true)
Expect("dead", { ready = all, dead = true }, nil, false)
SlashCmdList.DPSPILOT("unlock"); assert(DP.db.lock == false); SlashCmdList.DPSPILOT("lock"); assert(DP.db.lock == true)
SlashCmdList.DPSPILOT("test"); SlashCmdList.DPSPILOT("help")

-- /dpp test outside of a fight records the next one
SlashCmdList.DPSPILOT("test"); assert(DP.db.log == nil)
Fight(); Expect("recorded fight", { ready = all }, "Summon Hawk", false); Cast(1293527)
Event("PLAYER_REGEN_ENABLED"); assert(DP.db.log == nil, "a short fight is not measured")
Fight(); Expect("recorded fight", { ready = all }, "Summon Hawk", false); Cast(1293527); now = now + 7
Expect("recorded fight goes on", { ready = { "Arcane Shot" }, hide = true }, "Arcane Shot", false)
assert(DP.db.log and #DP.db.log.lines > 8 and DP.db.log.lines[1]:find("situation=", 1, true), "measured six seconds in")
Event("PLAYER_REGEN_ENABLED")
local kept = table.concat(DP.db.log.trace, "|")
assert(kept:find("0.0 next Summon Hawk", 1, true) and kept:find("0.0 cast Summon Hawk", 1, true) and kept:find("7.0 next Arcane Shot", 1, true), kept)
local size = #DP.db.log.trace
Fight(); DP.Refresh(); assert(#DP.db.log.trace == size, "one fight only")

-- the report for feedback: no names in it
SlashCmdList.DPSPILOT("report")
local report = DPSPilotReport.text.text
assert(DPSPilotReport.shown and report:find("HUNTER 60", 1, true) and report:find("7.0 next Arcane Shot", 1, true), report)
assert(not report:find("Player-1", 1, true), "no player id in the report")
assert(DPSPilotReport.link.text:find("forms.gle", 1, true), "the address of the form is there to copy")
-- a click into the field marks the address; the game passes the handler more than the frame
local field = DPSPilotReport.link
field.highlighted = nil; field.scripts.OnEditFocusGained(field, {}); assert(field.highlighted, "address marked on focus")
field.scripts.OnTextChanged(field, true); assert(field.text:find("forms.gle", 1, true), "typing does not change the address")
local kept = DP.db.log; DP.db.log = nil
assert(DP.ReportText():find("no fight recorded", 1, true) and DP.ReportText():find("situation=", 1, true))
DP.db.log = kept

-- round markers for round buttons, and the plate can go
Expect("round: same suggestion", { dual = true, ready = { "Arcane Shot" } }, "Arcane Shot", false, "")
assert(Lit(other) == 1 and not DPSPilotIcon.main.round, "square at first")
DP.Set("shape", "round")
Expect("round: same suggestion", { dual = true, ready = { "Arcane Shot" } }, "Arcane Shot", false, "")
assert(Lit(other) == 1 and DPSPilotIcon.main.round and rawget(DPSPilotIcon.main.art, "masked") ~= nil, "one ring, icon cut round")
assert(DPSPilotIcon.main.disc.shown and not DPSPilotIcon.main.rim.shown, "round rim")
DP.Set("shape", "square"); DP.Refresh()
assert(Lit(other) == 1 and not DPSPilotIcon.main.round and rawget(DPSPilotIcon.main.art, "masked") == nil, "square again")
assert(DPSPilotIcon.label.shown, "plate with the situation")
DP.Set("label", false); DP.Refresh(); assert(not DPSPilotIcon.label.shown and DPSPilotIcon.shown, "plate off, icon stays")
DP.Set("label", true); DP.Refresh(); assert(DPSPilotIcon.label.shown)

-- the button on the minimap
local mini = DPSPilotMinimapButton
assert(mini and mini.shown and mini.parent == Minimap, "minimap button is there")
DP.Set("situation", "auto")
mini.scripts.OnClick(mini, "RightButton"); assert(DP.db.situation == "boss", "right click: next situation")
mini.scripts.OnEnter(mini); assert(GameTooltip.owner == mini)
DP.Set("situation", "auto")
mini.scripts.OnDragStart(mini); mini.scripts.OnUpdate(mini); mini.scripts.OnDragStop(mini)
assert(DP.db.minimapAngle == 90 and mini.scripts.OnUpdate == nil, "dragged to the top of the minimap")
SlashCmdList.DPSPILOT("minimap"); assert(DP.db.minimap == false and not mini.shown, "switched off")
DP.Set("minimap", true); assert(mini.shown, "switched on again")
mini.scripts.OnClick(mini, "LeftButton"); assert(DPSPilotMenu.shown, "left click: settings"); DPSPilot_Options()

-- the cockpit: found by what is written on a part
local function Part(text, fits)
    for _, f in ipairs(frames) do
        local owner = f.parent
        if f.text == text and owner and owner.scripts.OnClick and owner:IsVisible() and (not fits or fits(owner)) then return owner end
    end
    error("no part reads " .. text)
end
local function Press(text, fits, button)
    local part = Part(text, fits)
    part.scripts.OnClick(part, button or "LeftButton")
end
Reset({ ready = burst }); DP.ForgetSpells()
SlashCmdList.DPSPILOT(""); assert(DPSPilotMenu.shown)
DP.Options(1)
-- the stand-in client answers every unknown field, so look at what a part really carries
local function Has(field) return function(owner) return rawget(owner, field) ~= nil end end
local Cell = Has("box")
Press("ROTATION", Cell); assert(DP.SpellMode("rapidFire", "boss") == "hint", "a cell: this cooldown, this situation")
assert(DP.SpellMode("bestialWrath", "boss") == "rotation", "the others stay")
Press("BOSS", Has("band"))
assert(DP.db.cdBoss == "hint" and next(DP.db.cds) == nil, "the head of a column: all of them")
DP.SetCooldownMode("boss", "rotation")
local function Word(owner) return rawget(owner, "band") == nil and rawget(owner, "box") == nil end
Press("TRASH", Word); assert(DP.db.situation == "trash", "a word at the knob")
Press("AUTO", Word); assert(DP.db.situation == "auto")
Press(english and "DISPLAY" or "ANZEIGE")
Press(english and "SHAPE" or "FORM"); assert(DP.db.shape == "round")
Press(english and "SHAPE" or "FORM"); assert(DP.db.shape == "square")
Press("+"); assert(DP.db.scale == 1.05, "one step larger: " .. DP.db.scale)
Press("-"); assert(DP.db.scale == 1)
Press(english and "ICON" or "SYMBOL"); assert(DP.db.icon == false)
Press("+"); assert(DP.db.scale == 1, "no size without the icon")
Press(english and "ICON" or "SYMBOL"); assert(DP.db.icon == true)
Press("ROTATION", Has("fill"))
Press(english and "RANGED" or "FERNKAMPF"); assert(DP.db.mode == "turret" and DP.Mode() == "turret", "a rotation from the list")
Press(english and "AUTOMATIC" or "AUTOMATISCH"); assert(DP.db.mode == "auto")
DPSPilot_Options(); assert(not DPSPilotMenu.shown)

RESULT = count .. " situations"
