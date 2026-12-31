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
    -- Divine Favor goes with Holy Shock, Lay on Hands is no damage cooldown, Swift Judgement is a second Judgement
    cooldowns = { [20216] = false, [10310] = false, [1310994] = false },
    -- On the way up. A Judgement leaves the seal standing here, so one seal is kept up and judged on cooldown:
    -- Command once learned, Fury for who took Redoubt and so carries a shield, Righteousness for everybody else.
    -- Exorcism is left out: it only works on undead and demons, and the kind of the target cannot be read.
    leveling = {
        { 20375, buff = true }, -- Seal of Command
        { 1311649, buff = true, knows = 20127, lacking = 20375 }, -- Seal of Fury
        { 21084, buff = true, knows = 20127, lacking = { 20375, 1311649 } }, -- Seal of Righteousness until Fury is trained
        { 21084, buff = true, lacking = { 20375, 20127 } }, -- Seal of Righteousness
        { 20271, with = { 20375, 1311649, 21084 } }, -- Judgement
        { 1310994, with = { 20375, 1311649, 21084 } }, -- Swift Judgement
        { 24275, instant = true }, -- Hammer of Wrath once Champion of the Light makes it instant
        { 26573, targets = 2 }, -- Consecration
        { 20216, ready = 1311606 }, -- Divine Favor right before Holy Shock
        { 1311606 }, -- Holy Shock
        { 20925 }, -- Holy Shield
        { 679 }, -- Holy Strike
        { 24275 }, -- Hammer of Wrath with its cast time
    },
    Pick = function()
        if Has(1239570) then return "protection" end
        if Has(25902) then return "holyShock" end
        return "retribution"
    end,
})
