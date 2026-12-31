-- Mage rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent
-- the passive talents of each tree: where the points went tells which filler fits
local ARCANE = { 6057, 11237, 28574, 11210, 29441, 11213, 400588, 11247, 11242, 11252, 11255, 18462, 11232, 15058 }
local FIRE = { 18459, 11069, 11119, 11100, 11103, 11083, 11108, 11078, 11095, 11094, 400624, 29074, 11115, 11124 }
local FROST = { 11189, 11070, 29438, 11207, 11071, 11165, 11175, 11160, 11185, 16757, 11170, 11190, 400647, 11180 }
local BOTH = {}
for _, tree in ipairs({ FIRE, FROST }) do
    for _, talent in ipairs(tree) do BOTH[#BOTH + 1] = talent end
end
local function Points(tree)
    local sum = 0
    for _, talent in ipairs(tree) do sum = sum + DP.TalentRank(talent) end
    return sum
end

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
    -- Arcane Power and Combustion are in no list: the simulator presses them by itself
    others = { 12042, 11129 },
    -- On the way up. The filler follows the tree with the most points: Arcane Missiles, Fireball, else Frostbolt.
    -- Arcane Blast is cast once per run of its charges, never stacked: mana cannot be read. Frostfire Bolt is left
    -- out: its first ranks do half of what Fireball and Frostbolt do.
    leveling = {
        { 11426, buff = true }, -- Ice Barrier, for the frost damage it brings
        { 12043, ready = 1326079 }, -- Presence of Mind ahead of Arcane Wrath
        { 12043, lacking = 1326079 }, -- Presence of Mind
        { 11366, quick = 3.1 }, -- Pyroblast once Heating Up or Presence of Mind shortened it
        { 5143, glow = true }, -- Arcane Missiles on Missile Barrage
        { 1312002, glow = true }, -- Ice Lance on Fingers of Frost
        { 1312002, on = 122 }, -- Ice Lance on a target held by our Frost Nova
        { 1326079 }, -- Arcane Wrath
        { 2136 }, -- Fire Blast
        { 400574, buff = true }, -- Arcane Blast
        { 5143, more = { ARCANE, BOTH } }, -- Arcane Missiles
        { 133, more = { FIRE, FROST } }, -- Fireball
        { 116 }, -- Frostbolt
        { 133 }, -- Fireball
        { 12051 }, -- Evocation: reached only when the mana reaches for nothing above
    },
    Pick = function()
        -- every mage learns Frostfire Bolt at 40: its list is for points in fire and frost, none in arcane
        if Has(401502) and Points(FIRE) >= 10 and Points(FROST) >= 10 and Points(ARCANE) < 10 then return "frostfire" end
        if Has(1326079) then return Has(11366) and "arcaneFire" or "arcane" end
        if Has(11366) then return "fire" end
        return "frost"
    end,
})
