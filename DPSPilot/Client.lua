-- Every question to the game goes through here. In a fight the client hides many values: a hidden value comes back
-- as nil, never as a wrong number, and the caller decides what to do without it.
local _, DP = ...

local GCD = 1.5

local function Read(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return value
end
DP.Read = Read

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return Read(value) end
end
DP.Call = Call

local function Method(object, name, ...)
    if object == nil then return nil end
    local ok, value = pcall(function(...) return object[name](object, ...) end, ...)
    if ok then return Read(value) end
end

-- which way an answer came: shown by /dpp test
DP.seen = {}

DP.spells = {}
DP.trinkets = {}
local known, names, cooling = {}, {}, {}
local talents, lastForm
local forms = {}

function DP.ForgetSpells()
    known, names, talents = {}, {}, nil
end

function DP.Name(key)
    local trinket = DP.trinkets[key]
    if trinket then return trinket.name end
    local name = names[key]
    if name == nil then
        name = Call(C_Spell and C_Spell.GetSpellName, DP.spells[key]) or false
        names[key] = name
    end
    return name or nil
end

-- The rank the character has: asked by name, the client answers with that one. Nil when not learned.
function DP.Spell(key)
    local id = known[key]
    if id == nil then
        local name = DP.Name(key)
        local info = name and Call(C_Spell and C_Spell.GetSpellInfo, name)
        id = type(info) == "table" and Read(info.spellID) or false
        known[key] = id
    end
    return id or nil
end

-- the picture of a spell, or of a trinket
function DP.Icon(key)
    local trinket = DP.trinkets[key]
    if trinket then return trinket.icon or 134400 end
    local id = DP.Spell(key) or DP.spells[key]
    return id and Call(C_Spell and C_Spell.GetSpellTexture, id) or 134400
end

function DP.Known(key)
    return DP.Spell(key) ~= nil
end

function DP.Usable(key)
    local id = DP.Spell(key)
    if not id or not (C_Spell and C_Spell.IsSpellUsable) then return false, false end
    local ok, usable, noPower = pcall(C_Spell.IsSpellUsable, id)
    if not ok then return false, false end
    return Read(usable) == true, Read(noPower) == true
end

-- Seconds until the spell is off cooldown, the global cooldown not counted.
function DP.Cooldown(key)
    local id = DP.Spell(key)
    if not id then return nil end
    local info = Call(C_Spell and C_Spell.GetSpellCooldown, id)
    if type(info) == "table" then
        local start, length = Read(info.startTime), Read(info.duration)
        if type(start) == "number" and type(length) == "number" then
            DP.seen.cooldown = "values"
            if length <= GCD then return 0 end
            DP.Learn(key, length)
            return math.max(0, start + length - GetTime())
        end
    end
    -- the numbers are hidden, "running or not" never is
    local active = type(info) == "table" and Read(info.isActive)
    if active == false then
        DP.seen.cooldown = "flag"
        cooling[key] = nil
        return 0
    end
    local object = Call(C_Spell and C_Spell.GetSpellCooldownDuration, id, true)
    local zero = Method(object, "IsZero")
    if type(zero) == "boolean" then
        DP.seen.cooldown = "object"
        if zero then return 0 end
        local left = Method(object, "GetRemainingDuration")
        if type(left) == "number" then return math.max(0, left) end
        left = DP.OwnCooldown(key)
        return left > 0 and left or 1
    end
    local own = DP.OwnCooldown(key)
    if active == true then
        DP.seen.cooldown = "flag"
        if own > 0 then return own end
        -- The global cooldown runs on every spell. During it, a spell counts as cooling only if it already was before.
        if Read(info.isOnGCD) == true or DP.OwnGCD() > 0 then return cooling[key] and 1 or 0 end
        cooling[key] = true
        return 1
    end
    DP.seen.cooldown = "clock"
    return own
end

function DP.CooldownLength(key)
    local name, id = DP.Name(key), DP.Spell(key)
    local learned = name and DP.db and DP.db.learned[name]
    if learned then return learned end
    local base = id and Call(GetSpellBaseCooldown, id)
    return type(base) == "number" and base / 1000 or 0
end

function DP.Power(kind)
    local index = Enum and Enum.PowerType and Enum.PowerType[kind]
    local value = Call(UnitPower, "player", index)
    DP.seen["power" .. kind] = type(value) == "number"
    return type(value) == "number" and value or nil
end

-- For /dpp test: how the client treats a kind of power, and why a buff or debuff can or cannot be read.
function DP.PowerProbe(kind)
    local index = Enum and Enum.PowerType and Enum.PowerType[kind]
    local level = Call(C_Secrets and C_Secrets.GetPowerTypeSecrecy, index)
    local hidden = Call(C_Secrets and C_Secrets.ShouldUnitPowerBeSecret, "player", index)
    return ("%s=%s/%s"):format(kind, tostring(level), tostring(hidden))
end

function DP.AuraProbe(unit, name, id)
    local hidden = Call(C_Secrets and C_Secrets.ShouldSpellAuraBeSecret, id)
    local level = Call(C_Secrets and C_Secrets.GetSpellAuraSecrecy, id)
    local read = "no function"
    if C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName then
        local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, name, unit == "player" and "HELPFUL" or "HARMFUL")
        if not ok then
            read = "error " .. tostring(aura)
        elseif issecretvalue and issecretvalue(aura) then
            read = "secret"
        else
            read = type(aura) == "table" and "found" or "none"
        end
    end
    return ("%s: level=%s hidden=%s read=%s"):format(name, tostring(level), tostring(hidden), read)
