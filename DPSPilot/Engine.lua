-- A class module hands in priority lists: rows of { spell, condition }, first row that fits wins. Rows of spells the
-- module calls cooldowns go three ways, by the setting for the situation: into the rotation, next to it, or nowhere.
local _, DP = ...

DP.modules = {}
local ready = {}

function DP.RegisterClass(class, module)
    DP.modules[class] = module
end

-- The simulator's lists are written for the level cap: on the way up most of their spells are missing, and what is
-- left often waits for one of them. So a class brings a short list of its own for leveling, written as rows:
--   { spell }                    whenever it can be cast
--   { spell, dot = true }        while our DoT of that name is not on the target
--   { spell, buff = true }       while the buff of that name is not on us
--   { spell, combo = 4 }         from that many combo points
--   { spell, with = { a, b } }   while one of these buffs, forms or stances is on us
--   { spell, ready = other }     while the other spell is off cooldown, for what is pressed right before it
--   { spell, lacking = other }   while the other spell or talent is not learned; a list means none of them
--   { spell, knows = other }     only with the other spell or talent learned; a list means all of them
--   { spell, instant = buff }    once the spell goes off without a cast time, or the buff has its five stacks;
--                                "true" where there is no buff to count
--   { spell, glow = true }       while the game lights the spell's button
--   { spell, on = dot }          while our DoT of that name is on the target
--   { spell, targets = 2 }       from that many enemies in the fight
--   { spell, more = { a, b } }   with more points in the talents of list a than in those of list b
--   { spell, atleast = { a, b } }  with as many points in list a as in list b, or more
--   { spell, rank = { talent, 3 } }  from that many points in the talent
--   { spell, off = dot }         while our DoT of that name is not on the target
--   { spell, without = { a, b } }  while none of these buffs, forms or stances is on us
--   { spell, below = 4 }         with fewer combo points than that
--   { spell, quick = 3 }         while its cast time is no longer than that: a proc shortened it
--   { spell, dump = true }       only while no row above waits for rage, energy or mana: it would eat theirs
--   { spell, swing = true }      a strike on the next swing: not again while it is already waiting for the swing
--   { spell, totem = { "Air", other } }   while no totem of that element stands: this one or one of the others
local function Spell(id) return { spellId = { spellId = id } } end

