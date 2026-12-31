-- Turns a rotation exported from WoWSims Forever (JSON) into rows DPS-Pilot can play. The simulator knows things
-- no addon can see in a fight: each of those gets a fixed stand-in here and a note, so the import says what it assumed.
local _, DP = ...
local Call = DP.Call

local LONG = 600 -- seconds a fight is taken to go on: nobody knows the real number
local MOST = 3000 -- rows; a list that grows beyond is broken
local RACIALS = { 20572, 20554 } -- Blood Fury, Berserking
local SWINGS = { MainHandAuto = "main", MainHand = "main", OffHandAuto = "off", OffHand = "off", RangedAuto = "ranged", Ranged = "ranged" }
local TOTEMS = { Fire = 1, Earth = 2, Water = 3, Air = 4 } -- the game's slots
local compiled = {}

local function Number(text)
    if type(text) ~= "string" then return type(text) == "number" and text or 0 end
    if text == "true" then return true elseif text == "false" then return false end
    local value, unit = text:match("^%s*(-?[0-9.]+)%s*(%a*%%?)")
    value = tonumber(value)
    if not value then return 0 end
    if unit == "%" then return value / 100 end
    if unit == "ms" then return value / 1000 end
    if unit == "m" then return value * 60 end
    return value
end

local function Truth(value)
    return value == true or (type(value) == "number" and value ~= 0)
end

local function Amount(value)
    if type(value) == "number" then return value end
    return value == true and 1 or 0
end

local function Empty(node)
    if type(node) ~= "table" then return true end
    for key in pairs(node) do
        if key ~= "uuid" then return false end
    end
    return true
end

local COMPARE = {
    OpEq = function(a, b) return a == b end, OpNe = function(a, b) return a ~= b end,
    OpGt = function(a, b) return a > b end, OpGe = function(a, b) return a >= b end,
    OpLt = function(a, b) return a < b end, OpLe = function(a, b) return a <= b end,
}
local MATH = {
    OpAdd = function(a, b) return a + b end, OpSub = function(a, b) return a - b end,
    OpMul = function(a, b) return a * b end, OpDiv = function(a, b) return b ~= 0 and a / b or 0 end,
}

