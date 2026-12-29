local _, DP = ...

local MEDIA = "Interface\\AddOns\\DPSPilot\\Media\\"
local UI = {}
DP.UI = UI

UI.C = {
    back = { .030, .052, .058 }, side = { .044, .076, .083 }, card = { .064, .108, .116 }, hover = { .090, .148, .158 },
    line = { .16, .25, .26 }, accent = { .20, .80, .66 }, text = { .92, .97, .96 }, soft = { .56, .68, .68 }, off = { .20, .29, .30 },
    ink = { .02, .09, .08 }, gold = { 1, .80, .35 },
}
local C = UI.C

local syncs = {}
-- UI.scope collects the updates of a page that gets rebuilt, UI.extra holds those of the one on screen
function DP.SyncMenus()
    for _, sync in ipairs(syncs) do sync() end
    for _, sync in ipairs(UI.extra or {}) do sync() end
end
function UI.OnSync(fn)
    local list = UI.scope or syncs
    list[#list + 1] = fn
end

-- A filled box with round corners: four quarter circles and three bars, tied
-- to an invisible base that carries size and position.
local Shape = {}
Shape.__index = Shape

function UI.Shape(parent, layer, radius, color, alpha)
    local base = parent:CreateTexture(nil, layer)
    local shape = setmetatable({ base = base, parts = {} }, Shape)
    local function part(file)
        local texture = parent:CreateTexture(nil, layer)
        texture:SetTexture(file)
        shape.parts[#shape.parts + 1] = texture
        return texture
    end
    for _, corner in ipairs({ { "TOPLEFT", 0, 0 }, { "TOPRIGHT", .5, 0 }, { "BOTTOMLEFT", 0, .5 }, { "BOTTOMRIGHT", .5, .5 } }) do
        local texture = part(MEDIA .. "dot")
        texture:SetSize(radius, radius)
        texture:SetPoint(corner[1], base)
        texture:SetTexCoord(corner[2], corner[2] + .5, corner[3], corner[3] + .5)
    end
    local white = "Interface\\Buttons\\WHITE8X8"
    local middle, left, right = part(white), part(white), part(white)
    middle:SetPoint("TOPLEFT", base, radius, 0)
    middle:SetPoint("BOTTOMRIGHT", base, -radius, 0)
    left:SetPoint("TOPLEFT", base, 0, -radius)
    left:SetPoint("BOTTOMRIGHT", base, "BOTTOMLEFT", radius, radius)
    right:SetPoint("TOPRIGHT", base, 0, -radius)
    right:SetPoint("BOTTOMLEFT", base, "BOTTOMRIGHT", -radius, radius)
    if color then shape:SetVertexColor(color[1], color[2], color[3], alpha or 1) end
    return shape
end

for _, name in ipairs({ "SetPoint", "SetAllPoints", "ClearAllPoints", "SetSize", "SetWidth", "SetHeight" }) do
    Shape[name] = function(self, ...) self.base[name](self.base, ...) end
end
for _, name in ipairs({ "SetVertexColor", "SetAlpha", "SetShown", "Show", "Hide", "SetDrawLayer" }) do
    Shape[name] = function(self, ...)
        for _, texture in ipairs(self.parts) do texture[name](texture, ...) end
    end
end

function UI.Image(parent, layer, file, color)
    local texture = parent:CreateTexture(nil, layer)
    texture:SetTexture(MEDIA .. file)
    if color then texture:SetVertexColor(color[1], color[2], color[3], 1) end
    return texture
end

local function paint(texture, color, alpha) texture:SetVertexColor(color[1], color[2], color[3], alpha or 1) end
UI.Paint = paint

-- Rounded panel with a thin outline
function UI.Panel(frame, color, alpha)
    local rim = UI.Shape(frame, "BACKGROUND", 12, C.line)
    rim:SetPoint("TOPLEFT", -1, 1)
    rim:SetPoint("BOTTOMRIGHT", 1, -1)
    rim:SetDrawLayer("BACKGROUND", -8)
    local fill = UI.Shape(frame, "BACKGROUND", 12, color, alpha)
    fill:SetAllPoints()
    fill:SetDrawLayer("BACKGROUND", -7)
    frame.fill = fill
end

function UI.Text(parent, size, color, text)
    local label = parent:CreateFontString(nil, "OVERLAY")
    label:SetFont(STANDARD_TEXT_FONT, size, "")
    label:SetTextColor(color[1], color[2], color[3])
    label:SetJustifyH("LEFT")
    if text then label:SetText(text) end
    return label
end

function UI.Button(parent, text, width, onClick, strong)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width, 30)
    local fill = UI.Shape(button, "BACKGROUND", 8, strong and C.accent or C.off)
    fill:SetAllPoints()
    button.text = UI.Text(button, 12, strong and C.ink or C.text, text)
    button.text:SetPoint("CENTER")
    button:SetScript("OnEnter", function() fill:SetAlpha(.8) end)
    button:SetScript("OnLeave", function() fill:SetAlpha(1) end)
    button:SetScript("OnClick", onClick)
    return button
end

function UI.Switch(parent)
    local switch = CreateFrame("Frame", nil, parent)
    switch:SetSize(38, 20)
    local track = UI.Shape(switch, "ARTWORK", 10, C.off)
    track:SetAllPoints()
    local knob = UI.Image(switch, "OVERLAY", "dot", C.text)
    knob:SetSize(14, 14)
    function switch.Put(_, on)
        paint(track, on and C.accent or C.off)
        knob:ClearAllPoints()
        knob:SetPoint(on and "RIGHT" or "LEFT", on and -3 or 3, 0)
    end
    return switch
end

function UI.Segments(parent, options, width, get, set)
    local box = CreateFrame("Frame", nil, parent)
    box:SetSize(width, 28)
    local back = UI.Shape(box, "BACKGROUND", 8, C.back)
    back:SetAllPoints()
    local each, parts = width / #options, {}
    for i, option in ipairs(options) do
        local part = CreateFrame("Button", nil, box)
        part:SetSize(each - 4, 24)
        part:SetPoint("LEFT", (i - 1) * each + 2, 0)
        part.fill = UI.Shape(part, "ARTWORK", 8, C.accent)
        part.fill:SetAllPoints()
        part.text = UI.Text(part, 11, C.text, option[2])
        part.text:SetPoint("CENTER")
        part:SetScript("OnClick", function() set(option[1]) end)
        parts[i] = part
    end
    UI.OnSync(function()
        for i, option in ipairs(options) do
            local on = get() == option[1]
            parts[i].fill:SetShown(on)
            local color = on and C.ink or C.soft
            parts[i].text:SetTextColor(color[1], color[2], color[3])
        end
    end)
    return box
end

function UI.Scroll(parent, width)
    local view = CreateFrame("ScrollFrame", nil, parent)
    local child = CreateFrame("Frame", nil, view)
    child:SetSize(width, 10)
    view:SetScrollChild(child)
    view:EnableMouseWheel(true)
    local thumb = UI.Shape(view, "OVERLAY", 3, C.off)
    thumb:SetWidth(6)
    function view.Update()
        local range = math.max(0, child:GetHeight() - view:GetHeight())
        local at = math.min(view:GetVerticalScroll(), range)
        view:SetVerticalScroll(at)
        thumb:SetShown(range > 1)
        if range <= 1 then return end
        local size = math.max(30, view:GetHeight() * view:GetHeight() / child:GetHeight())
        thumb:SetHeight(size)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOPRIGHT", 0, -(view:GetHeight() - size) * at / range)
    end
    view:SetScript("OnMouseWheel", function(_, delta)
        view:SetVerticalScroll(math.max(0, view:GetVerticalScroll() - delta * 46))
        view.Update()
    end)
    view.child = child
    return view
end

-- A page stacks its rows from top to bottom
local Page = {}
Page.__index = Page

function UI.Page(parent, width)
    local view = UI.Scroll(parent, width)
    return setmetatable({ view = view, body = view.child, width = width - 14, items = {} }, Page)
end

-- Rows can change height or hide (folded lists), so positions come from here
function Page:Reflow()
    local y = 0
    for _, item in ipairs(self.items) do
        local open = not item.fold or item.fold.open
        item.frame:SetShown(open)
        if open then
            if y > 0 then y = y + item.before end
            item.frame:SetPoint("TOPLEFT", item.indent, -y)
            y = y + item.height + item.space
        end
    end
    self.body:SetHeight(math.max(1, y))
    self.view.Update()
end

function Page:Place(frame, height, space, before)
    local item = { frame = frame, height = height, space = space or 6, before = before or 0, fold = self.folding, indent = self.folding and 14 or 0 }
    self.items[#self.items + 1] = item
    return item
end

function Page:Title(text, note)
    local title = UI.Text(self.body, 16, C.text, text)
    self:Place(title, 18, note and 4 or 8, 12)
    if note then
        local line = UI.Text(self.body, 12, C.soft, note)
        line:SetWidth(self.width)
        line:SetSpacing(2)
        self:Place(line, line:GetStringHeight(), 10)
        return line
    end
end

-- A header that opens and closes the rows built inside it
function Page:Fold(title, color, count, build)
    local fold = {}
    local card = self:Card(38, "")
    local sign = UI.Text(card, 15, C.soft, "+")
    sign:SetPoint("LEFT", 14, 0)
    card.title:ClearAllPoints()
    card.title:SetPoint("LEFT", 34, 0)
    card.title:SetText(title)
    card.title:SetTextColor(color[1], color[2], color[3])
    local state = UI.Text(card, 12, C.soft)
    state:SetPoint("RIGHT", -14, 0)
    card:SetScript("OnEnter", function() paint(card.fill, C.hover) end)
    card:SetScript("OnLeave", function() paint(card.fill, C.card) end)
    card:SetScript("OnClick", function()
        fold.open = not fold.open
        sign:SetText(fold.open and "–" or "+")
        self:Reflow()
    end)
    UI.OnSync(function() state:SetText(count()) end)
    self.folding = fold
    build()
    self.folding = nil
end

function Page:Card(height, title, note, when)
    local card = CreateFrame("Button", nil, self.body)
    card:SetSize(self.width - (self.folding and 14 or 0), height)
    card.fill = UI.Shape(card, "BACKGROUND", 8, C.card)
    card.fill:SetAllPoints()
    card.title = UI.Text(card, 13, C.text, title)
    card.title:SetPoint("TOPLEFT", 14, note and -9 or -(height - 14) / 2)
    if note then
        card.note = UI.Text(card, 11, C.soft, note)
        card.note:SetPoint("TOPLEFT", 14, -27)
    end
    if when then
        UI.OnSync(function()
            local on = when() and true or false
            card:SetAlpha(on and 1 or .4)
            card.blocked = not on
        end)
    end
    self:Place(card, height)
    return card
end

function Page:Switch(title, note, when, get, set, icon)
    local card = self:Card(note and 48 or 38, title, note, when)
    if icon then
        local art = card:CreateTexture(nil, "ARTWORK")
        art:SetSize(22, 22)
        art:SetPoint("LEFT", 12, 0)
        art:SetTexCoord(.08, .92, .08, .92)
        art:SetTexture(icon)
        card.title:ClearAllPoints()
        card.title:SetPoint("LEFT", 44, 0)
    end
    local switch = UI.Switch(card)
    switch:SetPoint("RIGHT", -14, 0)
    card:SetScript("OnEnter", function() paint(card.fill, C.hover) end)
    card:SetScript("OnLeave", function() paint(card.fill, C.card) end)
    card:SetScript("OnClick", function() if not card.blocked then set(not get()) end end)
    UI.OnSync(function() switch:Put(get()) end)
end

function Page:Toggle(key, title, note, when)
    self:Switch(title, note, when, function() return DP.set[key] end, function(on) DP.Set(key, on) end)
end

function Page:Slider(key, title, low, high, step, show, when)
    local card = self:Card(44, title, nil, when)
    local value = UI.Text(card, 12, C.accent)
    value:SetPoint("RIGHT", -14, 0)
    value:SetWidth(56)
    value:SetJustifyH("RIGHT")
    local slider = CreateFrame("Slider", nil, card)
    slider:SetSize(250, 20)
    slider:SetPoint("RIGHT", -78, 0)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(low, high)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)
    local track = UI.Shape(slider, "BACKGROUND", 3, C.off)
    track:SetPoint("LEFT")
    track:SetPoint("RIGHT")
    track:SetHeight(6)
    local thumb = UI.Image(slider, "OVERLAY", "dot", C.text)
    thumb:SetSize(16, 16)
    slider:SetThumbTexture(thumb)
    local done = UI.Shape(slider, "ARTWORK", 3, C.accent)
    done:SetPoint("LEFT")
    done:SetPoint("RIGHT", thumb, "CENTER")
    done:SetHeight(6)
    local quiet
    slider:SetScript("OnValueChanged", function(_, now)
        now = math.floor(now / step + .5) * step
        value:SetText(show(now))
        if not quiet and math.abs(DP.set[key] - now) > step / 10 then DP.Set(key, now) end
    end)
    UI.OnSync(function()
        slider:EnableMouse(not card.blocked)
        if IsMouseButtonDown("LeftButton") and slider:IsMouseOver() then return end
        quiet = true
        slider:SetValue(DP.set[key])
        value:SetText(show(DP.set[key]))
        quiet = false
    end)
end

function Page:Choice(key, title, options, width, after, when)
    local card = self:Card(44, title, nil, when)
    local parts = UI.Segments(card, options, width, function() return DP.set[key] end, function(value)
        if card.blocked then return end
        DP.Set(key, value)
        if after then after(value) end
    end)
    parts:SetPoint("RIGHT", -10, 0)
end

function Page:Buttons(list)
    local row = CreateFrame("Frame", nil, self.body)
    row:SetSize(self.width, 30)
    local x = 0
    for _, item in ipairs(list) do
        local button = UI.Button(row, item[1], item[2], item[3], item[4])
        button:SetPoint("LEFT", x, 0)
        x = x + item[2] + 8
    end
    self:Place(row, 30, 8)
end
