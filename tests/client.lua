-- A small stand-in for the game client. The addon files run against it unchanged.
now, frames, printed = 100, {}, {}
names = { [75]="Auto Shot",[2974]="Wing Clip",[2973]="Raptor Strike",[14266]="Raptor Strike",[1495]="Mongoose Bite",
    [1317257]="Strider Kick",[19306]="Counterattack",[13795]="Immolation Trap",[13813]="Explosive Trap",[1978]="Serpent Sting",
    [1130]="Hunter's Mark",[3044]="Arcane Shot",[19434]="Aimed Shot",[2643]="Multi-Shot",[1510]="Volley",
    [1293241]="Summon Hawk",[1293527]="Summon Hawk",[3045]="Rapid Fire",[1310687]="Sniper Shot",[19574]="Bestial Wrath",
    [20572]="Blood Fury",[20554]="Berserking" }
local lengths = { ["Rapid Fire"] = 300, ["Bestial Wrath"] = 120, ["Immolation Trap"] = 30, ["Explosive Trap"] = 30, ["Volley"] = 60 }
local best = { ["Raptor Strike"] = 14266, ["Summon Hawk"] = 1293527 }
local base = {}
for id, name in pairs(names) do if not base[name] or id < base[name] then base[name] = id end end
-- For imported rotations: every number is a spell, known and ready unless the test says otherwise.
if ANYSPELL then
    setmetatable(names, { __index = function(_, id) return type(id) == "number" and id ~= 61304 and "Spell " .. id or nil end })
    setmetatable(base, { __index = function(_, name) return tonumber(name:match("^Spell ([0-9]+)$")) end })
end
local function Free(id)
    local name = names[id]
    if ANYSPELL then return name ~= nil and not (world.cooling and world.cooling[id]) end
    return world.set[name]
end

SECRET = setmetatable({}, { __eq = function() error("secret compared") end, __lt = function() error("secret compared") end,
    __le = function() error("secret compared") end, __add = function() error("secret used") end,
    __sub = function() error("secret used") end })
function issecretvalue(v) return rawequal(v, SECRET) end
function GetTime() return now end
function GetLocale() return LOCALE or "enUS" end
function print(t) printed[#printed + 1] = t end
function strtrim(t) return (t:gsub("^%s+", ""):gsub("%s+$", "")) end
unpack = table.unpack or unpack
date = os.date
time = os.time
function GetBuildInfo() return "1.60.1", "71619", "Dec 22 2026", 16001 end
tinsert = table.insert
SlashCmdList, UIParent, UISpecialFrames, STANDARD_TEXT_FONT = {}, { shown = true }, {}, "font"
Enum = { PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 }, PowerType = { Mana = 0, Rage = 1, Energy = 3, ComboPoints = 4 } }
function IsMouseButtonDown() return false end
function GetCursorPosition() return 0, 10 end
function IsShiftKeyDown() return false end

