-- Reads JSON text into Lua tables. Only what an export of the simulator needs: no \u escapes beyond plain copies.
local _, DP = ...

local ESCAPES = { b = "\b", f = "\f", n = "\n", r = "\r", t = "\t" }

local function Fail(text, at, what)
    error(("%s (%d)"):format(what, at), 0)
end

local Value

local function Space(text, at)
    return text:find("%S", at) or #text + 1
end

local function String(text, at)
    local out, from = {}, at + 1
    while true do
        local stop = text:find('["\\]', from)
        if not stop then Fail(text, at, "open string") end
        out[#out + 1] = text:sub(from, stop - 1)
        if text:sub(stop, stop) == '"' then return table.concat(out), stop + 1 end
        local mark = text:sub(stop + 1, stop + 1)
        if mark == "u" then
            local code = tonumber(text:sub(stop + 2, stop + 5), 16)
            out[#out + 1] = code and code < 128 and string.char(code) or "?"
            from = stop + 6
        else
            out[#out + 1] = ESCAPES[mark] or mark
            from = stop + 2
        end
    end
end

local function List(text, at)
    local out, count = {}, 0
    at = Space(text, at + 1)
    if text:sub(at, at) == "]" then return out, at + 1 end
    while true do
        -- counted by hand: a null leaves a gap, and the next entry must not slide into it
        count = count + 1
        out[count], at = Value(text, at)
        at = Space(text, at)
        local mark = text:sub(at, at)
        if mark == "]" then return out, at + 1 end
        if mark ~= "," then Fail(text, at, "list") end
        at = at + 1
    end
end

local function Object(text, at)
    local out = {}
    at = Space(text, at + 1)
    if text:sub(at, at) == "}" then return out, at + 1 end
    while true do
        at = Space(text, at)
        if text:sub(at, at) ~= '"' then Fail(text, at, "name") end
        local key
        key, at = String(text, at)
        at = Space(text, at)
        if text:sub(at, at) ~= ":" then Fail(text, at, "colon") end
        out[key], at = Value(text, at + 1)
        at = Space(text, at)
        local mark = text:sub(at, at)
        if mark == "}" then return out, at + 1 end
        if mark ~= "," then Fail(text, at, "object") end
        at = at + 1
    end
end

function Value(text, at)
    at = Space(text, at)
    local mark = text:sub(at, at)
    if mark == "{" then return Object(text, at) end
    if mark == "[" then return List(text, at) end
    if mark == '"' then return String(text, at) end
    if text:sub(at, at + 3) == "true" then return true, at + 4 end
    if text:sub(at, at + 4) == "false" then return false, at + 5 end
    if text:sub(at, at + 3) == "null" then return nil, at + 4 end
    local number = text:match("^-?[0-9]+%.?[0-9]*[eE]?[-+]?[0-9]*", at)
    if not number or number == "" then Fail(text, at, "value") end
    return tonumber(number), at + #number
end

-- the table, or nil and what went wrong
function DP.Json(text)
    if type(text) ~= "string" then return nil, "no text" end
    local ok, result = pcall(Value, text, 1)
    if not ok then return nil, result end
    return result
end
