-- Mage rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent

DP.RegisterLists("MAGE", {
    title = german and "Magier" or "Mage",
    note = german and "Automatisch: Frostfeuerblitz, sonst Arkaner Zorn (mit Pyroschlag: Arkan mit Feuer), sonst Pyroschlag, sonst Frost."
        or "Automatic: Frostfire Bolt, else Arcane Wrath (with Pyroblast: arcane with fire), else Pyroblast, else frost.",
    lists = {
        { key = "arcane", label = german and "Arkan" or "Arcane", apl = ns.lists.arcane },
        { key = "arcaneFire", label = german and "Arkan mit Feuer" or "Arcane with fire", apl = ns.lists.arcaneFire },
        { key = "fire", label = german and "Feuer" or "Fire", apl = ns.lists.fire },
        { key = "frostfire", label = german and "Frostfeuer" or "Frostfire", apl = ns.lists.frostfire },
        { key = "frost", label = "Frost", apl = ns.lists.frost },
    },
    -- Presence of Mind, Arcane Power, Combustion. Evocation, Cold Snap, Ice Barrier and Blink belong to the rotation.
    cooldowns = { [12043] = true, [12042] = true, [11129] = true, [12051] = false, [12472] = false, [11426] = false, [1953] = false },
    -- on the way up: Fire Blast when it is ready, Frostbolt once learned, Fireball before that
    leveling = {
        { 2136 }, -- Fire Blast
        { 116 }, -- Frostbolt
        { 133 }, -- Fireball
    },
    Pick = function()
        if Has(401502) then return "frostfire" end
        if Has(1326079) then return Has(11366) and "arcaneFire" or "arcane" end
        if Has(11366) then return "fire" end
        return "frost"
    end,
})
