-- The parts of the cockpit: case, screen, keys, knob, lever and lamps, and the lettering on them.
local _, DP = ...

local MEDIA = "Interface\\AddOns\\DPSPilot\\Media\\"
local HEAD, BODY = MEDIA .. "Fonts\\Head.ttf", MEDIA .. "Fonts\\Body.ttf"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local UI = { MEDIA = MEDIA }
DP.UI = UI

UI.C = {
    -- the case and what sits on it
    case = { .098, .106, .122 }, edge = { .215, .232, .258 }, pit = { .018, .02, .025 }, key = { .165, .178, .2 },
    keyTop = { .235, .252, .28 }, mark = { .66, .7, .74 },
    -- the screen: white reads, cyan can be changed, green is on, amber is a hint, pink is what counts right now
    glass = { .012, .024, .036 }, line = { .11, .22, .27 }, text = { .91, .95, .97 }, soft = { .46, .54, .59 },
    cyan = { .32, .84, 1 }, green = { .38, .94, .52 }, amber = { 1, .73, .22 }, pink = { 1, .4, .86 }, red = { 1, .38, .32 },
    -- the plates around the icon
    back = { .02, .03, .04 }, hover = { .1, .16, .19 }, off = { .17, .2, .23 }, ink = { .01, .05, .07 },
}
local C = UI.C

local syncs = {}
function DP.SyncMenus()
    for _, sync in ipairs(syncs) do sync() end
