-- Boss, trash or solo: decides what happens with the cooldowns.
local _, DP = ...
local Call, L = DP.Call, DP.L

local ORDER = { "auto", "boss", "trash", "solo" }
local SETTING = { boss = "cdBoss", trash = "cdTrash", solo = "cdSolo" }
local encounter, bossSeen = false, false

function DP.NoteEncounter(running)
    encounter = running
end

local function BossTarget()
    if not DP.Enemy("target") then return false end
    if Call(UnitClassification, "target") == "worldboss" then return true end
    if Call(UnitIsBossMob, "target") == true then return true end
    -- the skull: too far above the player to show a level
    return Call(UnitLevel, "target") == -1
end

function DP.Detect()
    if encounter or Call(UnitExists, "boss1") == true or BossTarget() then
        -- stays a boss fight when the target changes to an add
        bossSeen = DP.InFight()
        return "boss"
    end
    if bossSeen and DP.InFight() then return "boss" end
    local ok, inside, kind = pcall(IsInInstance)
    if ok and inside == true and (kind == "party" or kind == "raid" or kind == "scenario") then return "trash" end
    if DP.Grouped() then return "trash" end
    return "solo"
end

function DP.FightOver()
    bossSeen = false
end

-- second value: chosen by hand
function DP.Situation()
    local fixed = DP.db.situation
    if fixed ~= "auto" then return fixed, true end
    return DP.Detect(), false
end

-- what the situation says for all cooldowns of the rotation in use that have no choice of their own
function DP.CooldownMode(situation, profile)
    local key = SETTING[situation or DP.Situation()]
    return (profile or DP.Profile())[key] or DP.db[key]
end

-- what a setting is kept under: the number of the spell, or the item for a trinket
local function Id(key)
    -- looks into the slots again if the equipment changed
    DP.TrinketList()
    local trinket = DP.trinkets[key]
    return trinket and "item:" .. trinket.item or DP.spells and DP.spells[key]
end

-- One cooldown can go its own way: set for the spell, or else what the situation says for all of them. A trinket
-- follows nothing: it is only suggested once the player asked for it.
local function Unset(key, situation, profile)
    return DP.trinkets[key] and "hidden" or DP.CooldownMode(situation, profile)
end

function DP.SpellMode(key, situation, profile)
    situation, profile = situation or DP.Situation(), profile or DP.Profile()
    local own = profile.cds[Id(key)]
    return own and own[situation] or Unset(key, situation, profile)
end

function DP.SetSpellMode(key, situation, mode)
    local id = Id(key)
    if not id then return end
    local profile = DP.Profile()
    local own = profile.cds[id] or {}
    own[situation] = mode ~= Unset(key, situation, profile) and mode or nil
    profile.cds[id] = next(own) and own or nil
    DP.SyncMenus()
end

-- the same for every cooldown of a situation; trinkets keep what was chosen for them
function DP.SetCooldownMode(situation, mode)
    local profile = DP.Profile()
    for id, own in pairs(profile.cds) do
        if type(id) == "number" then
            own[situation] = nil
            if not next(own) then profile.cds[id] = nil end
        end
    end
    DP.Set(SETTING[situation], mode)
end

function DP.SituationText()
    local now, fixed = DP.Situation()
    return fixed and L.forced:format(L[now]) or L[now], now
end

function DP.SetSituation(value)
    DP.Set("situation", value)
    DP.Say(L.situation, value == "auto" and L.auto .. " (" .. L[DP.Detect()] .. ")" or DP.SituationText())
    DP.Say(L.cdsNow, L[DP.Situation()], L[DP.CooldownMode()])
end

function DP.NextSituation()
    local at = 1
    for index, value in ipairs(ORDER) do
        if value == DP.db.situation then at = index end
    end
    DP.SetSituation(ORDER[at % #ORDER + 1])
end
