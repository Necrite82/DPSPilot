local _, DP = ...
local UI, L = DP.UI, DP.L
local C = UI.C

local WIDTH, HEIGHT, SIDE = 760, 500, 190
local menu, pages, current = nil, {}, 1

local function percent(value) return ("%d %%"):format(value * 100 + .5) end

local function general(page)
    page:Title(L.general, L.generalNote)
    page:Toggle("enabled", L.enabled)
    page:Toggle("icon", L.icon, L.iconNote)
    page:Toggle("always", L.always, nil, function() return DP.db.icon end)
    page:Toggle("lock", L.lock, L.lockNote, function() return DP.db.icon end)
    page:Slider("scale", L.scale, .6, 2, .05, percent, function() return DP.db.icon end)
    page:Toggle("glow", L.glow, L.glowNote)
    page:Title(L.feedback, L.feedbackNote)
    page:Buttons({ { L.reportButton, 220, function() DP.ReportWindow() end } })
end

local function cooldowns(page)
    local modes = { { "rotation", L.rotation }, { "hint", L.hint }, { "hidden", L.hidden } }
    page:Title(L.cooldowns, L.cooldownsNote)
    page:Choice("cdBoss", L.cdBoss, modes, 330)
    page:Choice("cdTrash", L.cdTrash, modes, 330)
    page:Choice("cdSolo", L.cdSolo, modes, 330)
    page:Title(L.situationTitle, L.situationNote)
    page:Choice("situation", L.situationPick, { { "auto", L.auto }, { "boss", L.boss }, { "trash", L.trash }, { "solo", L.solo } }, 330)
end

