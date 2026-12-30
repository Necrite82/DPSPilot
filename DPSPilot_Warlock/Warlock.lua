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
    -- on the way up: both DoTs and the curse, then Shadow Bolt
    leveling = {
        { 980, dot = true }, -- Curse of Agony
        { 172, dot = true }, -- Corruption
        { 348, dot = true }, -- Immolate
        { 686 }, -- Shadow Bolt
    },
    Pick = function()
        if Has(1316697) then return "affliction" end
        if Has(17962) or Has(412758) then return "destruction" end
        if Has(1293695) then return Has(17793) and "demoShadow" or "demoFire" end
        return "affliction"
    end,
})
