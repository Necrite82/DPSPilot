-- The rotations for the way up, played with every set of spells and talents a character can have.
-- VALID: the spells and talents the simulator knows for the class, id -> { name, level } (tests/data/spells.json).
assert(loadfile(TESTS .. "/client.lua"))()
Reset()
local DP = {}
for line in io.lines(ROOT .. "/DPSPilot/DPSPilot.toc") do
    local file = line:match("^(%S+%.lua)%s*$")
    if file then assert(loadfile(ROOT .. "/DPSPilot/" .. file))("DPSPilot", DP) end
end
local core = frames[#frames]
local function Event(e, ...) core.scripts.OnEvent(core, e, ...) end
local function S(id) return "Spell " .. id end
Event("ADDON_LOADED", "DPSPilot"); Event("PLAYER_LOGIN")
local class = DP.classModule
local rows = assert(class and class.leveling, CLASS .. ": a list for the way up")
local GATES = { "instant", "glow", "combo", "targets", "quick" }
local SLOTS = { Fire = 1, Earth = 2, Water = 3, Air = 4 }

-- every spell a row casts, and every spell or talent a row asks about
local casts, all, seen, plain, gated, slot, procs, points, forms, isForm = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
local function Add(id)
    assert(type(id) == "number", CLASS .. ": a row names " .. tostring(id))
    assert(VALID[id], CLASS .. ": " .. id .. " is not a spell or talent of the class in the simulator")
    if not seen[id] then seen[id] = true; all[#all + 1] = id end
end
local function Each(value, each)
    for _, id in ipairs(type(value) == "table" and value or { value }) do each(id) end
end
for index, row in ipairs(rows) do
    local id = row[1]
    Add(id)
    if casts[id] == nil then casts[id] = true; gated[id] = true end
    local bare, held = true, false
    for key in pairs(row) do
        if key ~= 1 then bare = false end
    end
    for _, gate in ipairs(GATES) do held = held or row[gate] ~= nil end
    if not held then gated[id] = false end
    if row.instant or row.glow or row.quick then procs[id] = true end
    -- what a row wants to be absent is a form or a stance: the fights go through each of them
    for _, form in ipairs(row.without or {}) do
        if not isForm[form] then isForm[form] = true; forms[#forms + 1] = form end
    end
    if row.combo then points[id] = true end
    if bare and not (class.preset and class.preset[id]) then plain[id] = true end
    Each(row.lacking, Add) Each(row.knows, Add) Each(row.with, Add) Each(row.on, Add) Each(row.ready, Add)
    Each(row.off, Add) Each(row.without, Add) Each(row.rank and row.rank[1], Add)
    for part = 1, 2 do Each(row.atleast and row.atleast[part], Add) end
    if type(row.instant) == "number" then Add(row.instant) end
    for part = 1, 2 do Each(row.more and row.more[part], Add) end
    if row.totem then
        slot[id] = assert(SLOTS[row.totem[1]], CLASS .. ": row " .. index .. " names no element")
        for other = 2, #row.totem do Add(row.totem[other]) end
    end
end
for _, id in ipairs(class.others or {}) do Add(id) end
for id in pairs(class.preset or {}) do assert(VALID[id], CLASS .. ": cooldown " .. id .. " is not in the simulator") end

-- From its first level on a class has something to press: the spells it has learned by then, no talents.
Reset({ level = 2 })
DP.Select()
assert(DP.Mode() == "leveling", CLASS .. " plays " .. DP.Mode())
local function World(known, good, form)
    local world_ = { level = 30, aurasHidden = true, known = {}, combo = good and 5 or 0, cast = {}, lit = {}, cooling = {},
        forms = forms, form = form or 0,
        -- enemies around: three more in the good world, the target alone in the bad one
        units = good and { nameplate1 = { near = true }, nameplate2 = { near = true }, nameplate3 = { near = true } } or {} }
    for _, id in ipairs(all) do
        if not known[id] then world_.known[S(id)] = false end
        world_.cast[id] = good and 0 or 9
        world_.lit[id] = good or nil
    end
    return world_
end
local function Start(world_)
    now = now + 900
    Event("PLAYER_REGEN_ENABLED")
    for totem = 1, 4 do Event("PLAYER_TOTEM_UPDATE", totem) end
    Reset(world_); DP.ForgetSpells()
    Event("PLAYER_REGEN_DISABLED")
end
local function First(world_)
    Start(world_)
    local main, hints, _, _, wish = DP.Decide()
    return main or wish or hints[1]
end
for level = 1, 59 do
    local known = {}
    for _, id in ipairs(all) do
        local about = VALID[id]
        if casts[id] and not about.talent and about.level <= level then known[id] = true end
    end
    assert(First(World(known, false)), CLASS .. ": nothing to press at level " .. level)
end

-- A fight of thirty steps of a second and a half. A spell rests as long as the game makes it. A proc is used up by
-- the cast it was for and a finisher takes the combo points: both take a few steps to come back.
local function Rest(id)
    local cooling = VALID[id].cooling or 0
    return cooling > 0 and math.max(2, math.min(8, math.ceil(cooling / 1.5))) or 0
end
local function Fight(known, good, form)
    local world_ = World(known, good, form)
    Start(world_)
    local pressed, rest, silent, spent, empty = {}, {}, 0, {}, 0
    for step = 1, 30 do
        world_.cooling = {}
        for id, back in pairs(rest) do
            if back > step then world_.cooling[id] = true end
        end
        if good then
            for id in pairs(procs) do
                local gone = (spent[id] or 0) > step
                world_.cast[id], world_.lit[id] = gone and 9 or 0, not gone or nil
            end
            world_.combo = empty > step and 0 or 5
        end
        Reset(world_); DP.ForgetSpells()
        local main, hints = DP.Decide()
        for _, hint in ipairs(hints) do pressed[DP.spells[hint]] = true end
        local id = main and DP.spells[main]
        if id then
            assert(known[id], CLASS .. ": suggests " .. id .. ", which is not learned")
            pressed[id] = true
            Event("UNIT_SPELLCAST_SUCCEEDED", "player", "x", id)
            if slot[id] then Event("PLAYER_TOTEM_UPDATE", slot[id]) end
            rest[id] = step + Rest(id)
            if procs[id] then spent[id] = step + 5 end
            if points[id] then empty = step + 5 end
        else
            silent = silent + 1
        end
        now = now + 1.5
    end
    return pressed, silent
end

-- which sets of spells: all of them when they are few, else a fixed sample that holds the small and the large ones
local sets = {}
local function Set(pick)
    local known = {}
    for index, id in ipairs(all) do
        if pick(index, id) then known[id] = true end
    end
    sets[#sets + 1] = known
end
local count = #all
if count <= 11 then
    for mask = 0, 2 ^ count - 1 do
        Set(function(index) return math.floor(mask / 2 ^ (index - 1)) % 2 == 1 end)
    end
else
    Set(function() return false end)
    Set(function() return true end)
    for one = 1, count do
        Set(function(index) return index == one end)
        Set(function(index) return index ~= one end)
        for two = one + 1, count do
            Set(function(index) return index == one or index == two end)
            Set(function(index) return index ~= one and index ~= two end)
        end
    end
    local seed = 7
    local function Random(n) seed = (seed * 1103515245 + 12345) % 2147483648; return math.floor(seed / 65536) % n end
    for _ = 1, SAMPLE or 400 do
        local share = 1 + Random(9)
        Set(function() return Random(10) < share end)
    end
end

local reached, stats = {}, {}
for _, id in ipairs(all) do stats[id] = { known = 0, pressed = 0, with = {} } end
for _, good in ipairs({ true, false }) do
    for index = 1, 3 do Event(good and "NAME_PLATE_UNIT_ADDED" or "NAME_PLATE_UNIT_REMOVED", "nameplate" .. index) end
    for number, known in ipairs(sets) do
        -- each character in one of the forms, or in none
        local pressed = Fight(known, good, number % (#forms + 1))
        for id in pairs(pressed) do
            reached[id] = true
            -- a row that waits for a proc, for combo points or for more enemies stays shut without them
            assert(good or not gated[id], CLASS .. ": " .. id .. " is suggested without its proc, points or enemies")
        end
        -- a spell that needs nothing but to be learned: no fight goes by without a word
        local has = false
        for id in pairs(plain) do has = has or known[id] end
        if has then assert(next(pressed), CLASS .. ": silent with a plain attack learned") end
        if good then
            for _, id in ipairs(all) do
                if known[id] and casts[id] then
                    local stat = stats[id]
                    stat.known = stat.known + 1
                    if pressed[id] then
                        stat.pressed = stat.pressed + 1
                    else
                        for _, other in ipairs(all) do
                            if known[other] and other ~= id then stat.with[other] = (stat.with[other] or 0) + 1 end
                        end
                    end
                end
            end
        end
    end
end
-- Every row has a character it speaks to: the one who knows the spell and what the row asks for, and nothing else.
for _, row in ipairs(rows) do
    local known = { [row[1]] = true }
    local function Know(id) known[id] = true end
    Each(row.knows, Know) Each(row.on, Know) Each(row.ready, Know) Each(row.rank and row.rank[1], Know)
    Each(row.with and row.with[1], Know) Each(row.more and row.more[1], Know)
    for form = 0, #forms do
        for id in pairs((Fight(known, true, form))) do reached[id] = true end
    end
end
for _, id in ipairs(all) do
    if casts[id] then assert(reached[id], CLASS .. ": " .. id .. " (" .. VALID[id].name .. ") is never suggested, whatever is learned") end
end

-- for reading: how often each spell comes up among the characters that know it, and what they know when it does not
local lines = {}
for _, id in ipairs(all) do
    local stat = stats[id]
    if casts[id] then
        local missing, most = stat.known - stat.pressed, {}
        for other, times in pairs(stat.with) do
            if times == missing then most[#most + 1] = VALID[other].name end
        end
        table.sort(most)
        lines[#lines + 1] = ("  %-28s level %2d  suggested in %3d %% of %d%s"):format(VALID[id].name, VALID[id].level,
            stat.known > 0 and math.floor(100 * stat.pressed / stat.known + .5) or 0, stat.known,
            missing > 0 and #most > 0 and "; never next to " .. table.concat(most, ", ") or "")
    end
end
REPORT = table.concat(lines, "\n")
RESULT = ("leveling: %d spells and talents, %d characters, two fights each"):format(count, #sets)
