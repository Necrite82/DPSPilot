-- Warlock rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent

-- names as the game has them, in its language
local function Name(id, english)
    return DP.Call(C_Spell and C_Spell.GetSpellName, id) or english
end

DP.RegisterLists("WARLOCK", {
    title = german and "Hexenmeister" or "Warlock",
    note = (german and "Automatisch: %s heißt Gebrechen, %s oder %s heißt Zerstörung, %s heißt Dämonologie."
        or "Automatic: %s means Affliction, %s or %s means Destruction, %s means Demonology."):format(Name(1316697, "Wrack"),
        Name(17962, "Conflagrate"), Name(412758, "Incinerate"), Name(1293695, "Demonic Brand")),
    lists = {
        { key = "affliction", label = german and "Gebrechen" or "Affliction", apl = ns.lists.affliction },
        { key = "demoFire", label = german and "Dämonologie, Feuer" or "Demonology, fire", apl = ns.lists.demoFire },
        { key = "demoShadow", label = german and "Dämonologie, Schatten" or "Demonology, shadow", apl = ns.lists.demoShadow },
        { key = "destruction", label = german and "Zerstörung" or "Destruction", apl = ns.lists.destruction },
    },
    -- Amplify Curse. Bane of Doom has a long cooldown but is a DoT; Death Coil belongs to the rotation.
    cooldowns = { [18288] = true, [603] = false, [17926] = false },
    -- On the way up. Shadow Bolt is weak for its mana here, so every DoT goes on first; the filler follows the tree.
    -- Conflagrate and Shadowburn wait for all five points in Shadow and Flame: before that the one eats Immolate
    -- and the other a soul shard.
    leveling = {
        { 686, instant = true }, -- Shadow Bolt made instant by Nightfall
        { 6353, glow = true }, -- Soul Fire while Decimation lights it
        { 348, dot = true }, -- Immolate
        { 1293817, on = 348, rank = { 426316, 5 } }, -- Conflagrate
        { 17877, knows = 412758, rank = { 426316, 5 } }, -- Shadowburn
        { 172, dot = true }, -- Corruption
        { 18288, off = 980 }, -- Amplify Curse for the next Bane of Agony
        { 980, dot = true }, -- Bane of Agony
        { 18265, dot = true }, -- Siphon Life
        { 5676, dot = true, knows = 1293695 }, -- Searing Pain, which renews Demonic Brand for the demon
        { 1316697 }, -- Wrack
        { 412758 }, -- Incinerate
        { 689, knows = 403511 }, -- Drain Life with Improved Drains
        { 686 }, -- Shadow Bolt
        { 1454 }, -- Life Tap: reached only when the mana reaches for nothing above
    },
    Pick = function()
        if Has(1316697) then return "affliction" end
        if Has(17962) or Has(412758) then return "destruction" end
        if Has(1293695) then return Has(17793) and "demoShadow" or "demoFire" end
        return "affliction"
    end,
})
