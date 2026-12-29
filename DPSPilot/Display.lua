-- The icon on screen: next spell, cooldown hints beside it, the situation below, a word for the feet above.
local _, DP = ...
local Call, L = DP.Call, DP.L

local SIZE, SMALL, HINTS = 52, 30, 3
local TINT = { boss = { 1, .35, .3 }, trash = { 1, .82, .3 }, solo = { .45, .9, .55 } }
local frame

local function Art(parent, size)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(size, size)
    holder.rim = holder:CreateTexture(nil, "BACKGROUND")
    holder.rim:SetAllPoints()
    holder.rim:SetColorTexture(0, 0, 0, .9)
    holder.art = holder:CreateTexture(nil, "ARTWORK")
    holder.art:SetPoint("TOPLEFT", 2, -2)
    holder.art:SetPoint("BOTTOMRIGHT", -2, 2)
    holder.art:SetTexCoord(.08, .92, .08, .92)
    return holder
end

local function Place()
    local spot = DP.db.position
    frame:ClearAllPoints()
    if type(spot) == "table" then
        frame:SetPoint(spot[1], UIParent, spot[2], spot[3], spot[4])
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, -160)
    end
    -- sized part by part: a scaled frame would wander off its saved spot
    local scale = DP.db.scale
    frame:SetSize(SIZE * scale, SIZE * scale)
    frame.main:SetSize(SIZE * scale, SIZE * scale)
    for index, hint in ipairs(frame.hints) do
        hint:SetSize(SMALL * scale, SMALL * scale)
        hint:ClearAllPoints()
        hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMRIGHT", 4 + (index - 1) * (SMALL * scale + 3), 0)
    end
end

local function Create()
    frame = CreateFrame("Frame", "DPSPilotIcon", UIParent)
    frame:SetSize(SIZE, SIZE)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) if not DP.db.lock then self:StartMoving() end end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relative, x, y = self:GetPoint()
        DP.db.position = { point, relative, x, y }
    end)
    frame.main = Art(frame, SIZE)
    frame.main:SetPoint("CENTER")
    frame.hints = {}
    for index = 1, HINTS do
        local hint = Art(frame, SMALL)
        hint.rim:SetColorTexture(1, .8, .3, 1)
        frame.hints[index] = hint
    end
    frame.cue = frame:CreateFontString(nil, "OVERLAY")
    frame.cue:SetFont(STANDARD_TEXT_FONT, 24, "OUTLINE")
    frame.cue:SetPoint("BOTTOM", frame, "TOP", 0, 6)
    -- the only part that takes clicks while the icon is locked
    frame.label = CreateFrame("Button", nil, frame)
    frame.label:SetSize(SIZE + 40, 16)
    frame.label:SetPoint("TOP", frame, "BOTTOM", 0, -2)
    frame.label:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    frame.label.text = frame.label:CreateFontString(nil, "OVERLAY")
    frame.label.text:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    frame.label.text:SetPoint("CENTER")
    frame.label:SetScript("OnClick", function(_, button)
        if button == "RightButton" then DP.Options() else DP.NextSituation() end
    end)
    frame:Hide()
    Place()
end

function DP.PlaceIcon()
    if not frame then Create() end
    Place()
    frame:EnableMouse(not DP.db.lock)
end

local function Texture(key)
    local id = DP.Spell(key) or DP.spells[key]
    return id and Call(C_Spell and C_Spell.GetSpellTexture, id) or 134400
end

-- wish: nothing can be cast, this spell is next as soon as the power is there. Shown grey.
function DP.Show(main, hints, cue, wish)
    if not frame then Create() frame:EnableMouse(not DP.db.lock) end
    local module = DP.module
    local wanted = DP.db.icon and DP.db.enabled and module ~= nil
    local busy = main ~= nil or wish ~= nil or #hints > 0 or cue ~= nil
    if wanted and not DP.db.lock then
        busy = true
    elseif wanted and busy and not DP.db.always and not DP.InFight() then
        busy = false
    end
    if not (wanted and busy) then
        frame:Hide()
        return
    end
    frame.main:SetShown(main ~= nil or wish ~= nil)
    if main or wish then
        frame.main.art:SetTexture(Texture(main or wish))
        frame.main.art:SetDesaturated(main == nil)
        frame.main:SetAlpha(main and 1 or .55)
    end
    for index, hint in ipairs(frame.hints) do
        local key = hints[index]
        hint:SetShown(key ~= nil)
        if key then hint.art:SetTexture(Texture(key)) end
    end
    local word = cue and DP.db.cue and module.words and module.words[cue]
    frame.cue:SetText(word or "")
    if word then
        local color = module.cueColors and module.cueColors[cue] or { 1, 1, 1 }
        frame.cue:SetTextColor(color[1], color[2], color[3])
    end
    local text, now = DP.SituationText()
    local mode = DP.CooldownMode()
    frame.label.text:SetText(text .. (mode == "rotation" and "" or " · " .. L[mode]))
    frame.label.text:SetTextColor(TINT[now][1], TINT[now][2], TINT[now][3])
    frame:Show()
end

function DP.HideIcon()
    if frame then frame:Hide() end
end