end
function UI.OnSync(fn)
    syncs[#syncs + 1] = fn
end

-- The game reads a font file when a text first asks for it, and a text written in that same moment stays empty and
-- measures wrong. So both files are asked for at login, in every size in use, by a line nobody sees.
local warm = CreateFrame("Frame", nil, UIParent)
warm:SetSize(1, 1)
warm:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMLEFT", -200, 0)
for file, sizes in pairs({ [HEAD] = { 11, 12, 13, 14, 15, 18, 19, 22 }, [BODY] = { 11, 12, 13, 14 } }) do
    for _, size in ipairs(sizes) do
        local line = warm:CreateFontString(nil, "OVERLAY")
        if line:SetFont(file, size, "") then
            line:SetPoint("CENTER")
            line:SetText("DPS-Pilot")
        end
    end
end

-- Only plain letters go through Lua's own upper case: what it does to the bytes of an umlaut depends on the machine
function UI.Upper(text)
    return (tostring(text):gsub("[a-z]+", string.upper):gsub("ä", "Ä"):gsub("ö", "Ö"):gsub("ü", "Ü"))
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

function UI.Rect(parent, layer, color, alpha)
    local texture = parent:CreateTexture(nil, layer)
    texture:SetTexture(WHITE)
    paint(texture, color, alpha)
    return texture
end

-- head: the condensed face for labels, in capitals; otherwise the one for reading
function UI.Text(parent, size, color, text, head)
    local label = parent:CreateFontString(nil, "OVERLAY")
    -- a font the game cannot load would leave the text invisible
    if not label:SetFont(head and HEAD or BODY, size, "") then label:SetFont(STANDARD_TEXT_FONT, size, "") end
    label:SetTextColor(color[1], color[2], color[3])
    label:SetJustifyH("LEFT")
    if text then label:SetText(head and UI.Upper(text) or text) end
    return label
end

function UI.Color(label, color) label:SetTextColor(color[1], color[2], color[3]) end

-- A thin frame on the screen, around something that can be clicked. out: that far outside of the frame.
function UI.Box(frame, color, thick, out)
    thick, out = thick or 1, out or 0
    local box = {}
    local function Line(from, to)
        local line = UI.Rect(frame, "BORDER", color)
        line:SetPoint(from, from:find("LEFT") and -out or out, from:find("TOP") and out or -out)
        line:SetPoint(to, to:find("LEFT") and -out or out, to:find("TOP") and out or -out)
        box[#box + 1] = line
        return line
    end
    Line("TOPLEFT", "TOPRIGHT"):SetHeight(thick)
    Line("BOTTOMLEFT", "BOTTOMRIGHT"):SetHeight(thick)
    Line("TOPLEFT", "BOTTOMLEFT"):SetWidth(thick)
    Line("TOPRIGHT", "BOTTOMRIGHT"):SetWidth(thick)
    function box:Tint(tone, alpha)
        for _, line in ipairs(self) do paint(line, tone, alpha) end
    end
    function box:SetShown(on)
        for _, line in ipairs(self) do line:SetShown(on) end
    end
    return box
end

-- A key on the case: gives a little when pressed. lit: a strip of light along its top.
function UI.Key(parent, text, width, onClick, lit)
    local key = CreateFrame("Button", nil, parent)
    key:SetSize(width, 30)
    local pit = UI.Shape(key, "BACKGROUND", 6, C.pit)
    pit:SetPoint("TOPLEFT", -2, 2)
    pit:SetPoint("BOTTOMRIGHT", 2, -3)
    local body = UI.Shape(key, "BORDER", 5, C.key)
    body:SetAllPoints()
    local top = UI.Rect(key, "ARTWORK", C.keyTop, .55)
    top:SetPoint("TOPLEFT", 4, -2)
    top:SetPoint("TOPRIGHT", -4, -2)
    top:SetHeight(11)
    key.text = UI.Text(key, 13, C.mark, text, true)
    key.text:SetPoint("CENTER", 0, 0)
    key.light = UI.Rect(key, "OVERLAY", C.green)
    key.light:SetPoint("TOPLEFT", 10, -3)
    key.light:SetPoint("TOPRIGHT", -10, -3)
    key.light:SetHeight(2)
    key.light:SetShown(lit and true or false)
    key:SetScript("OnMouseDown", function() key.text:SetPoint("CENTER", 0, -1) end)
    key:SetScript("OnMouseUp", function() key.text:SetPoint("CENTER", 0, 0) end)
    key:SetScript("OnEnter", function() UI.Color(key.text, C.text) end)
    key:SetScript("OnLeave", function() UI.Color(key.text, C.mark) end)
    key:SetScript("OnClick", onClick)
    return key
end

-- A lamp: dark glass, and light in a colour when it is on
function UI.Lamp(parent, size)
    local lamp = {}
    lamp.glass = UI.Image(parent, "ARTWORK", "dot", C.pit)
    lamp.glass:SetSize(size * .5, size * .5)
    lamp.light = UI.Image(parent, "OVERLAY", "lamp")
    lamp.light:SetSize(size, size)
    lamp.light:SetPoint("CENTER", lamp.glass)
    function lamp:SetPoint(...) self.glass:SetPoint(...) end
    function lamp:Put(color)
        self.light:SetShown(color ~= nil)
        if color then paint(self.light, color) end
    end
    return lamp
end

-- A flip switch with its lamp: up is on
function UI.Lever(parent, get, set)
    local lever = CreateFrame("Button", nil, parent)
    lever:SetSize(44, 44)
    local art = UI.Image(lever, "ARTWORK", "lever")
    art:SetAllPoints()
    local lamp = UI.Lamp(lever, 22)
    lamp:SetPoint("LEFT", lever, "RIGHT", 6, -2)
    lever:SetScript("OnClick", function() set(not get()) end)
    UI.OnSync(function()
        local on = get() and true or false
        if on then art:SetTexCoord(0, 1, 0, 1) else art:SetTexCoord(0, 1, 1, 0) end
        lamp:Put(on and C.green or nil)
    end)
    return lever
end

-- A rotary knob with a word at each of its four stops. stops: { value, word }
function UI.Knob(parent, stops, get, set)
    local knob = CreateFrame("Button", nil, parent)
    knob:SetSize(64, 64)
    knob:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local art = UI.Image(knob, "ARTWORK", "knob")
    art:SetAllPoints()
    local places = { { "BOTTOM", "TOP", 0, 5 }, { "LEFT", "RIGHT", 5, 0 }, { "TOP", "BOTTOM", 0, -5 }, { "RIGHT", "LEFT", -5, 0 } }
    local words = {}
    for index, stop in ipairs(stops) do
        local word = CreateFrame("Button", nil, parent)
        word.text = UI.Text(word, 12, C.mark, stop[2], true)
        word.text:SetPoint("CENTER")
        word:SetSize(word.text:GetStringWidth() + 4, 16)
        local at = places[index]
        word:SetPoint(at[1], knob, at[2], at[3], at[4])
        word:SetScript("OnClick", function() set(stop[1]) end)
        words[index] = word
    end
    local function At()
        for index, stop in ipairs(stops) do
            if stop[1] == get() then return index end
        end
        return 1
    end
    -- left click turns it on, right click back
    knob:SetScript("OnClick", function(_, button)
        local step = button == "RightButton" and -1 or 1
        set(stops[(At() - 1 + step) % #stops + 1][1])
    end)
    UI.OnSync(function()
        local at = At()
        art:SetRotation(-(at - 1) * math.pi / 2)
        for index, word in ipairs(words) do UI.Color(word.text, index == at and C.text or C.soft) end
    end)
    return knob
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

-- The case of an instrument with its screen. side and foot: room on the case beside and below the glass.
function UI.Case(frame, title, side, foot)
    local rim = UI.Shape(frame, "BACKGROUND", 20, C.pit)
    rim:SetPoint("TOPLEFT", -2, 2)
    rim:SetPoint("BOTTOMRIGHT", 2, -2)
    rim:SetDrawLayer("BACKGROUND", -8)
    local edge = UI.Shape(frame, "BACKGROUND", 19, C.edge)
    edge:SetAllPoints()
    edge:SetDrawLayer("BACKGROUND", -7)
    local body = UI.Shape(frame, "BACKGROUND", 18, C.case)
    body:SetPoint("TOPLEFT", 1, -2)
    body:SetPoint("BOTTOMRIGHT", -1, 1)
    body:SetDrawLayer("BACKGROUND", -6)
    for _, corner in ipairs({ { "TOPLEFT", 9, -9 }, { "TOPRIGHT", -9, -9 }, { "BOTTOMLEFT", 9, 9 }, { "BOTTOMRIGHT", -9, 9 } }) do
        local screw = UI.Image(frame, "BORDER", "screw")
        screw:SetSize(11, 11)
        screw:SetPoint(corner[1], corner[2], corner[3])
    end
    local logo = UI.Image(frame, "ARTWORK", "icon")
    logo:SetSize(28, 28)
    logo:SetPoint("TOPLEFT", 28, -13)
    UI.Text(frame, 22, C.text, "DPS-Pilot", true):SetPoint("TOPLEFT", 64, -9)
    UI.Text(frame, 11, C.mark, title, true):SetPoint("TOPLEFT", 65, -33)

    local off = CreateFrame("Button", nil, frame)
    off:SetSize(28, 28)
    off:SetPoint("TOPRIGHT", -26, -13)
    local pit = UI.Image(off, "BACKGROUND", "dot", C.pit)
    pit:SetPoint("TOPLEFT", -2, 2)
    pit:SetPoint("BOTTOMRIGHT", 2, -2)
    UI.Image(off, "BORDER", "dot", C.key):SetAllPoints()
    local sign = UI.Image(off, "ARTWORK", "power", C.mark)
    sign:SetPoint("TOPLEFT", 6, -6)
    sign:SetPoint("BOTTOMRIGHT", -6, 6)
    off:SetScript("OnEnter", function() paint(sign, C.red) end)
    off:SetScript("OnLeave", function() paint(sign, C.mark) end)
    off:SetScript("OnClick", function() frame:Hide() end)

    local screen = CreateFrame("Frame", nil, frame)
    screen:SetPoint("TOPLEFT", 20, -54)
    screen:SetPoint("BOTTOMRIGHT", -(side or 0) - 20, (foot or 0) + 20)
    local well = UI.Shape(screen, "BACKGROUND", 9, C.pit)
    well:SetPoint("TOPLEFT", -4, 4)
    well:SetPoint("BOTTOMRIGHT", 4, -4)
    well:SetDrawLayer("BACKGROUND", -5)
    local glass = UI.Shape(screen, "BACKGROUND", 6, C.glass)
    glass:SetAllPoints()
    glass:SetDrawLayer("BACKGROUND", -4)
    -- the streak of light lies on top of everything the screen shows
    local shine = CreateFrame("Frame", nil, screen)
    shine:SetAllPoints()
    shine:SetFrameLevel(screen:GetFrameLevel() + 40)
    UI.Image(shine, "OVERLAY", "glass"):SetAllPoints()
    frame.screen = screen
    return screen
end
