-- Finds the action buttons by the name of their spell and puts a coloured frame on them.
local _, DP = ...
local Call, Read = DP.Call, DP.Read

local BARS = {
    { "ActionButton", 12 }, { "MultiBarBottomLeftButton", 12 }, { "MultiBarBottomRightButton", 12 },
    { "MultiBarRightButton", 12 }, { "MultiBarLeftButton", 12 }, { "MultiBar5Button", 12 }, { "MultiBar6Button", 12 },
    { "MultiBar7Button", 12 }, { "EABButton", 180 }, { "BT4Button", 180 }, { "DominosActionButton", 180 },
}
for bar = 1, 10 do BARS[#BARS + 1] = { "ElvUI_Bar" .. bar .. "Button", 12 } end

local MEDIA = "Interface\\AddOns\\DPSPilot\\Media\\"
local COLORS = { next = { .25, 1, .8 }, hint = { 1, .8, .3 } }
local buttons, overlays, lit = {}, {}, {}
local stale = true

local function Slot(button)
    local slot = Call(button.GetAttribute, button, "action")
    if type(slot) ~= "number" or slot == 0 then slot = Read(button.action) end
    if (type(slot) ~= "number" or slot == 0) and button.CalculateAction then slot = Call(button.CalculateAction, button) end
    return type(slot) == "number" and slot > 0 and slot or nil
end

local function SpellOn(button)
    -- LibActionButton knows its spell itself
    local id = button.GetSpellId and Call(button.GetSpellId, button)
    if type(id) == "number" then return id end
    local slot = Slot(button)
    if not slot or Call(HasAction, slot) ~= true then return end
    local ok, kind, action, sub = pcall(GetActionInfo, slot)
    if not ok then return end
    kind, action = Read(kind), Read(action)
    if kind == "spell" then return action end
    -- a trinket on the bar: second value
    if kind == "item" then return nil, action end
    if kind == "macro" then
        -- newer clients hand out the spell of the macro itself, older ones the number of the macro
        if Read(sub) == "spell" then return action end
        return Call(GetMacroSpell, action)
    end
end

local function Scan()
    stale = false
    buttons = {}
    for _, bar in ipairs(BARS) do
        for index = 1, bar[2] do
            local button = _G[bar[1] .. index]
            local id, item
            if type(button) == "table" then id, item = SpellOn(button) end
            local name = id and Call(C_Spell and C_Spell.GetSpellName, id) or item and Call(C_Item and C_Item.GetItemNameByID, item)
            if name then
                buttons[name] = buttons[name] or {}
                table.insert(buttons[name], button)
            end
        end
    end
end

function DP.ButtonsChanged()
    stale = true
end

function DP.ButtonCount()
    if stale then Scan() end
    local count = 0
    for _, list in pairs(buttons) do count = count + #list end
    return count
end

-- round: a ring and a disc instead of the square frame, for bars with round buttons
local function Ring(button, kind)
    local frame = CreateFrame("Frame", nil, button)
    frame:SetPoint("TOPLEFT", -3, 3)
    frame:SetPoint("BOTTOMRIGHT", 3, -3)
    frame:SetFrameLevel((button:GetFrameLevel() or 1) + 6)
    local color = COLORS[kind]
    local ring = frame:CreateTexture(nil, "OVERLAY")
    ring:SetAllPoints()
    ring:SetTexture(MEDIA .. "ring")
    ring:SetVertexColor(color[1], color[2], color[3], 1)
    local fill = frame:CreateTexture(nil, "ARTWORK")
    fill:SetAllPoints()
    fill:SetTexture(MEDIA .. "dot")
    fill:SetVertexColor(color[1], color[2], color[3], .22)
    fill:SetBlendMode("ADD")
    frame:Hide()
    return frame
end

local function Overlay(button, kind)
    local set = overlays[button] or {}
    overlays[button] = set
    if DP.db.shape == "round" then
        set[kind .. "Round"] = set[kind .. "Round"] or Ring(button, kind)
        return set[kind .. "Round"]
    end
    if set[kind] then return set[kind] end
    local frame = CreateFrame("Frame", nil, button)
    frame:SetPoint("TOPLEFT", -2, 2)
    frame:SetPoint("BOTTOMRIGHT", 2, -2)
    frame:SetFrameLevel((button:GetFrameLevel() or 1) + 6)
    local color = COLORS[kind]
    local function Edge(a, b, width, height)
        local edge = frame:CreateTexture(nil, "OVERLAY")
        edge:SetColorTexture(color[1], color[2], color[3], 1)
        edge:SetPoint(a)
        edge:SetPoint(b)
        if width then edge:SetWidth(width) else edge:SetHeight(height) end
    end
    Edge("TOPLEFT", "TOPRIGHT", nil, 3)
    Edge("BOTTOMLEFT", "BOTTOMRIGHT", nil, 3)
    Edge("TOPLEFT", "BOTTOMLEFT", 3)
    Edge("TOPRIGHT", "BOTTOMRIGHT", 3)
    local fill = frame:CreateTexture(nil, "ARTWORK")
    fill:SetAllPoints()
    fill:SetColorTexture(color[1], color[2], color[3], .22)
    fill:SetBlendMode("ADD")
    frame:Hide()
    set[kind] = frame
    return frame
end

local function Dark()
    for frame in pairs(lit) do
        frame:Hide()
        lit[frame] = nil
    end
end

-- next: name of the spell to cast; hints: names of the cooldowns to show in gold
function DP.Light(next, hints)
    if stale then Scan() end
    local want = {}
    local function Add(name, kind)
        for _, button in ipairs(name and buttons[name] or {}) do want[Overlay(button, kind)] = true end
    end
    Add(next, "next")
    for _, name in ipairs(hints or {}) do
        if name ~= next then Add(name, "hint") end
    end
    for frame in pairs(lit) do
        if not want[frame] then
            frame:Hide()
            lit[frame] = nil
        end
    end
    for frame in pairs(want) do
        if not lit[frame] then
            frame:Show()
            lit[frame] = true
        end
    end
end

function DP.LightsOut()
    Dark()
end