local function LevelingList(rows)
    local list = { { action = { autocastOtherCooldowns = {} } } }
    for _, row in ipairs(rows) do
        local action, tests = {}, {}
        if row.dot then
            action.multidot = Spell(row[1])
        else
            action.castSpell = Spell(row[1])
        end
        if row.buff then tests[#tests + 1] = { auraIsInactive = { auraId = { spellId = row[1] } } } end
        if row.combo then
            tests[#tests + 1] = { cmp = { op = "OpGe", lhs = { currentComboPoints = {} }, rhs = { const = { val = tostring(row.combo) } } } }
        end
        for _, id in ipairs(type(row.lacking) == "table" and row.lacking or { row.lacking }) do
            tests[#tests + 1] = { ["not"] = { val = { auraIsKnown = { auraId = { spellId = id } } } } }
        end
        for _, id in ipairs(type(row.knows) == "table" and row.knows or { row.knows }) do
            tests[#tests + 1] = { auraIsKnown = { auraId = { spellId = id } } }
        end
        if row.instant == true then
            tests[#tests + 1] = { spellIsInstant = Spell(row[1]) }
        elseif row.instant then
            tests[#tests + 1] = { ["or"] = { vals = {
                { spellIsInstant = Spell(row[1]) },
                { cmp = { op = "OpGe", lhs = { auraNumStacks = { auraId = { spellId = row.instant } } }, rhs = { const = { val = "5" } } } },
            } } }
        end
        if row.glow then tests[#tests + 1] = { spellIsLit = Spell(row[1]) } end
        if row.quick then tests[#tests + 1] = { spellCastsWithin = { spellId = { spellId = row[1] }, seconds = row.quick } } end
        if row.off then tests[#tests + 1] = { ["not"] = { val = { dotIsActive = Spell(row.off) } } } end
        for _, id in ipairs(row.without or {}) do
            tests[#tests + 1] = { auraIsInactive = { auraId = { spellId = id } } }
        end
        if row.below then
            tests[#tests + 1] = { cmp = { op = "OpLt", lhs = { currentComboPoints = {} }, rhs = { const = { val = tostring(row.below) } } } }
        end
        if row.rank then
            tests[#tests + 1] = { cmp = { op = "OpGe", lhs = { talentRank = { talentId = { spellId = row.rank[1] } } },
                rhs = { const = { val = tostring(row.rank[2]) } } } }
        end
        if row.atleast then
            tests[#tests + 1] = { cmp = { op = "OpGe", lhs = { talentPoints = { spells = row.atleast[1] } }, rhs = { talentPoints = { spells = row.atleast[2] } } } }
        end
        if row.dump then tests[#tests + 1] = { nothingWaits = {} } end
        if row.swing then tests[#tests + 1] = { ["not"] = { val = { spellIsQueued = Spell(row[1]) } } } end
        if row.ready then tests[#tests + 1] = { spellIsReady = Spell(row.ready) } end
        if row.on then tests[#tests + 1] = { dotIsActive = Spell(row.on) } end
        if row.targets then
            tests[#tests + 1] = { cmp = { op = "OpGe", lhs = { numberTargets = {} }, rhs = { const = { val = tostring(row.targets) } } } }
        end
        if row.more then
            tests[#tests + 1] = { cmp = { op = "OpGt", lhs = { talentPoints = { spells = row.more[1] } }, rhs = { talentPoints = { spells = row.more[2] } } } }
        end
        if row.totem then
            local spells = { { spellId = row[1] } }
            for index = 2, #row.totem do spells[#spells + 1] = { spellId = row.totem[index] } end
            tests[#tests + 1] = { cmp = { op = "OpLe", lhs = { totemRemainingTime = { totemType = row.totem[1], spells = spells } },
                rhs = { const = { val = "2s" } } } }
        end
        if row.with then
            local any = {}
            for _, id in ipairs(row.with) do any[#any + 1] = { auraIsActive = { auraId = { spellId = id } } } end
            tests[#tests + 1] = { ["or"] = { vals = any } }
        end
        if #tests == 1 then
            action.condition = tests[1]
        elseif #tests > 1 then
            action.condition = { ["and"] = { vals = tests } }
        end
        list[#list + 1] = { action = action }
    end
    return { priorityList = list }
end

-- below the level cap
function DP.Leveling()
    local level, cap = DP.Call(UnitLevel, "player"), DP.Call(GetMaxPlayerLevel)
    cap = type(cap) == "number" and cap > 1 and cap or 60
    return type(level) == "number" and level > 0 and level < cap
end

-- A class module made of lists taken from the simulator as they are: one rotation per list, picked by talents.
function DP.RegisterLists(class, def)
    local module = { title = def.title, note = def.note, modes = { "auto" }, words = {}, spells = {}, lists = true }
    local built = {}
    -- cooldowns the simulator fires by itself and so never names in its lists
    module.others = {}
    for _, id in ipairs(def.others or {}) do
        module.others[#module.others + 1] = id
        module.spells[id] = id
    end
    module.leveling, module.preset = def.leveling, def.cooldowns
    if def.leveling then
        def.lists[#def.lists + 1] = { key = "leveling", label = DP.L.leveling, apl = LevelingList(def.leveling), rows = def.leveling }
    end
    for _, list in ipairs(def.lists) do
        module.modes[#module.modes + 1] = list.key
        module.words[list.key] = list.label
    end
    module.Mode = function(setting)
        if module.words[setting] then return setting end
        return def.leveling and DP.Leveling() and "leveling" or def.Pick()
    end
    module.Rotation = function()
        local key = module.Mode(DP.db.mode)
        if built[key] == nil then
            built[key] = false
            for _, list in ipairs(def.lists) do
                if list.key == key then
                    local id = class .. ":" .. key
                    DP.db.marks[id] = DP.db.marks[id] or {}
                    local ok, rotation = pcall(DP.Compile, list.apl, list.label, DP.db.marks[id], def.cooldowns)
                    if ok then
                        rotation.title = def.title .. ": " .. list.label
                        rotation.Mode = function() return key end
                        built[key] = rotation
                    else
                        DP.Say("%s: %s", list.label, tostring(rotation))
                    end
                end
            end
        end
        return built[key] or nil
    end
    DP.modules[class] = module
end

function DP.Activate(class)
    local module = DP.modules[class]
    DP.classModule = module
    for key, value in pairs(module and module.defaults or {}) do
        if DP.db[key] == nil then DP.db[key] = value end
    end
    DP.Select()
    return module ~= nil
end

-- The rotation in use: an imported one when chosen, the one of the class module otherwise.
function DP.Select()
    local name = DP.CustomName()
    local own = name and DP.Custom(name)
    if name and not own then DP.db.mode = "auto" end
    local class = DP.classModule
    DP.module = own or (class and class.Rotation and class.Rotation()) or (class and not class.lists and class) or nil
    DP.spells = DP.module and DP.module.spells or {}
    DP.ForgetSpells()
end

function DP.Mode()
    local module = DP.module
    return module and module.Mode and module.Mode(DP.db.mode) or "auto"
end

function DP.Ready(key)
    local value = ready[key]
    if value == nil then
        value = DP.Usable(key) and (DP.Cooldown(key) or 1) <= 0
        ready[key] = value
    end
    return value
end

-- Every rotation keeps settings of its own: where each cooldown goes, and which spells are switched off. So two
-- imported rotations, or melee and ranged, can be set up differently and switched between.
function DP.RotationId()
    local own = DP.CustomName()
    return own and "custom:" .. own or (DP.class or "") .. ":" .. DP.Mode()
end

function DP.Profile()
    local id = DP.RotationId()
    local profile = DP.db.profiles[id]
    if not profile then
        profile = { cds = {}, off = {} }
        DP.db.profiles[id] = profile
    end
    return profile
end

-- A spell the player took out of the rotation for now: its rows are passed over until it is switched on again.
function DP.Off(key, profile)
    local id = DP.spells[key]
    return id ~= nil and (profile or DP.Profile()).off[id] == true
end

function DP.SetOff(key, off)
    local id = DP.spells[key]
    if not id then return end
    DP.Profile().off[id] = off or nil
    DP.SyncMenus()
end

-- The cooldowns of the rotation in use that the character knows: its own first, then racials and the like.
function DP.CooldownList()
    local module, list, seen = DP.module, {}, {}
    if not module or not module.cooldowns then return list end
    local function Add(key)
        if not seen[key] and DP.Known(key) then
            seen[key] = true
            list[#list + 1] = key
        end
    end
    local late = {}
    for _, key in ipairs(module.others or {}) do late[key] = true end
    local keys = module.order
    if not keys then
        keys = {}
        for key in pairs(module.spells) do keys[#keys + 1] = key end
        table.sort(keys)
    end
    for _, key in ipairs(keys) do
        if module.cooldowns[key] and not late[key] then Add(key) end
    end
    for _, key in ipairs(module.others or {}) do Add(key) end
    return list
end

-- a chain counts as a cooldown when one of its spells is one
local function Chained(module, row)
    for _, step in ipairs(row.steps or {}) do
        if module.cooldowns[step] then return true end
    end
    return false
end

local function Fits(row, state)
    return DP.Ready(row[1]) and (not row[2] or row[2](state))
end

-- The row would be next, but mana, rage or energy do not reach.
local function Short(row, state)
    local key = row[1]
    if not DP.Known(key) then return false end
    local usable, noPower = DP.Usable(key)
    return not usable and noPower and (DP.Cooldown(key) or 1) <= 0 and (not row[2] or row[2](state))
end

-- While the list is gone through: a row further up would be next and only lacks the power.
local waits = false
function DP.Waits()
    return waits
end

-- The next spell, the cooldowns to show beside it, the word for the feet, and the spell that only waits for power.
function DP.Decide()
    waits = false
    local module = DP.module
    for key in pairs(ready) do ready[key] = nil end
    if not module or not DP.db.enabled or not DP.Enemy("target") then return nil, {} end
    if DP.Call(UnitIsDeadOrGhost, "player") == true then return nil, {} end
    -- every spell is asked every time, also those no row gets to: what cools is noticed before the next cast
    for key in pairs(module.spells) do DP.Cooldown(key) end
    local mode = DP.Mode()
    local state = module.Look(mode)
    local now, profile = DP.Situation(), DP.Profile()
    local main, hints, hinted, wish = nil, {}, {}, nil
    -- a cooldown goes where its setting for the situation says: into the rotation, beside it, or nowhere
    local function Take(key)
        local where = DP.SpellMode(key, now, profile)
        if where == "rotation" then
            main = main or key
        elseif where == "hint" and not hinted[key] then
            hinted[key] = true
            hints[#hints + 1] = key
        end
    end
    local function Open(key)
        local where = DP.SpellMode(key, now, profile)
        return where == "hint" or (where == "rotation" and not main)
    end
    -- a started chain of spells goes on before anything else
    main = module.Urgent and module.Urgent() or nil
    -- trinkets the player switched on: once the fight runs, with the cooldowns
    for _, trinket in ipairs(DP.TrinketList()) do
        if DP.FightTime() >= 3 and Open(trinket.key) and DP.TrinketReady(trinket) then
            Take(trinket.key)
            DP.TrinketSaid(trinket)
        else
            DP.TrinketUnsaid(trinket)
        end
    end
    for _, row in ipairs(module.List(state, mode)) do
        local key = row[1]
        if not key then
            -- a row that only keeps the books; reached only while nothing above it was picked
            if not main and row[2] then row[2](state) end
        elseif key == "@cooldowns" then
            local met
            for _, other in ipairs(module.others or {}) do
                if not DP.Off(other, profile) and Open(other) then
                    if met == nil then met = not row[2] or row[2](state) or false end
                    if met and DP.Ready(other) then Take(other) end
                end
            end
        elseif DP.Off(key, profile) then
            -- taken out by the player
        elseif module.cooldowns and (module.cooldowns[key] or Chained(module, row)) then
            if Open(key) and Fits(row, state) then Take(key) end
        elseif not main then
            if Fits(row, state) then
                main = key
            elseif not wish and Short(row, state) then
                wish, waits = key, true
            end
        end
    end
    return main, hints, module.Walk and module.Walk(state, mode) or nil, state, not main and wish or nil
end

DPSPilot = DP
