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
    -- on the way up
    leveling = {
        { 589, dot = true }, -- Shadow Word: Pain
        { 8092 }, -- Mind Blast
        { 15407 }, -- Mind Flay
        { 585 }, -- Smite
    },
    Pick = function() return "shadow" end,
})
