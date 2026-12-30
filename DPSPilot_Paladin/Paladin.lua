-- Paladin rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent

DP.RegisterLists("PALADIN", {
    title = "Paladin",
    note = german and "Automatisch: Heiliger Schild gelernt heißt Schutz, Heiliger Schock heißt Vergeltung mit Schock, sonst Vergeltung."
        or "Automatic: Holy Shield learned means Protection, Holy Shock means Retribution with shock, Retribution otherwise.",
    lists = {
        { key = "retribution", label = german and "Vergeltung" or "Retribution", apl = ns.lists.retribution },
        { key = "holyShock", label = german and "Vergeltung, Heiliger Schock" or "Retribution, Holy Shock", apl = ns.lists.holyShock },
        { key = "sealTwist", label = german and "Vergeltung, Siegelwechsel" or "Retribution, seal twist", apl = ns.lists.sealTwist },
        { key = "protection", label = german and "Schutz" or "Protection", apl = ns.lists.protection },
    },
    -- Divine Favor goes with Holy Shock, Lay on Hands is no damage cooldown
    cooldowns = { [20216] = false, [10310] = false },
    -- on the way up: a seal, judge it, seal again
    leveling = {
        { 24275 }, -- Hammer of Wrath
        { 20271, with = { 20375, 21084 }, ends = true }, -- Judgement
        { 20375, buff = true }, -- Seal of Command
        { 21084, buff = true, lacking = 20375 }, -- Seal of Righteousness
    },
    Pick = function()
        if Has(1239570) then return "protection" end
        if Has(25902) then return "holyShock" end
        return "retribution"
    end,
})
