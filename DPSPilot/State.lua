-- Clocks of our own for what the client hides in a fight: cooldowns, shared cooldowns, buffs and debuffs, the global
-- cooldown. Each one starts when a cast of the player succeeds, which the client always tells.
local _, DP = ...
local Call, Read = DP.Call, DP.Read

local GCD = 1.5
local AURA = 12 -- seconds a buff or debuff is taken to last until its real length has been seen once
local cooldowns, groups, auras, stacks, plates = {}, {}, {}, {}, {}
local swings, lastCast = {}, {}
local slots, totems, recent = {}, {}, nil

local function IsTotem(name)
    return totems[name] or name:lower():find("totem", 1, true) ~= nil
end
local gcdEnds, fightStart = 0, nil
local byName

local forget = DP.ForgetSpells
function DP.ForgetSpells()
    forget()
    byName = nil
end

local function KeyOf(name)
    if not byName then
        byName = {}
        for key in pairs(DP.spells) do
            local own = DP.Name(key)
            if own then byName[own] = key end
        end
    end
    return byName[name]
end

-- Not for spells on a shared cooldown: the client shows the one of the spell cast last, their group clock has it right.
function DP.Learn(key, length)
    local name = DP.Name(key)
    local shared = DP.module and DP.module.shared and DP.module.shared[key]
    if name and DP.db and not shared then DP.db.learned[name] = length end
end

function DP.OwnCooldown(key)
    local name = DP.Name(key)
    local ends = name and cooldowns[name] or 0
    local share = DP.module and DP.module.shared and DP.module.shared[key]
    if share then ends = math.max(ends, groups[share[1]] or 0) end
    return math.max(0, ends - GetTime())
end

function DP.GroupLeft(group)
    return math.max(0, (groups[group] or 0) - GetTime())
end

function DP.GCD()
    local info = Call(C_Spell and C_Spell.GetSpellCooldown, 61304)
    if type(info) == "table" then
        local start, length = Read(info.startTime), Read(info.duration)
        if type(start) == "number" and type(length) == "number" then return math.max(0, start + length - GetTime()) end
    end
    return math.max(0, gcdEnds - GetTime())
end

function DP.OwnGCD()
    return math.max(0, gcdEnds - GetTime())
end

function DP.InFight()
    return fightStart ~= nil
end

function DP.FightTime()
    return fightStart and GetTime() - fightStart or 0
end

