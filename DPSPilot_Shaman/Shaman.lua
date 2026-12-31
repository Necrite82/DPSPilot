-- Shaman rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent
-- the talents of Enhancement and of Elemental: where the points went tells melee from caster
local MELEE = { 16043, 16255, 17485, 16258, 415140, 16261, 16266, 1223030, 16254, 16252, 16256, 17364, 16262, 16268, 30812, 1223031,
    408498, 425336 }
local CASTER = { 16039, 16035, 30160, 16040, 16578, 16038, 16164, 28996, 16086, 29062, 1222988, 28999, 16120, 408438, 16089, 16166 }

DP.RegisterLists("SHAMAN", {
    title = german and "Schamane" or "Shaman",
    note = german and "Automatisch: Sturmschlag gelernt heißt Verstärkung, sonst Elementar."
        or "Automatic: Stormstrike learned means Enhancement, Elemental otherwise.",
    lists = {
        { key = "elemental", label = german and "Elementar" or "Elemental", apl = ns.lists.elemental },
        { key = "enhancement", label = german and "Verstärkung" or "Enhancement", apl = ns.lists.enhancement },
    },
    -- Lightning Mastery, Blood Fury, Berserking, Rage of the Farseer, Nature's Swiftness. The Mana Tide Totem is for mana.
    cooldowns = { [16166] = true, [20572] = true, [20554] = true, [425336] = true, [16188] = true, [1325256] = false },
    -- Rage of the Farseer and Nature's Swiftness are in no list: the simulator presses them by itself
    others = { 425336, 16188 },
    -- On the way up. Where the points went tells melee from caster. A full Maelstrom Weapon makes Lightning Bolt
    -- instant, and only then does a melee shaman cast it. The totems of melee are for melee only. The caster's
    -- Lightning Bolt stands below the totems, or they would never get their turn, and above Earth Shock.
    leveling = {
        { 408510, buff = true }, -- Water Shield
        { 324, buff = true, lacking = 408510 }, -- Lightning Shield
        { 8050, dot = true }, -- Flame Shock
        { 17364 }, -- Stormstrike
        { 403, instant = 408498 }, -- Lightning Bolt with a full Maelstrom Weapon, or after Nature's Swiftness
        { 16166, on = 8050 }, -- Lightning Mastery
        { 421, targets = 2, atleast = { CASTER, MELEE } }, -- Chain Lightning
        { 3599, totem = { "Fire", 8190, 8227 } }, -- Searing Totem
        { 408341, targets = 2 }, -- Fire Nova, which needs the fire totem
        { 8075, more = { MELEE, CASTER }, totem = { "Earth", 8071 } }, -- Strength of Earth Totem
        { 8071, totem = { "Earth", 8075 } }, -- Stoneskin Totem
        { 8512, more = { MELEE, CASTER }, totem = { "Air", 8835 } }, -- Windfury Totem
        { 5675, totem = { "Water", 5394, 1325256 } }, -- Mana Spring Totem
        { 403, atleast = { CASTER, MELEE } }, -- Lightning Bolt as the filler of a caster
        { 8042 }, -- Earth Shock
    },
    Pick = function()
        return Has(17364) and "enhancement" or "elemental"
    end,
})
