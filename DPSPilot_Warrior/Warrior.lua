-- Warrior rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent

DP.RegisterLists("WARRIOR", {
    title = german and "Krieger" or "Warrior",
    note = german and "Automatisch: Schildschlag gelernt heißt Schutz, Blutdurst heißt Furor (nach Waffen), sonst Waffen."
        or "Automatic: Shield Slam learned means Protection, Bloodthirst means Fury (by weapons), Arms otherwise.",
    lists = {
        { key = "arms", label = german and "Waffen" or "Arms", apl = ns.lists.arms },
        { key = "fury", label = german and "Furor, zwei Waffen" or "Fury, two weapons", apl = ns.lists.fury },
        { key = "fury2h", label = german and "Furor, Zweihand" or "Fury, two-hander", apl = ns.lists.fury2h },
        { key = "protection", label = german and "Schutz" or "Protection", apl = ns.lists.protection },
    },
    -- Death Wish, Recklessness, Retaliation. Bloodrage, Berserker Rage, Reckless Swings and the shields belong to the rotation.
    cooldowns = { [12328] = true, [1719] = true, [20230] = true, [2687] = false, [18499] = false, [1329555] = false,
        [871] = false, [12975] = false },
    -- on the way up: the shout, what the game only offers for a moment, then the strikes
    leveling = {
        { 6673, buff = true }, -- Battle Shout
        { 5308 }, -- Execute
        { 7384 }, -- Overpower
        { 6572 }, -- Revenge
        { 12294 }, -- Mortal Strike
        { 23881 }, -- Bloodthirst
        { 772, dot = true }, -- Rend
        { 78 }, -- Heroic Strike
    },
    Pick = function()
        if Has(23922) then return "protection" end
        if Has(23881) then return DP.DualWield() and "fury" or "fury2h" end
        return "arms"
    end,
})