local function class(page)
    local module = DP.classModule
    page:Title(module and module.title or L.class, module and module.note or L.noClass)
    if not module then return end
    if module.modes then
        local options = {}
        for _, mode in ipairs(module.modes) do options[#options + 1] = { mode, module.words[mode] or L[mode] } end
        page:Choice("mode", L.mode, options, 400)
    end
    if module.Walk then page:Toggle("cue", L.cue, L.cueNote) end
end

local LEFT = { "items", "spells", "steps", "moves", "other" }
local NOTES = { "fight", "health", "effects", "others", "targets", "kind", "distance", "position", "ticks", "unknown" }

local function Summary(rotation)
    local rows, left = 0, 0
    for _, row in ipairs(rotation.rows) do
        if row[1] then rows = rows + 1 end
    end
    for _, count in pairs(rotation.skipped) do left = left + count end
    return L.summary:format(rows, left)
end

local function Report(rotation)
    local lines = {}
    for _, key in ipairs(LEFT) do
        if rotation.skipped[key] then lines[#lines + 1] = ("%s: %d"):format(L["left_" .. key], rotation.skipped[key]) end
    end
    if #lines > 0 then lines = { L.leftOut .. " " .. table.concat(lines, ", ") .. "." } end
    for _, key in ipairs(NOTES) do
        if rotation.notes[key] then lines[#lines + 1] = "– " .. L["note_" .. key] end
    end
    return table.concat(lines, "\n")
end

local function custom(page)
    page:Title(L.custom, L.customNote)
    page:Buttons({
        { L.importButton, 150, function() DP.ImportWindow() end, true },
        { L.classRotation, 190, function() DP.Set("mode", "auto") end },
    })
    local names, active = {}, DP.CustomName()
    for name in pairs(DP.db.custom) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        local rotation = DP.Custom(name)
        local card = page:Card(48, name, rotation and Summary(rotation) or L.broken)
        UI.Button(card, L.remove, 90, function() DP.RemoveCustom(name) end):SetPoint("RIGHT", -10, 0)
        if rotation then
            UI.Button(card, name == active and L.inUse or L.use, 110, function() DP.UseCustom(name) end, name == active)
                :SetPoint("RIGHT", -108, 0)
        end
    end
    local rotation = DP.module and DP.module.custom and DP.module
    if not rotation then return end
    local report = Report(rotation)
    if report ~= "" then page:Title(L.assumed, report) end
    page:Title(L.spellsTitle, L.spellsNote)
    for _, key in ipairs(rotation.order) do
        local notes = {}
        if not DP.Known(key) then notes[#notes + 1] = L.notLearned end
        local icon = DP.Call(C_Spell and C_Spell.GetSpellTexture, rotation.spells[key])
        page:Switch(key, #notes > 0 and table.concat(notes, ", ") or nil, nil,
            function() return rotation.cooldowns[key] and true or false end,
            function(on) DP.MarkCooldown(rotation, key, on) end, icon)
    end
end

local PAGES = { { L.tabGeneral, general }, { L.tabCooldowns, cooldowns }, { L.tabClass, class }, { L.tabCustom, custom } }
local CUSTOM = 4

local function open(index)
    current = index
    for i, page in ipairs(pages) do
        local on = i == index
        page.view:SetShown(on)
        page.tab.fill:SetShown(on)
        local color = on and C.text or C.soft
        page.tab.text:SetTextColor(color[1], color[2], color[3])
    end
    pages[index].view.Update()
end

local function build()
    menu = CreateFrame("Frame", "DPSPilotMenu", UIParent)
    menu:SetSize(WIDTH, HEIGHT)
    menu:SetPoint("CENTER")
    menu:SetFrameStrata("DIALOG")
    menu:SetToplevel(true)
    menu:SetMovable(true)
    menu:SetClampedToScreen(true)
    menu:EnableMouse(true)
    menu:RegisterForDrag("LeftButton")
    menu:SetScript("OnDragStart", menu.StartMoving)
    menu:SetScript("OnDragStop", menu.StopMovingOrSizing)
    UI.Panel(menu, C.back, .985)
    tinsert(UISpecialFrames, "DPSPilotMenu")

    local side = CreateFrame("Frame", nil, menu)
    side:SetPoint("TOPLEFT", 8, -8)
    side:SetPoint("BOTTOMLEFT", 8, 8)
    side:SetWidth(SIDE - 16)
    UI.Shape(side, "BACKGROUND", 8, C.side):SetAllPoints()
    UI.Text(side, 16, C.text, L.title):SetPoint("TOPLEFT", 16, -16)
    UI.Text(side, 11, C.gold, DP.version or ""):SetPoint("TOPLEFT", 16, -35)

    local close = CreateFrame("Button", nil, menu)
    close:SetSize(28, 28)
    close:SetPoint("TOPRIGHT", -12, -12)
    close:SetFrameLevel(menu:GetFrameLevel() + 20)
    local round = UI.Image(close, "BACKGROUND", "dot", C.card)
    round:SetAllPoints()
    UI.Text(close, 15, C.text, "×"):SetPoint("CENTER", 0, 1)
    close:SetScript("OnEnter", function() UI.Paint(round, C.hover) end)
    close:SetScript("OnLeave", function() UI.Paint(round, C.card) end)
    close:SetScript("OnClick", function() menu:Hide() end)

    -- what is going on right now, so a changed setting shows at once
    local state = UI.Text(side, 11, C.gold)
    state:SetPoint("BOTTOMLEFT", 16, 16)
    state:SetWidth(SIDE - 48)
    UI.OnSync(function()
        state:SetText(L.situation:format(DP.SituationText()) .. "\n" .. L[DP.CooldownMode()])
    end)

    for i, info in ipairs(PAGES) do
        local page = UI.Page(menu, WIDTH - SIDE - 40)
        page.view:SetPoint("TOPLEFT", SIDE + 16, -50)
        page.view:SetPoint("BOTTOMRIGHT", -18, 18)
        if i == CUSTOM then UI.scope = {} end
        info[2](page)
        if i == CUSTOM then UI.extra, UI.scope = UI.scope, nil end
        page:Reflow()
        local tab = CreateFrame("Button", nil, side)
        tab:SetSize(SIDE - 32, 34)
        tab:SetPoint("TOPLEFT", 8, -68 - (i - 1) * 38)
        tab.fill = UI.Shape(tab, "BACKGROUND", 8, C.hover)
        tab.fill:SetAllPoints()
        tab.text = UI.Text(tab, 13, C.soft, info[1])
        tab.text:SetPoint("LEFT", 14, 0)
        tab:SetScript("OnClick", function() open(i) end)
        page.tab = tab
        pages[i] = page
    end
    menu:Hide()
end

-- The page of own rotations is a list that changes: built anew each time.
local stale = false
function DP.CustomChanged()
    -- a hidden window is not rebuilt for every change of form or weapon: once, when it opens
    stale = menu ~= nil and not menu:IsShown()
    if menu and not stale then
        local old = pages[CUSTOM]
        local page = UI.Page(menu, WIDTH - SIDE - 40)
        page.view:SetPoint("TOPLEFT", SIDE + 16, -50)
        page.view:SetPoint("BOTTOMRIGHT", -18, 18)
        -- the updates of the old page go with it
        UI.scope = {}
        custom(page)
        UI.extra, UI.scope = UI.scope, nil
        page:Reflow()
        page.tab = old.tab
        old.view:Hide()
        pages[CUSTOM] = page
        page.view:SetShown(current == CUSTOM)
    end
    DP.SyncMenus()
end

local importer
local function Problem(word)
    importer.status:SetText(word and L[word] or "")
end

local function BuildImporter()
    importer = CreateFrame("Frame", "DPSPilotImport", UIParent)
    importer:SetSize(580, 430)
    importer:SetPoint("CENTER")
    importer:SetFrameStrata("FULLSCREEN_DIALOG")
    importer:EnableMouse(true)
    UI.Panel(importer, C.back, .985)
    UI.Text(importer, 16, C.text, L.importTitle):SetPoint("TOPLEFT", 22, -20)
    UI.Text(importer, 12, C.soft, L.importNameLabel):SetPoint("TOPLEFT", 22, -56)

    local function Box(parent, multi)
        local box = CreateFrame("EditBox", nil, parent)
        box:SetFont(STANDARD_TEXT_FONT, 12, "")
        box:SetTextColor(C.text[1], C.text[2], C.text[3])
        box:SetAutoFocus(false)
        box:SetMultiLine(multi)
        box:SetMaxLetters(0)
        box:SetScript("OnEscapePressed", box.ClearFocus)
        return box
    end
    local field = CreateFrame("Frame", nil, importer)
    field:SetSize(300, 26)
    field:SetPoint("TOPLEFT", 90, -50)
    UI.Shape(field, "BACKGROUND", 8, C.card):SetAllPoints()
    importer.name = Box(field, false)
    importer.name:SetPoint("TOPLEFT", 10, 0)
    importer.name:SetPoint("BOTTOMRIGHT", -10, 0)

    UI.Text(importer, 12, C.soft, L.importHint):SetPoint("TOPLEFT", 22, -90)
    local area = CreateFrame("Frame", nil, importer)
    area:SetPoint("TOPLEFT", 22, -112)
    area:SetPoint("BOTTOMRIGHT", -22, 64)
    UI.Shape(area, "BACKGROUND", 8, C.card):SetAllPoints()
    local view = UI.Scroll(area, 516)
    view:SetPoint("TOPLEFT", 8, -8)
    view:SetPoint("BOTTOMRIGHT", -8, 8)
    importer.text = Box(view.child, true)
    importer.text:SetPoint("TOPLEFT")
    importer.text:SetWidth(500)
    importer.text:SetScript("OnTextChanged", function(self)
        view.child:SetHeight(math.max(1, self:GetHeight()))
        view.Update()
    end)
    area:EnableMouse(true)
    area:SetScript("OnMouseDown", function() importer.text:SetFocus() end)

    importer.status = UI.Text(importer, 12, C.gold)
    importer.status:SetPoint("BOTTOMLEFT", 22, 28)
    importer.status:SetWidth(280)
    importer.take = UI.Button(importer, L.importDo, 130, function()
        local problem = DP.Import(importer.name:GetText(), importer.text:GetText())
        Problem(problem)
        if not problem then
            importer:Hide()
            DP.Options(CUSTOM)
        end
    end, true)
    importer.take:SetPoint("BOTTOMRIGHT", -22, 20)
    UI.Button(importer, L.importCancel, 110, function() importer:Hide() end):SetPoint("BOTTOMRIGHT", -160, 20)
    tinsert(UISpecialFrames, "DPSPilotImport")
end

local FORM = "https://forms.gle/Y7hq7YbWRnqmLHDs6"
local reporter
function DP.ReportWindow()
    if not reporter then
        reporter = CreateFrame("Frame", "DPSPilotReport", UIParent)
        reporter:SetSize(580, 430)
        reporter:SetPoint("CENTER")
        reporter:SetFrameStrata("FULLSCREEN_DIALOG")
        reporter:EnableMouse(true)
        UI.Panel(reporter, C.back, .985)
        UI.Text(reporter, 16, C.text, L.reportTitle):SetPoint("TOPLEFT", 22, -20)
        local hint = UI.Text(reporter, 12, C.soft, L.reportHint)
        hint:SetPoint("TOPLEFT", 22, -48)
        hint:SetWidth(536)
        -- the game opens no web pages: the address of the form is there to be copied
        UI.Text(reporter, 12, C.soft, L.reportForm):SetPoint("TOPLEFT", 22, -96)
        local field = CreateFrame("Frame", nil, reporter)
        field:SetSize(300, 24)
        field:SetPoint("TOPRIGHT", -22, -90)
        UI.Shape(field, "BACKGROUND", 8, C.card):SetAllPoints()
        local link = CreateFrame("EditBox", nil, field)
        link:SetFont(STANDARD_TEXT_FONT, 12, "")
        link:SetTextColor(C.accent[1], C.accent[2], C.accent[3])
        link:SetAutoFocus(false)
        link:SetPoint("TOPLEFT", 10, 0)
        link:SetPoint("BOTTOMRIGHT", -10, 0)
        link:SetScript("OnEscapePressed", link.ClearFocus)
        link:SetScript("OnEditFocusGained", link.HighlightText)
        link:SetScript("OnTextChanged", function(self, typed)
            if typed then
                self:SetText(FORM)
                self:HighlightText()
            end
        end)
        reporter.link = link
        local area = CreateFrame("Frame", nil, reporter)
        area:SetPoint("TOPLEFT", 22, -124)
        area:SetPoint("BOTTOMRIGHT", -22, 64)
        UI.Shape(area, "BACKGROUND", 8, C.card):SetAllPoints()
        local view = UI.Scroll(area, 516)
        view:SetPoint("TOPLEFT", 8, -8)
        view:SetPoint("BOTTOMRIGHT", -8, 8)
        local box = CreateFrame("EditBox", nil, view.child)
        box:SetFont(STANDARD_TEXT_FONT, 11, "")
        box:SetTextColor(C.text[1], C.text[2], C.text[3])
        box:SetAutoFocus(false)
        box:SetMultiLine(true)
        box:SetMaxLetters(0)
        box:SetPoint("TOPLEFT")
        box:SetWidth(500)
        box:SetScript("OnEscapePressed", function() reporter:Hide() end)
        box:SetScript("OnTextChanged", function(self)
            view.child:SetHeight(math.max(1, self:GetHeight()))
            view.Update()
        end)
        reporter.text = box
        UI.Button(reporter, L.reportSelect, 170, function()
            box:SetFocus()
            box:HighlightText()
        end, true):SetPoint("BOTTOMRIGHT", -22, 20)
        UI.Button(reporter, L.importCancel, 110, function() reporter:Hide() end):SetPoint("BOTTOMRIGHT", -200, 20)
        tinsert(UISpecialFrames, "DPSPilotReport")
    end
    reporter.text:SetText(DP.ReportText())
    reporter.link:SetText(FORM)
    reporter:Show()
    reporter.text:SetFocus()
    reporter.text:HighlightText()
end

function DP.ImportWindow()
    if not importer then BuildImporter() end
    importer.name:SetText("")
    importer.text:SetText("")
    Problem(nil)
    importer:Show()
    importer.name:SetFocus()
end

function DP.Options(index)
    if not menu then build() end
    if menu:IsShown() and not index then menu:Hide() return end
    menu:Show()
    if stale then DP.CustomChanged() end
    DP.SyncMenus()
    open(index or current)
end
