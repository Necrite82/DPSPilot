-- Warlock rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent

DP.RegisterLists("WARLOCK", {
    title = german and "Hexenmeister" or "Warlock",
    note = german and "Automatisch: Wrack heißt Gebrechen, Feuersbrunst oder Verbrennen heißt Zerstörung, Dämonisches Brandmal heißt Dämonologie."
        or "Automatic: Wrack means Affliction, Conflagrate or Incinerate means Destruction, Demonic Brand means Demonology.",
    lists = {
        { key = "affliction", label = german and "Gebrechen" or "Affliction", apl = ns.lists.affliction },
        { key = "demoFire", label = german and "Dämonologie, Feuer" or "Demonology, fire", apl = ns.lists.demoFire },
        { key = "demoShadow", label = german and "Dämonologie, Schatten" or "Demonology, shadow", apl = ns.lists.demoShadow },
        { key = "destruction", label = german and "Zerstörung" or "Destruction", apl = ns.lists.destruction },
    },
    -- Amplify Curse. Bane of Doom has a long cooldown but is a DoT; Death Coil belongs to the rotation.
    cooldowns = { [18288] = true, [603] = false, [17926] = false },
    Pick = function()
        if Has(1316697) then return "affliction" end
        if Has(17962) or Has(412758) then return "destruction" end
        if Has(1293695) then return Has(17793) and "demoShadow" or "demoFire" end
        return "affliction"
    end,
})
