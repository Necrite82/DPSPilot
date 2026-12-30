-- Experimental: a trinket with a use effect counts as a cooldown of its own. It stays off until the player switches
-- it on for a situation. Nobody here could try this in the game, so every step notes what the client answered:
-- /dpp report carries those notes.
local _, DP = ...
local Call, Read = DP.Call, DP.Read

local SLOTS = { 13, 14 }
-- using one trinket locks the other for a while; without a length read from the game a cooldown is taken as long
local LOCKOUT, GUESS = 20, 120
local list, used = {}, {}
local lastUse, lastItem = 0, nil

local function Note(trinket, field, value)
    trinket[field] = value
    if not DP.db.collect then return end
    local stats = DP.Stats()
    stats.trinkets = stats.trinkets or {}
    local notes = stats.trinkets[trinket.item] or { spell = trinket.spell or 0, uses = 0, said = 0 }
    stats.trinkets[trinket.item] = notes
    if type(value) == "number" and (field == "uses" or field == "said") then
        notes[field] = notes[field] + 1
    else
        notes[field] = value
    end
end

-- What sits in the two slots right now. An item the client has not loaded yet is asked for again at the next look.
local function Look()
    list = {}
    for key in pairs(DP.trinkets) do DP.trinkets[key] = nil end
    for _, slot in ipairs(SLOTS) do
        local item = Call(GetInventoryItemID, "player", slot)
        local ask = C_Item and C_Item.GetItemSpell or GetItemSpell
        if type(item) == "number" and type(ask) == "function" then
            local ok, spellName, spellID = pcall(ask, item)
            spellName, spellID = ok and Read(spellName), ok and Read(spellID)
            if spellName or spellID then
                local trinket = {
                    key = "trinket" .. slot, slot = slot, item = item, spell = spellID, spellName = spellName,
                    name = Call(C_Item and C_Item.GetItemNameByID, item) or spellName or ("Item " .. item),
                    icon = Call(C_Item and C_Item.GetItemIconByID, item) or Call(GetInventoryItemTexture, "player", slot),
                }
                list[#list + 1] = trinket
                DP.trinkets[trinket.key] = trinket
            end
        end
    end
end

local stale = true
function DP.TrinketsChanged()
    stale = true
end

function DP.TrinketList()
    if stale then
        stale = false
        Look()
    end
    return list
end

-- Ready by what the game shows of the cooldown, or by our own clock from the moment it was used.
function DP.TrinketReady(trinket)
    local now = GetTime()
    if lastItem ~= trinket.item and now - lastUse < LOCKOUT then return false end
    local ok, start, length = pcall(GetInventoryItemCooldown, "player", trinket.slot)
    start, length = ok and Read(start), ok and Read(length)
    if type(start) == "number" and type(length) == "number" then
        if trinket.read ~= "shown" then Note(trinket, "read", "shown") end
        -- the short lock after the other trinket is no cooldown of this one
        if length > LOCKOUT + 10 and DP.db.lengths["item:" .. trinket.item] ~= length then
            DP.db.lengths["item:" .. trinket.item] = length
            Note(trinket, "length", length)
        end
        return start == 0 or start + length - now <= 0
    end
    if trinket.read ~= "hidden" then Note(trinket, "read", "hidden") end
    local since = used[trinket.item]
    return not since or now - since >= (DP.db.lengths["item:" .. trinket.item] or GUESS)
end

-- a trinket's use arrives like a spell cast, with the spell of its effect
function DP.TrinketCast(spellID)
    spellID = Read(spellID)
    if not spellID then return end
    local name
    for _, trinket in ipairs(DP.TrinketList()) do
        if trinket.spell ~= spellID and trinket.spellName then
            name = name or Call(C_Spell and C_Spell.GetSpellName, spellID)
        end
        if trinket.spell == spellID or (name and name == trinket.spellName) then
            used[trinket.item], lastUse, lastItem = GetTime(), GetTime(), trinket.item
            Note(trinket, "uses", 1)
            return
        end
    end
end

-- counted when it becomes the suggestion or a hint, for the notes
function DP.TrinketSaid(trinket)
    if trinket.shown then return end
    trinket.shown = true
    Note(trinket, "said", 1)
end

function DP.TrinketUnsaid(trinket)
    trinket.shown = false
end

-- for /dpp test and the report: what the client told about each trinket
function DP.TrinketLines()
    local lines = {}
    for _, trinket in ipairs(DP.TrinketList()) do
        DP.TrinketReady(trinket)
        local length = DP.db.lengths["item:" .. trinket.item]
        lines[#lines + 1] = ("trinket slot=%d item=%d spell=%s cooldown=%s length=%s used=%s boss=%s trash=%s solo=%s"):format(
            trinket.slot, trinket.item, tostring(trinket.spell), tostring(trinket.read), tostring(length), tostring(used[trinket.item] ~= nil),
            DP.SpellMode(trinket.key, "boss"), DP.SpellMode(trinket.key, "trash"), DP.SpellMode(trinket.key, "solo"))
    end
    return lines
end
