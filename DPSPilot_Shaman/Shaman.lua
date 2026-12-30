-- Shaman rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent

DP.RegisterLists("SHAMAN", {
    title = german and "Schamane" or "Shaman",
    note = german and "Automatisch: Sturmschlag gelernt heißt Verstärkung, sonst Elementar."
        or "Automatic: Stormstrike learned means Enhancement, Elemental otherwise.",
    lists = {
        { key = "elemental", label = german and "Elementar" or "Elemental", apl = ns.lists.elemental },
        { key = "enhancement", label = german and "Verstärkung" or "Enhancement", apl = ns.lists.enhancement },
    },
    -- Elemental Mastery, Blood Fury, Berserking. The Mana Tide Totem is for mana.
    cooldowns = { [16166] = true, [20572] = true, [20554] = true, [1325256] = false },
    -- on the way up
    leveling = {
        { 324, buff = true }, -- Lightning Shield
        { 17364 }, -- Stormstrike
        { 8050, dot = true }, -- Flame Shock
        { 8042 }, -- Earth Shock
        { 403 }, -- Lightning Bolt
    },
    Pick = function()
        return Has(17364) and "enhancement" or "elemental"
    end,
})
