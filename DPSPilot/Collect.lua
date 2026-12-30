-- Counts, fight by fight, what was suggested and what was cast, for every rotation on its own. Packed into one line
-- of text it can be sent back, so the lists of classes we cannot play ourselves get better. Numbers of spells and
-- their names only: no character, no realm, no target.
local _, DP = ...
local Call, L = DP.Call, DP.L

local SHORTEST, PAIRS, OTHERS, SETS = 6, 30, 15, 12
local ASK_AFTER, ASK_EVERY = 40, 5 * 86400
-- what fires on its own all the time and is nobody's decision: Auto Shot, Attack, Shoot
local QUIET = { [75] = true, [6603] = true, [5019] = true }
local fight, byName

local function Stats()
    local stats = DP.db.stats
    if not stats then
        -- the number tells two characters apart and nothing else: it stands for nothing outside of this file
        stats = { id = ("%08x"):format(math.random(1, 2147483646)), since = time(), fights = 0, sets = {} }
        DP.db.stats = stats
    end
    return stats
end

DP.Stats = Stats

local function Add(list, key, limit)
    if list[key] then
        list[key] = list[key] + 1
    elseif not limit or limit > 0 then
        list[key] = 1
        return true
    end
end

local function Size(list)
    local count = 0
    for _ in pairs(list) do count = count + 1 end
    return count
end

function DP.CountStarts()
    fight, byName = nil, nil
    if not DP.db.collect or not DP.module then return end
    fight = { id = DP.RotationId(), said = {}, cast = {}, swaps = {}, others = {}, hinted = {}, casts = 0, followed = 0, hints = 0, enemies = 0 }
    byName = {}
    for key, id in pairs(DP.spells) do
        local name = DP.Name(key)
        if name then byName[name] = id end
    end
end

-- what the icon shows right now
function DP.CountLook(main, hints)
    if not fight then return end
    local id = main and DP.spells[main] or nil
    if id ~= fight.main then
        fight.main = id
        if id then Add(fight.said, id) end
    end
    for key in pairs(fight.hinted) do fight.hinted[key] = nil end
    for _, key in ipairs(hints) do fight.hinted[DP.spells[key] or 0] = true end
    fight.enemies = math.max(fight.enemies, DP.CountPlates())
end

function DP.CountCast(spellID)
    spellID = DP.Read(spellID)
    if not fight or not spellID or QUIET[spellID] then return end
    local name = Call(C_Spell and C_Spell.GetSpellName, spellID)
    -- by name: the spell cast can be another rank than the one the list names
    local id = name and byName[name]
    if not id then
        Add(fight.others, spellID, OTHERS - Size(fight.others))
        return
    end
    fight.casts = fight.casts + 1
    Add(fight.cast, id)
    if id == fight.main then
        fight.followed = fight.followed + 1
    elseif fight.hinted[id] then
        fight.hints = fight.hints + 1
    else
        local pair = (fight.main or 0) .. ">" .. id
        Add(fight.swaps, pair, PAIRS - Size(fight.swaps))
    end
end

local function Merge(into, from, limit)
    for key, count in pairs(from) do
        if into[key] then
            into[key] = into[key] + count
        elseif not limit or Size(into) < limit then
            into[key] = count
        end
    end
end

function DP.CountEnds()
    local done = fight
    fight, byName = nil, nil
    if not done or DP.FightTime() < SHORTEST or done.casts == 0 then return end
    local stats = Stats()
    local set = stats.sets[done.id]
    if not set then
        if Size(stats.sets) >= SETS then return end
        set = { fights = 0, seconds = 0, casts = 0, followed = 0, hints = 0, enemies = 0, boss = 0, trash = 0, solo = 0,
            said = {}, cast = {}, swaps = {}, others = {} }
        stats.sets[done.id] = set
    end
    local now = DP.Situation()
    set[now] = set[now] + 1
    set.fights = set.fights + 1
    set.seconds = set.seconds + math.floor(DP.FightTime() + .5)
    set.casts, set.followed, set.hints = set.casts + done.casts, set.followed + done.followed, set.hints + done.hints
    set.enemies = set.enemies + done.enemies
    local rotation = DP.module
    set.unknown = rotation and rotation.skipped and rotation.skipped.spells or nil
    Merge(set.said, done.said)
    Merge(set.cast, done.cast)
    Merge(set.swaps, done.swaps, PAIRS)
    Merge(set.others, done.others, OTHERS)
    stats.fights = stats.fights + 1
    if stats.fights >= ASK_AFTER and time() - (stats.told or 0) >= ASK_EVERY then
        stats.told = time()
        DP.Say(L.collectAsk, stats.fights)
    end
end

-- Plain JSON, written here so the text is the same on every client: keys in order, whole numbers, no spaces.
local function Json(value)
    local kind = type(value)
    if kind == "table" then
        local parts = {}
        if #value > 0 then
            for index, item in ipairs(value) do parts[index] = Json(item) end
            return "[" .. table.concat(parts, ",") .. "]"
        end
        local keys = {}
        for key in pairs(value) do keys[#keys + 1] = tostring(key) end
        table.sort(keys)
        for index, key in ipairs(keys) do
            local item = value[key]
            if item == nil then item = value[tonumber(key)] end
            parts[index] = Json(key) .. ":" .. Json(item)
        end
        return "{" .. table.concat(parts, ",") .. "}"
    elseif kind == "string" then
        return '"' .. value:gsub('[%c"\\]', function(char) return ("\\u%04x"):format(char:byte()) end) .. '"'
    elseif kind == "number" then
        return ("%d"):format(value)
    end
    return tostring(value)
end

function DP.Collected()
    local stats = DP.db.stats
    return stats and stats.fights or 0
end

-- Everything counted so far as one line: packed where the client can, plain otherwise.
function DP.DataText()
    local stats = DP.db.stats
    if not stats or stats.fights == 0 then return nil end
    local names = {}
    local function Name(id)
        id = tonumber(id)
        if id and id > 0 and not names[id] then names[id] = Call(C_Spell and C_Spell.GetSpellName, id) or "?" end
    end
    for _, set in pairs(stats.sets) do
        for id in pairs(set.said) do Name(id) end
        for id in pairs(set.cast) do Name(id) end
        for id in pairs(set.others) do Name(id) end
        for pair in pairs(set.swaps) do
            local from, to = pair:match("^(%d+)>(%d+)$")
            Name(from)
            Name(to)
        end
    end
    local text = Json({
        format = 1, addon = DP.version or "", id = stats.id, since = stats.since, till = time(), fights = stats.fights,
        class = DP.class or "", level = Call(UnitLevel, "player") or 0, locale = GetLocale(), build = select(4, GetBuildInfo()) or 0,
        talents = DP.TalentList(), sets = stats.sets, names = names, trinkets = stats.trinkets,
    })
    local pack = C_EncodingUtil
    if pack and pack.CompressString and pack.EncodeBase64 then
        local ok, small = pcall(pack.CompressString, text)
        local fine, coded = pcall(pack.EncodeBase64, ok and small or "")
        if ok and fine and type(coded) == "string" and coded ~= "" then return "DPSP1:" .. coded end
    end
    return "DPSP0:" .. text
end

-- sent: counting starts over, the number of this character stays
function DP.DataSent()
    local stats = Stats()
    stats.sets, stats.trinkets, stats.fights, stats.since, stats.told = {}, nil, 0, time(), nil
    DP.Say(L.collectThanks)
end
