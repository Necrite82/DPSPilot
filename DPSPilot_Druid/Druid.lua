-- Druid rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent

local function Form(id)
    local name = DP.Call(C_Spell and C_Spell.GetSpellName, id)
    return name ~= nil and DP.Form(name) == true
end

DP.RegisterLists("DRUID", {
    title = german and "Druide" or "Druid",
    note = (german and "Automatisch nach Gestalt: Bär, Katze, sonst Gleichgewicht, wenn du %s oder %s hast."
        or "Automatic by form: bear, cat, else balance if you have %s or %s."):format(
        DP.Call(C_Spell and C_Spell.GetSpellName, 24858) or "Moonkin Form", DP.Call(C_Spell and C_Spell.GetSpellName, 24977) or "Insect Swarm"),
    lists = {
        { key = "cat", label = german and "Katze" or "Cat", apl = ns.lists.cat },
        { key = "bear", label = german and "Bär" or "Bear", apl = ns.lists.bear },
        { key = "balance", label = german and "Gleichgewicht" or "Balance", apl = ns.lists.balance },
    },
    -- Innervate, Barkskin, Frenzied Regeneration, Enrage, Dash and Shifting Power belong to the rotation
    cooldowns = { [29166] = false, [22812] = false, [22842] = false, [5229] = false, [9821] = false, [1322605] = false },
    -- on the way up, one list for every form: the game only lets through what the form can cast
    leveling = {
        { 22568, combo = 5 }, -- Ferocious Bite
        { 1822, dot = true }, -- Rake
        { 1082 }, -- Claw
        { 6807 }, -- Maul
        { 8921, dot = true }, -- Moonfire
        { 5176 }, -- Wrath
    },
    Pick = function()
        if Form(5487) or Form(9634) then return "bear" end
        if Form(768) then return "cat" end
        if Has(24858) or Has(24977) then return "balance" end
        return "cat"
    end,
})