end

function DP.PowerPercent(kind)
    local index = Enum and Enum.PowerType and Enum.PowerType[kind]
    local now, most = DP.Power(kind), Call(UnitPowerMax, "player", index)
    if now and type(most) == "number" and most > 0 then return now / most * 100 end
end

function DP.Enemy(unit)
    return Call(UnitExists, unit) == true and Call(UnitCanAttack, "player", unit) == true
        and Call(UnitIsDeadOrGhost, unit) ~= true
end

-- true, false, or nil when no check could be made
function DP.InRange(key, unit)
    local id = DP.Spell(key) or DP.spells[key]
    return Call(C_Spell and C_Spell.IsSpellInRange, id, unit or "target")
end

local swing = { main = 0, off = 1, ranged = 2 }
if Enum and Enum.PlayerSwingType then
    swing.main = Enum.PlayerSwingType.MainHand or 0
    swing.off = Enum.PlayerSwingType.OffHand or 1
    swing.ranged = Enum.PlayerSwingType.Ranged or 2
end
DP.swing = swing

-- Auto attack range of the weapon, for the target only. The spell stands in when the client gives no answer.
function DP.SwingRange(kind, key, unit)
    if (unit or "target") == "target" and C_SwingTimer then
        local native = Call(C_SwingTimer.IsTargetWithinSwingRange, swing[kind])
        if type(native) == "boolean" then return native end
    end
    return DP.InRange(key, unit)
end

function DP.Queued(key)
    return Call(C_Spell and C_Spell.IsCurrentSpell, DP.Name(key)) == true
end

function DP.Casting()
    local name = Call(UnitCastingInfo, "player") or Call(UnitChannelInfo, "player")
    return name
end

function DP.DualWield()
    local off = Call(C_PaperDollInfo and C_PaperDollInfo.OffhandHasWeapon)
    if type(off) == "boolean" then return off end
    if type(UnitAttackSpeed) == "function" then
        local ok, _, speed = pcall(UnitAttackSpeed, "player")
        speed = ok and Read(speed)
        return type(speed) == "number" and speed > 0
    end
    return false
end

-- The target attacks the player. In instances the client hides who targets whom, the threat state stays open.
function DP.Tanking()
    local mine = Call(UnitIsUnit, "targettarget", "player")
    if type(mine) == "boolean" then return mine end
    local threat = Call(UnitThreatSituation, "player", "target")
    return type(threat) == "number" and threat >= 2
end

function DP.Grouped()
    if Call(IsInGroup) == true then return true end
    local members = Call(GetNumGroupMembers)
    return type(members) == "number" and members > 0
end

function DP.AurasHidden()
    local hidden = Call(C_Secrets and C_Secrets.ShouldAurasBeSecret)
    if type(hidden) == "boolean" then return hidden end
    return Call(InCombatLockdown) == true
end

-- A buff or debuff as the client shows it. Only asked while auras are open: a hidden one looks like a missing one.
function DP.ReadAura(unit, name, mine, id)
    if not (C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName) then return nil end
    -- single spells can be hidden while the rest is open: the client then answers as if it were not there
    if id and Call(C_Secrets and C_Secrets.ShouldSpellAuraBeSecret, id) == true then return nil end
    local filter = unit == "player" and "HELPFUL" or (mine and "HARMFUL|PLAYER" or "HARMFUL")
    local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, name, filter)
    if not ok or (issecretvalue and issecretvalue(aura)) then return nil end
    if type(aura) ~= "table" then return false end
    local ends, length = Read(aura.expirationTime), Read(aura.duration)
    return true, type(ends) == "number" and ends > 0 and ends or nil, Read(aura.applications),
        type(length) == "number" and length > 0 and length or nil
end

-- Stances, forms and stealth are no auras to ask for: the stance bar knows them. Nil when the name is none of them.
function DP.Form(name)
    local count = Call(GetNumShapeshiftForms)
    if type(count) ~= "number" then return nil end
    local clear, now = true, false
    for index = 1, count do
        local ok, _, active, _, spell = pcall(GetShapeshiftFormInfo, index)
        spell, active = ok and Read(spell), Read(active)
        local own = spell and Call(C_Spell and C_Spell.GetSpellName, spell)
        if own then forms[own] = true end
        if not ok or not own or type(active) ~= "boolean" then
            clear = false
        elseif active then
            now = own
        end
    end
    if not forms[name] then return nil end
    -- a clear answer is kept for the time the game hides it; a cast of a stance changes it then
    if clear then lastForm = now end
    if lastForm == nil then return nil end
    return lastForm == name
end

function DP.NoteForm(name)
    if forms[name] then lastForm = name end
end