-- marks: what the user set as cooldown, by spell number. defaults: what the class module names, by spell number.
function DP.Compile(apl, name, marks, defaults)
    marks = marks or {}
    local rotation = {
        name = name, title = name, custom = true, spells = {}, auras = {}, rows = {}, order = {},
        notes = {}, skipped = {}, unknown = {}, spellNotes = {}, words = {},
    }
    local variables, groups, pointers, sequences, armed, chains = {}, {}, {}, {}, {}, {}
    local pending
    local current, collecting = nil, nil
    local values = {}

    local open = {}
    for _, variable in ipairs(apl.valueVariables or {}) do variables[variable.name or ""] = { node = variable.value } end
    for _, group in ipairs(apl.groups or {}) do groups[group.name or ""] = group end

    local function Note(key)
        if current then current[key] = true end
        if collecting then collecting[key] = true end
    end

    local function Skip(key)
        rotation.skipped[key] = (rotation.skipped[key] or 0) + 1
    end

    local function Key(spell)
        if type(spell) ~= "table" or type(spell.spellId) ~= "number" then return nil end
        local id = spell.spellId
        local own = Call(C_Spell and C_Spell.GetSpellName, id)
        if not own then
            rotation.unknown[id] = true
            return nil
        end
        if not rotation.spells[own] then
            rotation.spells[own] = id
            rotation.order[#rotation.order + 1] = own
        end
        return own
    end

    local function V(node)
        if type(node) == "table" then
            for kind, arg in pairs(node) do
                if kind ~= "uuid" then
                    local make = values[kind]
                    if make then return make(type(arg) == "table" and arg or {}) end
                    Note("unknown")
                    return function() return false end
                end
            end
        end
        return function() return true end
    end

    local function Each(list)
        local parts = {}
        for _, node in ipairs(list or {}) do
            if not Empty(node) then parts[#parts + 1] = V(node) end
        end
        return parts
    end

    -- A buff, debuff or DoT under the name of its spell. Ours by our own clock, anything else only while the client shows auras.
    local function Aura(arg, mine)
        local key = Key(arg.auraId or arg.spellId)
        if not key then return nil end
        local unit = (mine or (arg.sourceUnit and arg.sourceUnit.type ~= "Self" and arg.sourceUnit.type ~= "Player")) and "target" or "player"
        local id = key .. "|" .. unit .. (mine and "|mine" or "")
        rotation.auras[id] = rotation.auras[id] or { unit = unit, spell = key, any = not mine }
        if type(Call(C_Spell and C_Spell.GetSpellInfo, key)) ~= "table" then Note("effects") end
        return id, key, unit
    end

    local function Active(id, key, unit)
        if not id then return false, 0, 0 end
        if unit == "player" then
            local form = DP.Form(key)
            if form ~= nil then return form, form and LONG or 0, form and 1 or 0 end
        end
        local on, left, count = DP.Aura(id)
        return on, on and (left or DP.AuraLength(id)) or 0, count or 0
    end

    values.const = function(arg)
        local value = Number(arg.val)
        return function() return value end
    end
    values.cmp = function(arg)
        local left, right, op = V(arg.lhs), V(arg.rhs), COMPARE[arg.op] or COMPARE.OpEq
        return function()
            local a, b = left(), right()
            if type(a) ~= "number" or type(b) ~= "number" then a, b = Amount(a), Amount(b) end
            return op(a, b)
        end
    end
    values.math = function(arg)
        local left, right, op = V(arg.lhs), V(arg.rhs), MATH[arg.op] or MATH.OpAdd
        return function() return op(Amount(left()), Amount(right())) end
    end
    values["and"] = function(arg)
        local parts = Each(arg.vals)
        return function()
            for _, part in ipairs(parts) do
                if not Truth(part()) then return false end
            end
            return true
        end
    end
    values["or"] = function(arg)
        local parts = Each(arg.vals)
        return function()
            for _, part in ipairs(parts) do
                if Truth(part()) then return true end
            end
            return false
        end
    end
    values["not"] = function(arg)
        local inner = V(arg.val)
        return function() return not Truth(inner()) end
    end
    values.max = function(arg)
        local parts = Each(arg.vals)
        return function()
            local best = -math.huge
            for _, part in ipairs(parts) do best = math.max(best, Amount(part())) end
            return best
        end
    end
    values.min = function(arg)
        local parts = Each(arg.vals)
        return function()
            local best = math.huge
            for _, part in ipairs(parts) do best = math.min(best, Amount(part())) end
            return best
        end
    end
    values.variableRef = function(arg)
        local variable = variables[arg.name or ""]
        if not variable then
            Note("unknown")
            return function() return false end
        end
        if not variable.run then
            -- a variable that names itself would never end
            variable.run = function() return false end
            local outer = collecting
            collecting = {}
            local run = V(variable.node)
            variable.run, variable.notes = run, collecting
            collecting = outer
        end
        for key in pairs(variable.notes or {}) do Note(key) end
        return function()
            -- a variable that asks for itself gets a plain no
            if variable.busy then return false end
            variable.busy = true
            local value = variable.run()
            variable.busy = false
            return value
        end
    end

    values.currentTime = function() return DP.FightTime end
    values.remainingTime = function()
        Note("fight")
        return function() return LONG end
    end
    values.remainingTimePercent = function()
        Note("fight")
        return function() return 1 end
    end
    values.numberTargets = function() return DP.Fighting end
    values.currentMana = function() return function() return DP.Power("Mana") or math.huge end end
    values.currentManaPercent = function() return function() return (DP.PowerPercent("Mana") or 100) / 100 end end
    values.currentRage = function() return function() return DP.Power("Rage") or math.huge end end
    values.currentEnergy = function() return function() return DP.Power("Energy") or math.huge end end
    values.currentComboPoints = function() return function() return DP.Power("ComboPoints") or 0 end end
    values.currentHealthPercent = function() return function() return DP.HealthPercent("player") or 1 end end
    values.gcdTimeToReady = function() return DP.GCD end
    values.gcdIsReady = function() return function() return DP.GCD() <= 0 end end
    values.inputDelay = function() return function() return .1 end end

    local function Spell(make)
        return function(arg)
            local key = Key(arg.spellId)
            return function() return make(key) end
        end
    end
    -- "ready" is the cooldown alone, "can cast" asks for rage, mana and stance as well
    values.spellIsReady = Spell(function(key) return key ~= nil and DP.Cool(key) end)
    values.spellCanCast = Spell(function(key) return key ~= nil and DP.Ready(key) end)
    values.spellIsKnown = Spell(function(key) return key ~= nil and DP.Known(key) end)
    values.spellIsInstant = Spell(function(key) return key ~= nil and DP.Instant(key) end)
    values.spellIsLit = Spell(function(key) return key ~= nil and DP.Lit(key) end)
    values.spellIsQueued = Spell(function(key) return key ~= nil and DP.Queued(key) end)
    values.spellCastsWithin = function(arg)
        local key, seconds = Key(arg.spellId), tonumber(arg.seconds) or 0
        return function() return key ~= nil and DP.CastWithin(key, seconds) end
    end
    -- no row further up is only short of rage, energy or mana
    values.nothingWaits = function() return function() return not DP.Waits() end end
    -- points in a set of talents, to tell which tree a character went into
    values.talentPoints = function(arg)
        return function()
            local sum = 0
            for _, id in ipairs(arg.spells or {}) do sum = sum + (DP.TalentRank(id) or 0) end
            return sum
        end
    end
    values.spellTimeToReady = Spell(function(key) return key and DP.Known(key) and DP.Cooldown(key) or LONG end)
    values.spellFullCooldown = Spell(function(key) return key and DP.CooldownLength(key) or 0 end)
    values.spellCastTime = Spell(function(key) return key and DP.CastTime(key) or 0 end)
    values.spellCurrentCost = Spell(function(key) return key and DP.Cost(key) or 0 end)
    values.spellInRange = Spell(function(key) return key ~= nil and DP.InRange(key) ~= false end)
    values.maxMana = function()
        return function()
            local most = Call(UnitPowerMax, "player", 0)
            return type(most) == "number" and most or DP.Power("Mana") or 0
        end
    end
    values.totemRemainingTime = function(arg)
        local hints, slot = {}, TOTEMS[arg.totemType]
        for _, spell in ipairs(arg.spells or {}) do
            local key = Key(spell)
            if key then
                hints[key] = spell.seconds or 120
                DP.KnownTotem(key)
            end
        end
        return function() return DP.TotemLeft(slot, hints) end
    end
    values.spellTravelTime = function() return function() return 0 end end
    values.spellGcdHastedDuration = function() return function() return 1.5 end end
    values.spellIsCasting = Spell(function(key) return key ~= nil and DP.Casting() == key end)
    values.spellChanneledTicks = function()
        Note("ticks")
        return function() return 0 end
    end
    values.talentRank = function(arg)
        local id = type(arg.talentId) == "table" and arg.talentId.spellId
        return function() return type(id) == "number" and DP.TalentRank(id) or 0 end
    end
    values.talentIsKnown = function(arg)
        local id = type(arg.talentId) == "table" and arg.talentId.spellId
        return function() return type(id) == "number" and DP.Talent(id) end
    end

    local function AuraValue(mine, pick)
        return function(arg)
            local id, key, unit = Aura(arg, mine)
            local overlap = arg.maxOverlap and V(arg.maxOverlap)
            return function() return pick(overlap, Active(id, key, unit)) end
        end
    end
    values.auraIsActive = AuraValue(false, function(_, on) return on end)
    values.auraIsInactive = AuraValue(false, function(_, on) return not on end)
    values.auraRemainingTime = AuraValue(false, function(_, _, left) return left end)
    values.auraNumStacks = AuraValue(false, function(_, _, _, count) return count end)
    values.auraIsActiveOnAnyTarget = values.auraIsActive
    values.auraShouldRefresh = AuraValue(false, function(overlap, on, left)
        return not on or left <= (overlap and Amount(overlap()) or 0)
    end)
    values.dotIsActive = AuraValue(true, function(_, on) return on end)
    values.dotRemainingTime = AuraValue(true, function(_, _, left) return left end)
    values.dotIsActiveOnAllTargets = function(arg)
        Note("targets")
        return values.dotIsActive(arg)
    end
    values.dotBaseDuration = function(arg)
        local id = Aura(arg, true)
        return function() return id and DP.AuraLength(id) or 0 end
    end
    -- "known" for an effect means somebody brings it. What others bring cannot be seen: only our own counts.
    values.auraIsKnown = function(arg)
        local spell = arg.auraId or {}
        local key = Key(spell)
        if spell.tag == -1 then Note("others") end
        return function() return spell.tag ~= -1 and key ~= nil and (DP.Known(key) or DP.Talent(spell.spellId)) end
    end

    values.isExecutePhase = function(arg)
        Note("health")
        local limit = (tonumber((arg.threshold or "E20"):match("[0-9]+")) or 20) / 100
        return function()
            local health = DP.HealthPercent("target")
            return health ~= nil and health <= limit
        end
    end
    values.targetIsMobType = function()
        Note("kind")
        return function() return false end
    end
    values.unitDistance = function()
        Note("distance")
        return function()
            return Call(C_SwingTimer and C_SwingTimer.IsTargetWithinSwingRange, DP.swing.main) == true and 0 or 30
        end
    end
    values.unitIsMoving = function() return function() return false end end
    values.frontOfTarget = function()
        Note("position")
        return DP.Tanking
    end
    local function Auto(pick)
        return function(arg)
            local hand = SWINGS[arg.autoType]
            return function()
                if hand then return (select(pick, DP.Swing(hand))) end
                local main, off = select(pick, DP.Swing("main")), select(pick, DP.Swing("off"))
                return math.min(main, DP.DualWield() and off or main)
            end
        end
    end
    values.autoTimeSinceLast = Auto(1)
    values.autoTimeToNext = Auto(2)
    values.autoSwingTime = function(arg)
        local hand = SWINGS[arg.autoType] or "main"
        return function()
            local _, _, length = DP.Swing(hand)
            if hand == "off" and not DP.DualWield() then return 0 end
            return length > 0 and length or 2
        end
    end
    values.actionGroupUsed = function(arg)
        local used = false
        for _, item in ipairs(apl.priorityList or {}) do
            local reference = type(item.action) == "table" and item.action.groupReference
            if reference and reference.groupName == arg.name and not item.hide then used = true end
        end
        return function() return used end
    end
    values.multipleCdUsages = function()
        Note("fight")
        return function() return true end
    end
    values.selectedPotion = function() return function() return false end end
    values.selectedConjured = values.selectedPotion
    values.warlockAssignedCurseIsActive = function() return function() return true end end
    values.warlockAssignedCurseIsActiveOnAllTargets = values.warlockAssignedCurseIsActive
    values.warlockBaneIsActiveOnAllTargets = values.warlockAssignedCurseIsActive
    values.warlockIsAssignedCurse = function(arg)
        local none = arg.curseType == "NoCurse"
        return function() return none end
    end
    values.sequenceIsComplete = function(arg)
        local which = arg.sequenceName or ""
        return function() return sequences[which] ~= nil and (pointers[which] or 1) > #sequences[which] end
    end

    local function Row(key, when)
        if #rotation.rows >= MOST then error("too many rows", 0) end
        rotation.rows[#rotation.rows + 1] = { key, when }
        if key and key ~= "@cooldowns" then
            local notes = rotation.spellNotes[key] or {}
            rotation.spellNotes[key] = notes
            for note in pairs(current or {}) do notes[note] = true end
        end
        for note in pairs(current or {}) do rotation.notes[note] = (rotation.notes[note] or 0) + 1 end
    end

    local function Steps(actions)
        local steps = {}
        for _, step in ipairs(actions or {}) do
            local cast = step.castSpell or step.channelSpell
            local key = cast and Key(cast.spellId)
            if key then steps[#steps + 1] = key else Skip("steps") end
        end
        return steps
    end

    local Add
    local function One(action, outer, depth)
        current = {}
        local own = not Empty(action.condition) and V(action.condition) or nil
        local when
        if outer and own then
            when = function() return outer() and Truth(own()) end
        elseif own then
            when = function() return Truth(own()) end
        else
            when = outer
        end
        local cast = action.castSpell or action.channelSpell
        if cast then
            local key = Key(cast.spellId)
            if key then
                Row(key, when)
            elseif type(cast.spellId) == "table" and cast.spellId.spellId then
                Skip("spells")
            else
                Skip("items")
            end
        elseif action.groupReference then
            -- a group inside itself would never end
            local group = groups[action.groupReference.groupName or ""]
            if group and not open[group] and depth < 8 then
                open[group] = true
                Add(group.actions, when, depth + 1)
                open[group] = nil
            end
        elseif action.multidot or action.strictMultidot then
            -- the DoT on several targets: here on the one in front of you, when it is missing
            local id, key = Aura({ spellId = (action.multidot or action.strictMultidot).spellId }, true)
            if key then
                Row(key, function() return (not when or when()) and not DP.Aura(id) end)
            else
                Skip("spells")
            end
        elseif action.autocastOtherCooldowns then
            Row("@cooldowns", when)
        elseif action.strictSequence then
            local steps = Steps(action.strictSequence.actions)
            if #steps == 0 then
                Skip("steps")
            else
                local row
                Row(steps[1], function()
                    if when and not when() then return false end
                    -- the later steps only have to be off cooldown: the first one may bring the stance they need
                    for index = 2, #steps do
                        if not DP.Cool(steps[index]) then return false end
                    end
                    row.armed = GetTime()
                    return true
                end)
                row = rotation.rows[#rotation.rows]
                row.steps = steps
                chains[#chains + 1] = row
            end
        elseif action.sequence then
            local which, steps = action.sequence.name or "", Steps(action.sequence.actions)
            sequences[which] = steps
            for index, key in ipairs(steps) do
                Row(key, function()
                    if (pointers[which] or 1) ~= index or (when and not when()) then return false end
                    armed[which] = GetTime()
                    return true
                end)
            end
        elseif action.resetSequence then
            local which = action.resetSequence.sequenceName or ""
            Row(false, function()
                if not when or when() then pointers[which] = 1 end
            end)
        elseif next(action) then
            Skip(action.castAllStatBuffCooldowns and "items" or (action.changeTarget or action.move) and "moves" or "other")
        end
    end

    function Add(list, outer, depth)
        for _, item in ipairs(list or {}) do
            local action = type(item.action) == "table" and item.action or nil
            if action and not item.hide then One(action, outer, depth) end
        end
    end
    Add(apl.priorityList, nil, 0)
    current = nil

    -- the cooldowns the simulator fires by itself: racials, and what the class module names
    rotation.others = {}
    local function Other(id)
        local key = Key({ spellId = id })
        if key then rotation.others[#rotation.others + 1] = key end
    end
    for _, id in ipairs(RACIALS) do Other(id) end
    local class = DP.classModule
    if class then
        for _, key in ipairs(class.others or {}) do Other(class.spells[key]) end
        rotation.shared = {}
        for key, share in pairs(class.shared or {}) do
            local own = Call(C_Spell and C_Spell.GetSpellName, class.spells[key])
            if own then rotation.shared[own] = share end
        end
    end

    local preset = {}
    for id, on in pairs(defaults or {}) do
        local own = Call(C_Spell and C_Spell.GetSpellName, id)
        if own then preset[own] = on end
    end
    rotation.marks = marks
    rotation.cooldowns = setmetatable({}, { __index = function(_, key)
        -- kept by the number of the spell, so a change of the client's language does not lose them
        local mark = marks[rotation.spells[key]]
        if mark == nil then mark = preset[key] end
        if mark ~= nil then return mark end
        return DP.CooldownLength(key) >= 60
    end })
    rotation.Look = function() return rotation end
    rotation.List = function() return rotation.rows end
    rotation.Mode = function() return "custom" end
    rotation.Urgent = function()
        if not pending then return nil end
        local key = pending.steps[pending.at]
        if GetTime() > pending.ends or not key or not DP.Cool(key) then
            pending = nil
            return nil
        end
        return key
    end
    rotation.OnCast = function(key, now)
        if pending and pending.steps[pending.at] == key then
            pending.at = pending.at + 1
            if pending.at > #pending.steps then pending = nil end
        end
        for _, row in ipairs(chains) do
            if row.steps[1] == key and #row.steps > 1 and row.armed and now - row.armed < 1 then
                pending = { steps = row.steps, at = 2, ends = now + 4 }
                row.armed = nil
            end
        end
        for which, steps in pairs(sequences) do
            if steps[pointers[which] or 1] == key and armed[which] and now - armed[which] < 1 then
                pointers[which] = (pointers[which] or 1) + 1
                armed[which] = nil
            end
        end
    end
    rotation.OnFight = function(started)
        if started then
            pending = nil
            for which in pairs(pointers) do pointers[which] = 1 end
        end
    end
    return rotation
end

-- the list inside whatever was pasted: a bare rotation, or a whole export with the rotation somewhere in it
local function Find(data, depth)
    if type(data) ~= "table" or depth > 6 then return nil end
    if type(data.priorityList) == "table" then return data end
    for _, value in pairs(data) do
        local found = Find(value, depth + 1)
        if found then return found end
    end
end

-- nil, or a word for what is wrong
function DP.Import(name, text)
    name = strtrim(name or "")
    if name == "" then return "importName" end
    local data = DP.Json(strtrim(text or ""))
    local apl = Find(data, 0)
    if not apl then return data and "importNoList" or "importNoJson" end
    local keep = { priorityList = apl.priorityList, groups = apl.groups, valueVariables = apl.valueVariables }
    local before = DP.db.custom[name]
    DP.db.custom[name] = { apl = keep, marks = before and before.marks or {} }
    compiled[name] = nil
    local rotation = DP.Custom(name)
    if not rotation then
        DP.db.custom[name] = before
        return "importBroken"
    end
    local rows = 0
    for _, row in ipairs(rotation and rotation.rows or {}) do
        if row[1] and row[1] ~= "@cooldowns" then rows = rows + 1 end
    end
    if rows == 0 then
        DP.db.custom[name] = before
        compiled[name] = nil
        return "importEmpty"
    end
    DP.UseCustom(name)
end

function DP.Custom(name)
    local saved = DP.db.custom[name]
    if not saved then return nil end
    if not compiled[name] then
        saved.marks = saved.marks or {}
        local ok, rotation = pcall(DP.Compile, saved.apl, name, saved.marks)
        if not ok then return nil, rotation end
        compiled[name] = rotation
    end
    return compiled[name]
end

function DP.UseCustom(name)
    DP.db.mode = "custom:" .. name
    DP.Select()
    DP.CustomChanged()
end

function DP.RemoveCustom(name)
    DP.db.custom[name] = nil
    DP.db.profiles["custom:" .. name] = nil
    compiled[name] = nil
    if DP.db.mode == "custom:" .. name then DP.db.mode = "auto" end
    DP.Select()
    DP.CustomChanged()
end

function DP.MarkCooldown(rotation, key, on)
    if not rotation or not rotation.spells[key] then return end
    rotation.marks[rotation.spells[key]] = on
    DP.SyncMenus()
end

function DP.CustomName()
    return (DP.db.mode or ""):match("^custom:(.+)$")
end