-- The target under every name we can give it. Its GUID is often hidden, its nameplate is not; "target" alone only
-- holds until the next target.
local function TargetKeys()
    local keys = { "target" }
    local guid = Call(UnitGUID, "target")
    if type(guid) == "string" then keys[#keys + 1] = guid end
    for unit in pairs(plates) do
        if Call(UnitIsUnit, "target", unit) == true then keys[#keys + 1] = unit end
    end
    return keys
end

local function Keys(unit)
    return unit == "player" and { "player" } or TargetKeys()
end

local function Put(unit, key, ends)
    for _, name in ipairs(Keys(unit)) do
        auras[name] = auras[name] or {}
        auras[name][key] = ends
    end
end

-- How long an effect lasts: given by the module, seen on the unit once, or a guess.
local function Length(def, key)
    if def[1] then return def[1] end
    local name = DP.Name(def.spell or key)
    return name and DP.db.lengths[name] or AURA
end

-- Is the buff or debuff up, and for how long. Read from the client while it shows auras, from our clock otherwise.
function DP.Aura(key)
    local def = DP.module and DP.module.auras and DP.module.auras[key]
    if not def then return false end
    local unit, now = def.unit or "target", GetTime()
    if not DP.AurasHidden() then
        local name = DP.Name(def.spell or key)
        local on, ends, count, length = false, nil, nil, nil
        if name then on, ends, count, length = DP.ReadAura(unit, name, not def.any, DP.Spell(def.spell or key)) end
        if on ~= nil then
            DP.seen.aura = "values"
            if length then DP.db.lengths[name] = length end
            Put(unit, key, on and (ends or now + Length(def, key)) or nil)
            return on, on and ends and ends - now or nil, on and (type(count) == "number" and count > 0 and count or 1) or 0
        end
    end
    DP.seen.aura = "clock"
    local best = 0
    for _, name in ipairs(Keys(unit)) do
        local ends = auras[name] and auras[name][key]
        if ends and ends > best then best = ends end
    end
    local count = stacks[key]
    return best > now, best > now and best - now or nil, best > now and (count and count[1] or 1) or 0
end

function DP.AuraLength(key)
    local def = DP.module and DP.module.auras and DP.module.auras[key]
    return def and Length(def, key) or AURA
end

function DP.NoteCast(spellID)
    spellID = Read(spellID)
    local module = DP.module
    if not spellID or not module then return end
    local name = Call(C_Spell and C_Spell.GetSpellName, spellID)
    if name then
        DP.NoteForm(name)
        if IsTotem(name) then recent = { name, GetTime() } end
    end
    local key = name and KeyOf(name)
    if not key then return end
    DP.seen.cast = true
    local now = GetTime()
    lastCast[key] = now
    local length = DP.CooldownLength(key)
    if length > GCD then cooldowns[name] = now + length end
    local share = module.shared and module.shared[key]
    if share then groups[share[1]] = now + share[2] end
    if not (module.offGCD and module.offGCD[key]) then gcdEnds = now + GCD end
    for aura, def in pairs(module.auras or {}) do
        if (def.spell or aura) == key then
            -- every cast while it runs is one more stack, as far as we can tell
            local count = stacks[aura]
            local running = count and count[2] > now
            stacks[aura] = { math.min(5, running and count[1] + 1 or 1), now + Length(def, aura) }
            Put(def.unit or "target", aura, now + Length(def, aura))
        end
    end
    for _, aura in ipairs(module.ends and module.ends[key] or {}) do Put("player", aura, nil) end
    if module.OnCast then module.OnCast(key, now) end
end

function DP.NoteSwing(duration, kind)
    duration, kind = Read(duration), Read(kind)
    if type(kind) ~= "number" or type(duration) ~= "number" or duration <= 0 then return end
    DP.seen.swing = true
    local module = DP.module
    for name, value in pairs(DP.swing) do
        if value == kind then
            swings[name] = { GetTime(), duration }
            if module and module.OnSwing then module.OnSwing(name, GetTime()) end
        end
    end
end

-- seconds since the last swing of that hand, seconds until the next one, length of a swing
function DP.Swing(name)
    local last = swings[name]
    if not last then return 999, 0, 0 end
    local now = GetTime()
    return now - last[1], math.max(0, last[1] + last[2] - now), last[2]
end

function DP.FightStarts()
    fightStart = GetTime()
    if DP.module and DP.module.OnFight then DP.module.OnFight(true) end
end

function DP.FightEnds()
    fightStart = nil
    DP.FightOver()
    if DP.module and DP.module.OnFight then DP.module.OnFight(false) end
end

function DP.PlateShown(unit)
    unit = Read(unit)
    if type(unit) == "string" then plates[unit] = true end
end

function DP.PlateHidden(unit)
    unit = Read(unit)
    if type(unit) ~= "string" then return end
    plates[unit] = nil
    auras[unit] = nil
end

function DP.TargetChanged()
    auras.target = nil
end

-- Enemies by their visible nameplates: how many stand in reach of the spell, how many fight.
function DP.Enemies(key)
    local near, fighting = 0, 0
    for unit in pairs(plates) do
        if DP.Enemy(unit) then
            if DP.InRange(key, unit) == true then near = near + 1 end
            if Call(UnitAffectingCombat, unit) == true then fighting = fighting + 1 end
        end
    end
    return near, fighting
end

-- Totems stand in four slots: fire, earth, water, air. Outside of fights the game says what stands where and for how
-- long. In a fight it only says that a slot changed: the totem cast right before that is the one standing there.
function DP.KnownTotem(name)
    totems[name] = true
end

function DP.NoteTotem(slot)
    slot = Read(slot)
    if type(slot) ~= "number" then return end
    if recent and GetTime() - recent[2] <= .5 then
        slots[slot] = recent
    else
        -- false: we know it is empty. nil would mean we never heard of the slot.
        slots[slot] = false
    end
end

-- Seconds the totem in a slot still stands. hints: spell name to the seconds it lasts, for totems not yet seen.
function DP.TotemLeft(slot, hints)
    local now = GetTime()
    if slot then
        local ok, have, shown, start, length, _, _, spell = pcall(GetTotemInfo, slot)
        have = Read(have)
        if ok and type(have) == "boolean" then
            if not have then
                slots[slot] = nil
                return 0
            end
            start, length = Read(start), Read(length)
            if type(start) == "number" and type(length) == "number" then
                local name = Read(spell) and Call(C_Spell and C_Spell.GetSpellName, Read(spell)) or Read(shown)
                if type(name) == "string" then
                    DP.db.lengths[name] = length
                    slots[slot] = { name, start }
                end
                return math.max(0, start + length - now)
            end
        end
        local standing = slots[slot]
        if standing then
            return math.max(0, standing[2] + (DP.db.lengths[standing[1]] or hints[standing[1]] or 120) - now)
        elseif standing == false then
            return 0
        end
    end
    -- no word about the slot at all: the totem of this element cast last
    local latest, left = 0, 0
    for name, seconds in pairs(hints) do
        local at = lastCast[name]
        if at and at > latest then
            latest = at
            left = at + (DP.db.lengths[name] or seconds) - now
        end
    end
    return math.max(0, left)
end

function DP.Fighting()
    local count = 0
    for unit in pairs(plates) do
        if DP.Enemy(unit) and Call(UnitAffectingCombat, unit) == true then count = count + 1 end
    end
    return math.max(1, count)
end

function DP.CountPlates()
    local count = 0
    for _ in pairs(plates) do count = count + 1 end
    return count
end