local widget = { __index = function(_, k)
    if k == "Show" then return function(f) f.shown = true end end
    if k == "Hide" then return function(f) f.shown = false end end
    if k == "SetShown" then return function(f, on) f.shown = on and true or false end end
    if k == "IsShown" then return function(f) return f.shown end end
    if k == "SetText" then return function(f, t) f.text = t end end
    if k == "GetText" then return function(f) return f.text end end
    if k == "SetTexture" then return function(f, t) f.texture = t end end
    if k == "SetScript" then return function(f, e, fn) f.scripts[e] = fn end end
    if k == "GetScript" then return function(f, e) return f.scripts[e] end end
    if k == "HookScript" then
        return function(f, e, fn)
            local before = f.scripts[e]
            f.scripts[e] = function(...)
                if before then before(...) end
                fn(...)
            end
        end
    end
    -- on screen only while everything it sits in is shown too
    if k == "IsVisible" then
        return function(f)
            while f do
                if not f.shown then return false end
                f = rawget(f, "parent")
            end
            return true
        end
    end
    if k == "SetFont" then return function() return true end end
    if k == "CreateTexture" or k == "CreateFontString" or k == "CreateAnimationGroup" or k == "CreateMaskTexture" then
        return function(f) return CreateFrame("Region", nil, f) end
    end
    -- only LibActionButton buttons have it
    if k == "GetSpellId" then return nil end
    if k == "GetPoint" then return function() return "CENTER", nil, "CENTER", 0, 0 end end
    -- as in the game: anything but two numbers is an error
    if k == "HighlightText" then
        return function(f, from, to)
            assert((from == nil or type(from) == "number") and (to == nil or type(to) == "number"), "HighlightText: bad argument")
            f.highlighted = true
        end
    end
    if k == "GetCenter" then return function() return 0, 0 end end
    if k == "AddMaskTexture" then return function(f, mask) f.masked = mask end end
    if k == "RemoveMaskTexture" then return function(f) f.masked = nil end end
    if k == "IsMouseOver" then return function() return false end end
    if k == "GetEffectiveScale" then return function() return 1 end end
    if k == "SetOwner" then return function(f, owner) f.owner = owner end end
    if k == "SetSpellByID" then return function(f, id) f.spell = id end end
    if k == "IsOwned" then return function(f, owner) return f.owner == owner end end
    if k == "GetAttribute" then return function(f, name) return f.attributes and f.attributes[name] end end
    if type(k) == "string" and k:find("^Get") then return function() return 20 end end
    if type(k) == "string" and k:find("^Is") then return function() return false end end
    return function() end
end }
function CreateFrame(kind, name, parent)
    local f = setmetatable({ scripts = {}, kind = kind, parent = parent, shown = true }, widget)
    frames[#frames + 1] = f
    if name then _G[name] = f end
    return f
end

CreateFrame("Frame", "UIParent")
CreateFrame("Frame", "Minimap")
CreateFrame("GameTooltip", "GameTooltip")

function Reset(t)
    world = { ready = {}, known = {}, melee = false, ranged = true, units = {}, marked = true, stung = true, dual = false,
        cooldowns = "values", bar = world and world.bar or {}, usable = {} }
    for _, n in pairs(names) do world.known[n] = true end
    world.known["Blood Fury"], world.known["Berserking"] = nil, nil
    if ANYSPELL then world.known["Blood Fury"], world.known["Berserking"] = false, false end
    for k, v in pairs(t or {}) do world[k] = v end
    world.set = {}
    for _, n in ipairs(world.ready) do world.set[n] = true end
    for _, n in ipairs(world.unknown or {}) do world.known[n] = nil end
end

C_SwingTimer = { IsTargetWithinSwingRange = function(kind) if kind == 2 then return world.ranged end return world.melee end }
C_Spell = {
    GetSpellName = function(id) return names[id] end,
    GetSpellInfo = function(n)
        if type(n) == "number" then return { spellID = n, castTime = (world.cast and world.cast[n] or 0) * 1000 } end
        if ANYSPELL then return world.known[n] ~= false and base[n] and { spellID = base[n] } or nil end
        return world.known[n] and { spellID = best[n] or base[n] } or nil
    end,
    GetSpellPowerCost = function(id) return { { cost = world.cost and world.cost[id] or 0 } } end,
    GetSpellTexture = function(id) return 1000 + id end,
    IsSpellUsable = function(id)
        if world.starved and world.starved[names[id]] then return false, true end
        return world.usable[names[id]] ~= false, false
    end,
    IsSpellInRange = function(id, unit)
        if unit == "target" then return world.ranged or world.melee end
        return world.units[unit] and world.units[unit].near
    end,
    IsCurrentSpell = function() return world.queued end,
    GetSpellCooldown = function(id)
        if world.cooldowns == "flags" then
            return { startTime = SECRET, duration = SECRET, isActive = names[id] ~= nil and not world.set[names[id]] }
        end
        if world.cooldowns ~= "values" then return { startTime = SECRET, duration = SECRET } end
        if not names[id] or Free(id) then return { startTime = 0, duration = 0 } end
        return { startTime = now - 1, duration = lengths[names[id]] or 6 }
    end,
    GetSpellCooldownDuration = function(id)
        if world.cooldowns ~= "object" then return nil end
        local free = world.set[names[id]] and true or false
        return { IsZero = function() return free end, GetRemainingDuration = function() return SECRET end }
    end,
}
function GetSpellBaseCooldown(id) return (world.length and world.length[names[id]] or 0) * 1000 end
C_PaperDollInfo = { OffhandHasWeapon = function() return world.dual end }
function IsSpellOverlayed(id) return world.lit and world.lit[id] or false end
C_Secrets = { ShouldAurasBeSecret = function() return world.aurasHidden or false end }
C_UnitAuras = { GetAuraDataBySpellName = function(unit, name)
    assert(not world.aurasHidden, "auras asked while hidden")
    local on
    if name == "Hunter's Mark" then on = world.marked elseif name == "Serpent Sting" then on = world.stung end
    local seen = world.auras and world.auras[name]
    if seen then return { expirationTime = now + seen, duration = 30, applications = world.stacks and world.stacks[name] or 0 } end
    return on and { expirationTime = now + 60 } or nil
end }
function GetNumShapeshiftForms() return world.forms and #world.forms or 0 end
function GetShapeshiftFormInfo(index) return 1, world.form == index, true, world.forms[index] end
switchedOff, reloads = {}, 0
function ReloadUI() reloads = reloads + 1 end
C_AddOns = {
    GetAddOnMetadata = function() return "0.1.0" end,
    IsAddOnLoaded = function(name) return OTHERS ~= nil and OTHERS:find(name, 1, true) ~= nil end,
    DisableAddOn = function(name, character) switchedOff[name] = character or "everyone" end,
    LoadAddOn = function(name)
        local toc = io.open(ROOT .. "/" .. name .. "/" .. name .. ".toc")
        if not toc then return false, "MISSING" end
        toc:close()
        local space = {}
        for line in io.lines(ROOT .. "/" .. name .. "/" .. name .. ".toc") do
            local file = line:match("^(%S+%.lua)%s*$")
            if file then assert(loadfile(ROOT .. "/" .. name .. "/" .. file))(name, space) end
        end
        return true
    end,
}
function UnitClass() return "Class", CLASS or "HUNTER" end
function UnitExists(u)
    if u == "target" then return not world.notarget end
    if u == "boss1" then return world.bossFrame or false end
    return world.units[u] ~= nil
end
function UnitCanAttack() return true end
function UnitIsDeadOrGhost(u) return u == "player" and world.dead or false end
function UnitAffectingCombat() if world.hide then return SECRET end return true end
function UnitClassification() return world.rank or "normal" end
function UnitIsBossMob() return world.bossMob or false end
function UnitLevel() return world.level or 60 end
function UnitGUID(unit) if unit == "player" then return "Player-1-0A" end return SECRET end
function UnitThreatSituation() return world.threat end
function GetNumGroupMembers() return world.members or (world.group and 2) or 0 end
function UnitIsUnit(a, b)
    if world.hide or (a == "targettarget" and world.instance) then return SECRET end
    if a == "targettarget" then return world.chased or false end
    return world.plate == b
end
function UnitPower(_, kind)
    if world.hide then return SECRET end
    if kind == 4 then return world.combo or 0 end
    return kind == 1 and world.rage or kind == 3 and world.energy or kind == 0 and world.mana or 100
end
function UnitHealth(unit) if unit == "target" then return world.health or SECRET end return 100 end
function UnitHealthMax() return 100 end
function UnitPowerMax() return 100 end
function UnitCastingInfo() return nil end
function UnitChannelInfo() return nil end
function InCombatLockdown() return world.fighting or false end
function IsInInstance() return world.instance ~= nil, world.instance or "none" end
IsInGroup = nil
-- world.trinkets[slot] = { item, spell, name, start, length }; hidden = true keeps the cooldown from the addon
function GetInventoryItemID(_, slot) local t = world.trinkets and world.trinkets[slot] return t and t.item end
function GetInventoryItemTexture(_, slot) return "trinket" .. slot end
function GetInventoryItemCooldown(_, slot)
    local t = world.trinkets and world.trinkets[slot]
    if not t then return 0, 0, 1 end
    if t.hidden then return SECRET, SECRET, 1 end
    return t.start or 0, t.length or 0, 1
end
C_Item = {
    GetItemSpell = function(item)
        for _, t in pairs(world.trinkets or {}) do
            if t.item == item and t.spell then return "Use: " .. t.name, t.spell end
        end
    end,
    GetItemNameByID = function(item)
        for _, t in pairs(world.trinkets or {}) do if t.item == item then return t.name end end
    end,
    GetItemIconByID = function(item) return "icon" .. item end,
}
function HasAction(slot) return world.bar[slot] ~= nil end
function GetActionInfo(slot) local a = world.bar[slot] return a[1], a[2], a[3] end
function GetMacroSpell(index) return world.macros and world.macros[index] end
