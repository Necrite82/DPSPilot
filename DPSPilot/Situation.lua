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

function DP.CooldownMode()
    return DP.db[SETTING[DP.Situation()]]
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
