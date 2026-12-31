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
    -- On the way up, one list for all three stances: the game only lets through what the stance can do. What makes
    -- rage sits low, so it comes up when nothing above can be paid. Heroic Strike and Cleave stay away while a
    -- strike above waits for rage. Recklessness and Retaliation are left out: too long a cooldown for a mob.
    leveling = {
        { 12328 }, -- Death Wish
        { 402927 }, -- Victory Rush
        { 7384 }, -- Overpower
        { 6572 }, -- Revenge
        { 5308 }, -- Execute
        { 6673, buff = true }, -- Battle Shout
        { 12292, targets = 2 }, -- Sweeping Strikes
        { 1240193, knows = 12862 }, -- Slam with Improved Slam
        { 12294 }, -- Mortal Strike
        { 23881 }, -- Bloodthirst
        { 23922 }, -- Shield Slam
        { 1680 }, -- Whirlwind
        { 1310222 }, -- Spearing Strike
        { 772, dot = true }, -- Rend
        { 18499, knows = 20500 }, -- Berserker Rage with Improved Berserker Rage
        { 2687 }, -- Bloodrage
        { 845, targets = 2, dump = true, swing = true }, -- Cleave
        { 78, dump = true, swing = true }, -- Heroic Strike
    },
    Pick = function()
        if Has(23922) then return "protection" end
        if Has(23881) then return DP.DualWield() and "fury" or "fury2h" end
        return "arms"
    end,
})
