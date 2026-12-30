-- The icon on screen: next spell, cooldown hints beside it, the situation below, a word for the feet above.
local _, DP = ...
local Call, L = DP.Call, DP.L

local MEDIA = "Interface\\AddOns\\DPSPilot\\Media\\"
local SIZE, SMALL, HINTS = 52, 30, 3
local TINT = { boss = { 1, .35, .3 }, trash = { 1, .82, .3 }, solo = { .45, .9, .55 } }
local frame, picker

-- A spell icon with a rim, square or round.
local function Art(parent, size, r, g, b, a)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(size, size)
    holder.rim = holder:CreateTexture(nil, "BACKGROUND")
    holder.rim:SetAllPoints()
    holder.rim:SetColorTexture(r, g, b, a)
    holder.disc = holder:CreateTexture(nil, "BACKGROUND")
    holder.disc:SetAllPoints()
    holder.disc:SetTexture(MEDIA .. "dot")
    holder.disc:SetVertexColor(r, g, b, a)
    holder.art = holder:CreateTexture(nil, "ARTWORK")
    holder.art:SetPoint("TOPLEFT", 2, -2)
    holder.art:SetPoint("BOTTOMRIGHT", -2, 2)
    holder.art:SetTexCoord(.08, .92, .08, .92)
    if holder.CreateMaskTexture then
        holder.mask = holder:CreateMaskTexture()
        holder.mask:SetTexture(MEDIA .. "dot", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        holder.mask:SetAllPoints(holder.art)
    end
    function holder.Shape(self, round)
        round = round and self.mask ~= nil
        self.rim:SetShown(not round)
        self.disc:SetShown(round)
        if round == self.round then return end
        self.round = round
        if round then
            self.art:AddMaskTexture(self.mask)
        elseif self.mask then
            self.art:RemoveMaskTexture(self.mask)
        end
    end
    return holder
end

DP.IconArt = Art

local function Place()
    local spot = DP.db.position
    frame:ClearAllPoints()
    if type(spot) == "table" then
        frame:SetPoint(spot[1], UIParent, spot[2], spot[3], spot[4])
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, -160)
    end
    -- sized part by part: a scaled frame would wander off its saved spot
    local scale, round = DP.db.scale, DP.db.shape == "round"
    frame:SetSize(SIZE * scale, SIZE * scale)
    frame.main:SetSize(SIZE * scale, SIZE * scale)
    frame.main:Shape(round)
    for index, hint in ipairs(frame.hints) do
        hint:SetSize(SMALL * scale, SMALL * scale)
        hint:ClearAllPoints()
        hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMRIGHT", 4 + (index - 1) * (SMALL * scale + 3), 0)
        hint:Shape(round)
    end
end

-- A rounded plate with a rim in a colour of its own.
local function Plate(owner, radius)
    local UI = DP.UI
    owner.rim = UI.Shape(owner, "BACKGROUND", radius, UI.C.line)
    owner.rim:SetPoint("TOPLEFT", -1, 1)
    owner.rim:SetPoint("BOTTOMRIGHT", 1, -1)
    owner.rim:SetDrawLayer("BACKGROUND", -8)
    owner.fill = UI.Shape(owner, "BACKGROUND", radius, UI.C.back, .9)
    owner.fill:SetAllPoints()
    owner.fill:SetDrawLayer("BACKGROUND", -7)
end

-- Boss, trash, solo or automatic: picked directly, not cycled through.
local function TogglePicker(owner)
    local UI = DP.UI
    if not picker then
        picker = CreateFrame("Frame", "DPSPilotSituation", UIParent)
        picker:SetSize(248, 38)
        picker:SetFrameStrata("DIALOG")
        picker:SetClampedToScreen(true)
        picker:EnableMouse(true)
        local rim = UI.Shape(picker, "BACKGROUND", 8, UI.C.pit)
        rim:SetPoint("TOPLEFT", -1, 1)
        rim:SetPoint("BOTTOMRIGHT", 1, -1)
        rim:SetDrawLayer("BACKGROUND", -8)
        local body = UI.Shape(picker, "BACKGROUND", 7, UI.C.case)
        body:SetAllPoints()
        body:SetDrawLayer("BACKGROUND", -7)
        -- four lit fields as on the instrument: the chosen one glows
        local stops = { { "auto", L.knobAuto, UI.C.text }, { "boss", L.boss, TINT.boss }, { "trash", L.trash, TINT.trash }, { "solo", L.solo, TINT.solo } }
        for index, stop in ipairs(stops) do
            local tile = CreateFrame("Button", nil, picker)
            tile:SetSize(54, 24)
            tile:SetPoint("LEFT", 10 + (index - 1) * 58, 0)
            UI.Shape(tile, "BACKGROUND", 3, UI.C.pit):SetAllPoints()
            local light = UI.Shape(tile, "BORDER", 3, stop[3], .22)
            light:SetPoint("TOPLEFT", 1, -1)
            light:SetPoint("BOTTOMRIGHT", -1, 1)
            local word = UI.Text(tile, 13, UI.C.soft, stop[2], true)
            word:SetPoint("CENTER")
            tile:SetScript("OnClick", function()
                DP.SetSituation(stop[1])
                picker:Hide()
            end)
            UI.OnSync(function()
                local on = DP.db.situation == stop[1]
                light:SetShown(on)
                UI.Color(word, on and stop[3] or UI.C.soft)
            end)
        end
        -- a click anywhere else closes it
        picker:SetScript("OnEvent", function()
            if not picker:IsMouseOver() and not frame.label:IsMouseOver() then picker:Hide() end
        end)
        picker:SetScript("OnShow", function() picker:RegisterEvent("GLOBAL_MOUSE_DOWN") end)
        picker:SetScript("OnHide", function() picker:UnregisterEvent("GLOBAL_MOUSE_DOWN") end)
        tinsert(UISpecialFrames, "DPSPilotSituation")
        picker:Hide()
    end
    if picker:IsShown() then
        picker:Hide()
        return
    end
    picker:ClearAllPoints()
    picker:SetPoint("TOP", owner, "BOTTOM", 0, -4)
    DP.SyncMenus()
    picker:Show()
