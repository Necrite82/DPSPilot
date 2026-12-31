-- Priest rotations: the priority lists of WoWSims Forever as they are (Lists.lua), picked by talents.
local _, ns = ...
local DP = DPSPilot
if not DP then return end
local german = GetLocale() == "deDE"
local Has = DP.Talent

DP.RegisterLists("PRIEST", {
    title = german and "Priester" or "Priest",
    note = german and "Schatten. Für Pein gibt es im Simulator keine Rotation."
        or "Shadow. The simulator has no rotation for Smite.",
    lists = { { key = "shadow", label = german and "Schatten" or "Shadow", apl = ns.lists.shadow } },
    -- Inner Focus goes with Mind Flay, Dark Sacrifice is for mana
    cooldowns = { [14751] = false, [1277328] = false },
    -- Power Infusion is in no list: the simulator presses it by itself
    others = { 10060 },
    -- On the way up. Mind Blast is ahead of Smite for every tree; with Mind Flay learned Smite and Holy Fire go.
    -- Shadow Word: Death is left out: it costs the priest a third of the health when the target survives.
    leveling = {
        { 15473, buff = true }, -- Shadowform
        { 15286, dot = true }, -- Vampiric Embrace
        { 589, dot = true }, -- Shadow Word: Pain
        { 2944, dot = true, knows = 1309950 }, -- Devouring Plague, worth its mana only with Devouring Contagion
        { 14751, ready = 8092 }, -- Inner Focus right before Mind Blast
        { 8092 }, -- Mind Blast
        { 402174 }, -- Penance
        { 10797 }, -- Starshards
        { 14914, dot = true, lacking = 15407 }, -- Holy Fire
        { 15407 }, -- Mind Flay
        { 585, lacking = 15407 }, -- Smite
    },
    Pick = function() return "shadow" end,
})