-- off cooldown, whether or not rage, mana or stance allow the cast right now
function DP.Cool(key)
    return DP.Known(key) and (DP.Cooldown(key) or 1) <= 0
end

-- Talents by the spell they teach. Forever keeps all three trees in one trait tree.
local function Talents()
    talents = {}
    local api = C_Traits
    local config = Call(C_ClassTalents and C_ClassTalents.GetActiveConfigID)
    local info = api and type(config) == "number" and Call(api.GetConfigInfo, config)
    for _, tree in ipairs(type(info) == "table" and info.treeIDs or {}) do
        for _, id in ipairs(Call(api.GetTreeNodes, tree) or {}) do
            local node = Call(api.GetNodeInfo, config, id)
            local rank = type(node) == "table" and math.max(tonumber(Read(node.ranksPurchased)) or 0, tonumber(Read(node.activeRank)) or 0)
            if type(rank) == "number" and rank > 0 then
                local taken = node.entryIDsWithCommittedRanks
                local entry = Read(taken and taken[1] or node.activeEntry and node.activeEntry.entryID)
                local about = entry and Call(api.GetEntryInfo, config, entry)
                local definition = type(about) == "table" and Call(api.GetDefinitionInfo, about.definitionID)
                local spell = type(definition) == "table" and Read(definition.spellID)
                if spell then
                    talents[spell] = rank
                    local name = Call(C_Spell and C_Spell.GetSpellName, spell)
                    if name then talents[name] = rank end
                end
            end
        end
    end
end

-- "spell:rank" of every talent taken, for a report
function DP.TalentList()
    if not talents then Talents() end
    local list = {}
    for id, rank in pairs(talents) do
        if type(id) == "number" then list[#list + 1] = id .. ":" .. rank end
    end
    table.sort(list)
    return table.concat(list, " ")
end

-- points in a talent; all of them when the talent is known but the tree cannot be read
function DP.TalentRank(id)
    if not talents then Talents() end
    local name = Call(C_Spell and C_Spell.GetSpellName, id)
    local rank = talents[id] or (name and talents[name])
    if rank then return rank end
    return DP.Talent(id) and 5 or 0
end

function DP.Talent(id)
    if not talents then Talents() end
    local name = Call(C_Spell and C_Spell.GetSpellName, id)
    if talents[id] or (name and talents[name]) then return true end
    if Call(IsPlayerSpell, id) == true then return true end
    local info = name and Call(C_Spell and C_Spell.GetSpellInfo, name)
    return type(info) == "table"
end

function DP.CastTime(key)
    local id = DP.Spell(key) or DP.spells[key]
    local info = id and Call(C_Spell and C_Spell.GetSpellInfo, id)
    local time = type(info) == "table" and Read(info.castTime)
    return type(time) == "number" and time / 1000 or 0
end

-- The game lights the button of a spell when a proc is waiting for it.
function DP.Lit(key)
    local id = DP.Spell(key)
    if not id then return false end
    local lit = Call(C_SpellActivationOverlay and C_SpellActivationOverlay.IsSpellOverlayed, id)
    if lit == nil then lit = Call(IsSpellOverlayed, id) end
    return Read(lit) == true
end

-- A spell with a cast time that goes off at once right now, as Lightning Bolt does with a full Maelstrom Weapon.
-- The cast time says so where the game shows it; the glow on the button is the second witness.
function DP.Instant(key)
    local id = DP.Spell(key)
    if not id then return false end
    local info = Call(C_Spell and C_Spell.GetSpellInfo, id)
    local time = type(info) == "table" and Read(info.castTime)
    if type(time) == "number" and time <= 0 then return true end
    return DP.Lit(key)
end

-- For the test: the cast time as the client hands it out, "hidden" when it is kept from us.
function DP.CastProbe(key)
    local id = DP.Spell(key)
    local ok, info = pcall(C_Spell.GetSpellInfo, id)
    if not ok or type(info) ~= "table" then return "?" end
    local time = info.castTime
    if time == nil then return "none" end
    time = Read(time)
    return type(time) == "number" and ("%.1f"):format(time / 1000) or "hidden"
end

function DP.LitProbe()
    return (C_SpellActivationOverlay and C_SpellActivationOverlay.IsSpellOverlayed or IsSpellOverlayed) ~= nil
end

-- The cast time is readable and no longer than this: a proc shortened it, or took it away.
function DP.CastWithin(key, seconds)
    local id = DP.Spell(key)
    local info = id and Call(C_Spell and C_Spell.GetSpellInfo, id)
    local time = type(info) == "table" and Read(info.castTime)
    return type(time) == "number" and time / 1000 <= seconds
end

function DP.Cost(key)
    local id = DP.Spell(key) or DP.spells[key]
    local list = id and Call(C_Spell and C_Spell.GetSpellPowerCost, id)
    local cost = type(list) == "table" and type(list[1]) == "table" and Read(list[1].cost)
    return type(cost) == "number" and cost or 0
end

function DP.HealthPercent(unit)
    local now, most = Call(UnitHealth, unit), Call(UnitHealthMax, unit)
    if type(now) == "number" and type(most) == "number" and most > 0 then return now / most end
end