end

local function Create()
    local UI = DP.UI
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
    frame.main = Art(frame, SIZE, 0, 0, 0, .9)
    frame.main:SetPoint("CENTER")
    frame.hints = {}
    for index = 1, HINTS do frame.hints[index] = Art(frame, SMALL, 1, .8, .3, 1) end

    -- the word for the feet: a plate in the colour of the word
    frame.cue = CreateFrame("Frame", nil, frame)
    frame.cue:SetSize(96, 28)
    frame.cue:SetPoint("BOTTOM", frame, "TOP", 0, 8)
    Plate(frame.cue, 10)
    frame.cue.text = UI.Text(frame.cue, 19, UI.C.text, "", true)
    frame.cue.text:SetPoint("CENTER", 0, 0)
    frame.cue:Hide()

    -- the situation: the only part that takes clicks while the icon is locked
    local label = CreateFrame("Button", nil, frame)
    label:SetSize(110, 20)
    label:SetPoint("TOP", frame, "BOTTOM", 0, -6)
    label:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    Plate(label, 8)
    label.dot = UI.Image(label, "ARTWORK", "dot")
    label.dot:SetSize(8, 8)
    label.dot:SetPoint("LEFT", 9, 0)
    label.text = UI.Text(label, 13, UI.C.text, "", true)
    label.text:SetPoint("LEFT", 22, 0)
    label.mode = UI.Text(label, 13, UI.C.soft, "", true)
    label.mode:SetPoint("LEFT", label.text, "RIGHT", 7, 0)
    label:SetScript("OnClick", function(self, button)
        GameTooltip:Hide()
        if button == "RightButton" then DP.Options() else TogglePicker(self) end
    end)
    label:SetScript("OnEnter", function(self)
        UI.Paint(self.fill, UI.C.hover, .95)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L.situationTitle)
        GameTooltip:AddLine(L.labelLeft, .8, .83, .86)
        GameTooltip:AddLine(L.labelRight, .8, .83, .86)
        GameTooltip:Show()
    end)
    label:SetScript("OnLeave", function(self)
        UI.Paint(self.fill, UI.C.back, .9)
        GameTooltip:Hide()
    end)
    frame.label = label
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

local function ShowCue(module, cue)
    local word = cue and DP.db.cue and module.words and module.words[cue]
    frame.cue:SetShown(word ~= nil and word ~= false)
    if not word then return end
    local color = module.cueColors and module.cueColors[cue] or { 1, 1, 1 }
    frame.cue.text:SetText(word)
    frame.cue.text:SetTextColor(color[1], color[2], color[3])
    frame.cue.rim:SetVertexColor(color[1], color[2], color[3], .9)
    frame.cue:SetWidth(math.max(64, frame.cue.text:GetStringWidth() + 30))
end

local function ShowLabel()
    local label = frame.label
    label:SetShown(DP.db.label)
    if not DP.db.label then return end
    local text, now = DP.SituationText()
    -- cooldowns in the rotation are the plain case and need no word
    local word = DP.CooldownWord()
    local plain = word == L.rotation
    label.text:SetText(DP.UI.Upper(text))
    label.mode:SetText(plain and "" or DP.UI.Upper(word))
    label.dot:SetVertexColor(TINT[now][1], TINT[now][2], TINT[now][3], 1)
    label.rim:SetVertexColor(TINT[now][1], TINT[now][2], TINT[now][3], .55)
    local width = 22 + label.text:GetStringWidth() + 12
    if not plain then width = width + 7 + label.mode:GetStringWidth() end
    label:SetWidth(width)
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
    ShowCue(module, cue)
    ShowLabel()
    frame:Show()
end

function DP.HideIcon()
    if frame then frame:Hide() end
end
