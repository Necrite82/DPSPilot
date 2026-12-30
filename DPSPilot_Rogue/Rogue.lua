-- Rogue rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent

DP.RegisterLists("ROGUE", {
    title = german and "Schurke" or "Rogue",
    note = german and "Eine Liste für alle Bäume. Sie fragt selbst nach deinen Talenten."
        or "One list for all trees. It asks for your talents itself.",
    lists = { { key = "default", label = german and "Standard" or "Default", apl = ns.lists.default } },
    -- Blade Flurry, Adrenaline Rush, Cold Blood, Preparation, Vanish. Premeditation, Death Mark and Shank belong to the rotation.
    cooldowns = { [13877] = true, [13750] = true, [14177] = true, [14185] = true, [1857] = true, [14183] = false,
        [1325756] = false, [1329283] = false },
    -- on the way up
    leveling = {
        { 5171, buff = true, combo = 2 }, -- Slice and Dice
        { 2098, combo = 4 }, -- Eviscerate
        { 14251 }, -- Riposte
        { 1752 }, -- Sinister Strike
    },
    Pick = function() return "default" end,
})
