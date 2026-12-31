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
    -- On the way up. Finishers from four points, Slice and Dice from the two or three that are left over. Sinister
    -- Strike stays away while Mutilate or Hemorrhage wait for energy; Shank comes last, when energy is short.
    -- Backstab and Ambush are left out: where the rogue stands cannot be read.
    leveling = {
        { 14251 }, -- Riposte
        { 1833 }, -- Cheap Shot
        { 13877 }, -- Blade Flurry
        { 703, dot = true, knows = 14082 }, -- Garrote with Dirty Deeds
        { 1316709, combo = 4 }, -- Death Mark
        { 14177, combo = 4 }, -- Cold Blood ahead of the finisher
        { 2098, combo = 4 }, -- Eviscerate
        { 14183, below = 4 }, -- Premeditation
        { 5171, buff = true, combo = 2 }, -- Slice and Dice
        { 14278 }, -- Ghostly Strike
        { 399956 }, -- Mutilate
        { 16511 }, -- Hemorrhage
        { 1752, dump = true }, -- Sinister Strike
        { 13750 }, -- Adrenaline Rush
        { 1329283 }, -- Shank
    },
    Pick = function() return "default" end,
})
