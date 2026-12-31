-- Druid rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent
-- Cat Form, Bear Form, Dire Bear Form
local FORMS = { 768, 5487, 9634 }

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
    cooldowns = { [29166] = false, [22812] = false, [22842] = false, [5229] = false, [9821] = false, [1322605] = false,
        [17116] = true },
    -- Nature's Swiftness is in no list: the simulator presses it by itself
    others = { 17116 },
    -- On the way up, one list for every form. What needs cat or bear the game only lets through there. Spells of
    -- the caster are held back by hand while in a form: the game would let them through and drop the form.
    -- Shred is left out: where the cat stands cannot be read.
    leveling = {
        { 1328618, combo = 4 }, -- Ferocious Bite
        { 1079, combo = 3, dot = true, lacking = 1328618 }, -- Rip, until Ferocious Bite is learned
        { 1822, dot = true }, -- Rake
        { 1082 }, -- Claw
        { 770, dot = true, with = FORMS }, -- Faerie Fire, free in cat and bear
        { 1322605 }, -- Shifting Power: reached only when energy is short
        { 407995 }, -- Primal Bite
        { 779, targets = 3 }, -- Swipe
        { 1328617 }, -- Lacerate
        { 779, lacking = 1328617 }, -- Swipe
        { 6807, swing = true }, -- Maul
        { 5229 }, -- Enrage: reached only when rage is short
        { 24858, buff = true, without = FORMS }, -- Moonkin Form
        { 8921, dot = true, without = FORMS }, -- Moonfire
        { 5570, dot = true, without = FORMS }, -- Insect Swarm
        { 5176, without = FORMS }, -- Wrath
    },
    Pick = function()
        if Form(5487) or Form(9634) then return "bear" end
        if Form(768) then return "cat" end
        if Has(24858) or Has(24977) then return "balance" end
        return "cat"
    end,
})
