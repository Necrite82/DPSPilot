local addonName, DP = ...
local L, Call = DP.L, DP.Call

local MODULES = {
    HUNTER = "Hunter", WARRIOR = "Warrior", ROGUE = "Rogue", MAGE = "Mage", WARLOCK = "Warlock", PRIEST = "Priest",
    PALADIN = "Paladin", DRUID = "Druid", SHAMAN = "Shaman",
}
local DEFAULTS = {
    enabled = true, icon = true, always = true, lock = true, scale = 1, glow = true, minimap = true, shape = "square", label = true, collect = true,
    cdBoss = "rotation", cdTrash = "hidden", cdSolo = "hint", situation = "auto", mode = "auto", cue = true,
}
local INTERVAL = .1
local toldPlates = false
local idle = 0
-- /dpp test outside of a fight arms a recording of the next one
local armed, capture, trace, lastMain = false, nil, nil, nil
local silent = false

function DP.Say(text, ...)
    text = select("#", ...) > 0 and text:format(...) or text
    if capture then capture[#capture + 1] = text end
    if not silent then print("|cff55d6b0DPS-Pilot:|r " .. text) end
end

-- these belong to the rotation in use, the rest to the character
local OF_ROTATION = { cdBoss = true, cdTrash = true, cdSolo = true }

function DP.Set(key, value)
    if value ~= nil then
        local where = OF_ROTATION[key] and DP.Profile() or DP.db
        where[key] = value
    end
    if key == "scale" or key == "lock" then DP.PlaceIcon() end
    if key == "minimap" then DP.UpdateMinimapButton() end
    if key == "shape" then
        -- the frames of the other shape go dark, the next look lights the new ones
        DP.LightsOut()
        DP.PlaceIcon()
    end
    if key == "mode" then
        DP.Select()
        DP.CustomChanged()
    end
    DP.SyncMenus()
end

-- Outside of fights the client shows every cooldown: note how long each one is, for the clocks of our own.
local function Learn()
    idle = idle + 1
    if idle < 10 then return end
    idle = 0
    -- new talents, another weapon or another form can mean another list
    local class = DP.classModule
    if class and class.Rotation and not DP.CustomName() and class.Rotation() ~= DP.module then
        DP.Select()
        DP.CustomChanged()
    end
    if not DP.module or DP.InFight() then return end
    for key in pairs(DP.module.spells) do DP.Cooldown(key) end
end

local function Refresh()
    if not DP.db then return end
    Learn()
    local main, hints, cue, state, wish = DP.Decide()
    DP.Show(main, hints, cue, wish)
    DP.CountLook(main, hints)
    if trace then DP.Record(main, hints, cue, state, wish) end
    -- without nameplates there is no counting of enemies and no memory for a second target
    if main and not toldPlates and DP.InFight() and DP.FightTime() > 3 and DP.CountPlates() == 0 then
        toldPlates = true
        DP.Say(L.plates)
    end
    if not DP.db.glow then
        DP.LightsOut()
        return
    end
    local names = {}
    for index, key in ipairs(hints) do names[index] = DP.Name(key) end
    DP.Light(main and DP.Name(main), names)
end
DP.Refresh = Refresh

local function LoadClass()
    local _, class = UnitClass("player")
    DP.class = class
    local folder = MODULES[class]
    if folder and not DP.modules[class] then
        local load = C_AddOns and C_AddOns.LoadAddOn or LoadAddOn
        local ok, loaded, reason = pcall(load, "DPSPilot_" .. folder)
        if not (ok and loaded) and not DP.modules[class] then
            reason = ok and reason or loaded
            if reason == "MISSING" or reason == nil then
                DP.Say(L.noModule, folder)
            else
                DP.Say(L.moduleFailed, "DPSPilot_" .. folder, tostring(reason))
            end
        end
    end
    DP.Activate(class)
    -- what was set before rotations had settings of their own goes to the one in use
    local profile = DP.Profile()
    for _, part in ipairs({ "cds", "off" }) do
        for id, value in pairs(DP.db[part] or {}) do
            if profile[part][id] == nil then profile[part][id] = value end
        end
        DP.db[part] = nil
    end
    if DP.module then
        DP.Say(L.loaded, DP.module.title)
        -- a spell switched off days ago is easy to forget
        local out = {}
        for key in pairs(DP.spells) do
            if DP.Off(key) then out[#out + 1] = DP.Name(key) or key end
        end
        table.sort(out)
        if #out > 0 then DP.Say(L.offNow, table.concat(out, ", ")) end
    end
end

local function Answer(value)
    if value == nil then return L.unknown end
    if type(value) == "boolean" then return value and L.yes or L.no end
    return tostring(value)
end
DP.Answer = Answer

-- What the client lets us read right now. Meant to be run in a fight.
local function Test()
    local module = DP.module
    local now, fixed = DP.Situation()
    DP.Say("situation=%s fixed=%s detected=%s cooldowns=%s", now, Answer(fixed), DP.Detect(), DP.CooldownMode())
    DP.Say("fight=%s time=%.1f gcd=%.1f plates=%d buttons=%d maxdps=%s glow=%s", Answer(DP.InFight()), DP.FightTime(), DP.GCD(),
        DP.CountPlates(), DP.ButtonCount(), Answer(DP.MaxDpsLoaded()), Answer(DP.db.glow))
    DP.Say("events: cast=%s swing=%s  read: cooldown=%s aura=%s auras hidden=%s", Answer(DP.seen.cast or false),
        Answer(DP.seen.swing or false), Answer(DP.seen.cooldown), Answer(DP.seen.aura), Answer(DP.AurasHidden()))
    DP.Say("secrecy (level/hidden): %s %s %s %s", DP.PowerProbe("Mana"), DP.PowerProbe("Rage"), DP.PowerProbe("Energy"),
        DP.PowerProbe("ComboPoints"))
    for key, def in pairs(module and module.auras or {}) do
        local name = DP.Name(def.spell or key)
        if name then DP.Say("aura %s", DP.AuraProbe(def.unit or "target", name, DP.Spell(def.spell or key) or DP.spells[def.spell or key])) end
    end
    DP.Say("power: mana=%s rage=%s energy=%s combo=%s  target: guid=%s rank=%s level=%s boss=%s", Answer(DP.Power("Mana")),
        Answer(DP.Power("Rage")), Answer(DP.Power("Energy")), Answer(DP.Power("ComboPoints")),
        Answer(Call(UnitGUID, "target") ~= nil), Answer(Call(UnitClassification, "target")), Answer(Call(UnitLevel, "target")),
        Answer(Call(UnitIsBossMob, "target")))
    if not module then return end
    local main, hints, _, _, wish = DP.Decide()
    local shown = {}
    for index, key in ipairs(hints) do shown[index] = DP.Name(key) or key end
    DP.Say("mode=%s next=%s hints=%s waits for power=%s", DP.Mode(), main and (DP.Name(main) or main) or "-",
        #shown > 0 and table.concat(shown, ", ") or "-", wish and (DP.Name(wish) or wish) or "-")
    local missing, cooling = {}, {}
    for key in pairs(module.spells) do
        if not DP.Known(key) then
            missing[#missing + 1] = DP.Name(key) or key
        else
            local left = DP.Cooldown(key)
            if left and left > 0 then cooling[#cooling + 1] = ("%s %.0f"):format(DP.Name(key), left) end
        end
    end
    table.sort(missing)
    table.sort(cooling)
    DP.Say("not learned: %s", #missing > 0 and table.concat(missing, ", ") or "-")
    DP.Say("cooling: %s", #cooling > 0 and table.concat(cooling, ", ") or "-")
    -- what rows for procs, stances and forms lean on: the time a cast takes, the glow on a button, the usable check
    local times, lit, shut = {}, {}, {}
    for key in pairs(module.spells) do
        if DP.Known(key) then
            local name = DP.Name(key) or key
            times[#times + 1] = name .. " " .. DP.CastProbe(key)
            if DP.Lit(key) then lit[#lit + 1] = name end
            local usable, noPower = DP.Usable(key)
            if not usable then shut[#shut + 1] = name .. (noPower and " (power)" or "") end
        end
    end
    table.sort(times)
    table.sort(lit)
    table.sort(shut)
    DP.Say("cast times: %s", #times > 0 and table.concat(times, ", ") or "-")
    DP.Say("lit buttons: %s (can be asked: %s)", #lit > 0 and table.concat(lit, ", ") or "-", Answer(DP.LitProbe()))
    DP.Say("not usable: %s", #shut > 0 and table.concat(shut, ", ") or "-")
    DP.Say("talents read: %s", DP.TalentList())
    if module.Test then module.Test() end
end

-- What was suggested and what was cast, second by second, for one fight.
function DP.Record(main, hints, cue, state, wish)
    if not DP.InFight() then return end
    local line = (main and (DP.Name(main) or main) or "-") .. (cue and " [" .. cue .. "]" or "")
    for _, key in ipairs(hints) do line = line .. " +" .. (DP.Name(key) or key) end
    if wish then line = line .. " (no power for " .. (DP.Name(wish) or wish) .. ")" end
    if type(state) == "table" and state.melee ~= nil then
        line = line .. (" | melee=%s ranged=%s queued=%s chased=%s"):format(state.melee and 1 or 0, state.ranged and 1 or 0,
            state.queued and 1 or 0, state.chased and 1 or 0)
    end
    if not DP.Enemy("target") then line = line .. " | no target" end
    if line ~= lastMain and #trace < 300 then
        lastMain = line
        trace[#trace + 1] = ("%.1f next %s"):format(DP.FightTime(), line)
    end
    if armed and DP.FightTime() >= 6 then
        armed = false
        capture = {}
        pcall(Test)
        DP.db.log = { at = date("%Y-%m-%d %H:%M:%S"), version = DP.version, lines = capture, trace = trace }
        capture = nil
    end
end

-- Everything somebody needs to see what went wrong, without a name in it: for copying out of the game.
function DP.ReportText()
    local _, class = UnitClass("player")
    local build = select(4, GetBuildInfo())
    local lines = { ("DPS-Pilot %s | %s %s | %s | %s | %s"):format(DP.version or "", tostring(class), tostring(Call(UnitLevel, "player")),
        GetLocale(), tostring(build), DP.module and DP.module.title or "no rotation") }
    lines[#lines + 1] = "talents: " .. DP.TalentList()
    -- trinkets are experimental: what the client told about them always goes along
    for _, line in ipairs(DP.TrinketLines()) do lines[#lines + 1] = line end
    local log = DP.db.log
    if log then
        lines[#lines + 1] = "recorded " .. tostring(log.at) .. " with " .. tostring(log.version)
        for _, line in ipairs(log.lines or {}) do lines[#lines + 1] = line end
        for _, line in ipairs(log.trace or {}) do lines[#lines + 1] = line end
    else
        lines[#lines + 1] = "no fight recorded"
        local keep = capture
        capture, silent = lines, true
        pcall(Test)
        capture, silent = keep, false
    end
    -- what was counted over all fights since the last sending, as one packed line
    lines[#lines + 1] = DP.DataText()
    return table.concat(lines, "\n")
end

local function RecordCast(spellID)
    spellID = DP.Read(spellID)
    local name = spellID and Call(C_Spell and C_Spell.GetSpellName, spellID)
    if trace and name and DP.InFight() and #trace < 300 then trace[#trace + 1] = ("%.1f cast %s"):format(DP.FightTime(), name) end
end

local function RecordEnds()
    if not trace then return end
    if armed then
        -- too short to measure: the next fight counts
        trace, lastMain = {}, nil
        return
    end
    trace = nil
    DP.Say(L.testDone)
end

local function SetMode(word)
    local module = DP.classModule
    if not module or not module.modes then return end
    for _, mode in ipairs(module.modes) do
        if mode:lower() == word then
            DP.Set("mode", mode)
            DP.Say(L.modeNow, module.words[mode] or L[mode], module.words[DP.Mode()] or DP.Mode())
            return
        end
    end
    DP.Say(L.unknownMode, table.concat(module.modes, ", "))
end

SLASH_DPSPILOT1 = "/dpspilot"
SLASH_DPSPILOT2 = "/dpp"
SlashCmdList.DPSPILOT = function(message)
    local word, rest = strtrim(message or ""):lower():match("^(%S*)%s*(.-)$")
    if word == "" then
        DP.Options()
    elseif word == "boss" or word == "trash" or word == "solo" or word == "auto" then
        DP.SetSituation(word)
    elseif word == "on" or word == "off" then
        DP.Set("enabled", word == "on")
        DP.Say(word == "on" and L.on or L.off)
    elseif word == "lock" or word == "unlock" then
        DP.Set("lock", word == "lock")
        DP.Say(word == "lock" and L.locked or L.unlocked)
    elseif word == "minimap" then
        DP.Set("minimap", not DP.db.minimap)
        DP.Say(DP.db.minimap and L.minimapOn or L.minimapOff)
    elseif word == "mode" then
        SetMode(rest)
    elseif word == "import" then
        DP.ImportWindow()
    elseif word == "report" then
        DP.ReportWindow()
    elseif word == "test" then
        Test()
        if not DP.InFight() and DP.module then
            armed, trace, lastMain = true, {}, nil
            DP.Say(L.testArmed)
        end
    else
        DP.Say(L.help)
    end
end

function DPSPilot_NextSituation() DP.NextSituation() end
function DPSPilot_Options() DP.Options() end

local frame = CreateFrame("Frame")
local EVENTS = {
    "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_TARGET_CHANGED",
    "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "SPELLS_CHANGED", "ACTIONBAR_SLOT_CHANGED",
    "UPDATE_BONUS_ACTIONBAR", "ACTIONBAR_PAGE_CHANGED", "UPDATE_SHAPESHIFT_FORM", "PLAYER_ENTERING_WORLD",
    "UPDATE_MACROS", "ENCOUNTER_START", "ENCOUNTER_END", "PLAYER_SWING", "PLAYER_TOTEM_UPDATE", "PLAYER_EQUIPMENT_CHANGED",
}
-- an event this client does not know would raise an error
for _, event in ipairs(EVENTS) do pcall(frame.RegisterEvent, frame, event) end
frame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")

local handlers = {
    PLAYER_SWING = function(...) DP.NoteSwing(...) end,
    PLAYER_TOTEM_UPDATE = function(slot) DP.NoteTotem(slot) end,
    UNIT_SPELLCAST_SUCCEEDED = function(_, _, spellID)
        DP.NoteCast(spellID)
        RecordCast(spellID)
        DP.CountCast(spellID)
        DP.TrinketCast(spellID)
    end,
    PLAYER_REGEN_DISABLED = function()
        DP.FightStarts()
        DP.CountStarts()
    end,
    PLAYER_REGEN_ENABLED = function()
        DP.CountEnds()
        DP.FightEnds()
        RecordEnds()
    end,
    PLAYER_TARGET_CHANGED = function() DP.TargetChanged() end,
    NAME_PLATE_UNIT_ADDED = function(unit) DP.PlateShown(unit) end,
    NAME_PLATE_UNIT_REMOVED = function(unit) DP.PlateHidden(unit) end,
    SPELLS_CHANGED = function() DP.ForgetSpells() DP.ButtonsChanged() end,
    PLAYER_EQUIPMENT_CHANGED = function()
        DP.TrinketsChanged()
        DP.ButtonsChanged()
        DP.SyncMenus()
    end,
    ENCOUNTER_START = function() DP.NoteEncounter(true) end,
    ENCOUNTER_END = function() DP.NoteEncounter(false) end,
    PLAYER_LOGIN = function()
        if Call(InCombatLockdown) == true then DP.FightStarts() end
        LoadClass()
        DP.PlaceIcon()
        DP.CreateMinimapButton()
        DP.MaxDpsNotice()
    end,
}

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        if ... ~= addonName then return end
        DPSPilotDB = DPSPilotDB or {}
        DP.db = DPSPilotDB
        for key, value in pairs(DEFAULTS) do
            if DP.db[key] == nil then DP.db[key] = value end
        end
        DP.db.learned = DP.db.learned or {}
        DP.db.lengths = DP.db.lengths or {}
        DP.db.custom = DP.db.custom or {}
        DP.db.marks = DP.db.marks or {}
        DP.db.profiles = DP.db.profiles or {}
        DP.class = select(2, UnitClass("player"))
        if type(DP.db.glow) ~= "boolean" then DP.db.glow = DP.db.glow ~= "off" end
        DP.set = DP.db
        local version = C_AddOns and C_AddOns.GetAddOnMetadata and Call(C_AddOns.GetAddOnMetadata, addonName, "Version")
        DP.version = version and "Version " .. version or ""
        self:UnregisterEvent("ADDON_LOADED")
    elseif handlers[event] then
        handlers[event](...)
    else
        DP.ButtonsChanged()
    end
end)

local wait = 0
frame:SetScript("OnUpdate", function(_, elapsed)
    wait = wait + (elapsed or 0)
    if wait < INTERVAL then return end
    wait = 0
    Refresh()
end)
