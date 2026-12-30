-- The settings as a cockpit instrument: a screen with three pages, the keys for them below the glass, the situation
-- on a knob beside it. Whatever can be changed on the screen is cyan or framed, the rest only reads.
local _, DP = ...
local UI, L, Call = DP.UI, DP.L, DP.Call
local C = UI.C

local WIDTH, HEIGHT, SIDE, FOOT = 820, 548, 130, 50
local GLASS, PAD = WIDTH - SIDE - 40, 16
local SITUATIONS = { "boss", "trash", "solo" }
local TONE = { boss = C.red, trash = C.amber, solo = C.green }
local MODES = { "rotation", "hint", "hidden" }
local WORD = { rotation = L.cellRotation, hint = L.cellHint, hidden = L.cellHidden }
local SHADE = { rotation = C.green, hint = C.amber, hidden = C.soft }
local NEXT, HINT = { .25, 1, .8 }, { 1, .8, .3 }
local UNKNOWN = 134400
local menu, pages, current = nil, {}, 1

local function After(mode)
    for index, value in ipairs(MODES) do
        if value == mode then return MODES[index % #MODES + 1] end
    end
    return MODES[1]
end

local SpellIcon = DP.Icon

-- the rotation in use, by the name the player knows it under
local function RotationName()
    local own = DP.CustomName()
    if own then return own end
    local class = DP.classModule
    if not class then return "" end
    local key = class.Mode and class.Mode(DP.db.mode) or "auto"
    return class.words and class.words[key] or L[key] or key
end

local function Tip(owner, title, ...)
    local lines = { ... }
    owner:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(title)
        for _, line in ipairs(lines) do GameTooltip:AddLine(line, .8, .83, .86) end
        GameTooltip:Show()
    end)
    owner:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

-- The game's own tooltip of a spell, beside the instrument where it covers nothing on the screen.
local function SpellTip(key, ...)
    local id = DP.Spell(key) or DP.spells[key]
    local room = (UIParent:GetRight() or 0) - (menu:GetRight() or 0)
    GameTooltip:SetOwner(menu, "ANCHOR_NONE")
    GameTooltip:ClearAllPoints()
    if room >= 330 then
        GameTooltip:SetPoint("TOPLEFT", menu, "TOPRIGHT", 8, -6)
    else
        GameTooltip:SetPoint("TOPRIGHT", menu, "TOPLEFT", -8, -6)
    end
    local trinket = DP.trinkets[key]
    if trinket then
        if not pcall(GameTooltip.SetInventoryItem, GameTooltip, "player", trinket.slot) then GameTooltip:SetText(trinket.name) end
    elseif not (id and GameTooltip.SetSpellByID and pcall(GameTooltip.SetSpellByID, GameTooltip, id)) then
        GameTooltip:SetText(DP.Name(key) or key)
    end
    for index = 1, select("#", ...) do
        local line = select(index, ...)
        if line then GameTooltip:AddLine(line, .32, .84, 1) end
    end
    GameTooltip:Show()
end

-- rows that come and go with the rotation: made once, reused
local function Pool(make)
    local rows = {}
    return function(count)
        for index = #rows + 1, count do rows[index] = make(index) end
        for index, row in ipairs(rows) do row:SetShown(index <= count) end
        return rows
    end
end

-- Page one: every cooldown of the rotation, and where it goes in each situation.
local COLUMN, GAP = 112, 6
local function Column(index)
    return GLASS - PAD - (4 - index) * COLUMN - (3 - index) * GAP
end

local function Cooldowns(page)
    UI.Text(page, 12, C.soft, L.cooldownHead, true):SetPoint("TOPLEFT", PAD, -15)
    local heads = {}
    for index, situation in ipairs(SITUATIONS) do
        local head = CreateFrame("Button", nil, page)
        head:SetSize(COLUMN, 26)
        head:SetPoint("TOPLEFT", Column(index), -8)
        head.text = UI.Text(head, 15, C.cyan, L[situation], true)
        head.text:SetPoint("CENTER")
        -- the column that applies right now stands in a band of light
        head.band = UI.Rect(page, "BACKGROUND", C.pink, .09)
        head.band:SetPoint("TOPLEFT", head)
        head.band:SetPoint("BOTTOMRIGHT", page, "BOTTOMLEFT", Column(index) + COLUMN, 30)
        head.bar = UI.Rect(page, "ARTWORK", C.pink)
        head.bar:SetPoint("BOTTOMLEFT", head, "TOPLEFT")
        head.bar:SetSize(COLUMN, 2)
        head:SetScript("OnClick", function() DP.SetCooldownMode(situation, After(DP.CooldownMode(situation))) end)
        Tip(head, L[situation], L.columnTip)
        heads[index] = head
    end

    local view = UI.Scroll(page, GLASS)
    view:SetPoint("TOPLEFT", 0, -40)
    view:SetPoint("BOTTOMRIGHT", 0, 30)
    local Rows = Pool(function(index)
        local row = CreateFrame("Frame", nil, view.child)
        row:SetSize(GLASS, 34)
        row:SetPoint("TOPLEFT", 0, -(index - 1) * 38)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(28, 28)
        row.icon:SetPoint("LEFT", PAD, 0)
        row.icon:SetTexCoord(.08, .92, .08, .92)
        row.name = UI.Text(row, 14, C.text)
        row.name:SetPoint("LEFT", PAD + 38, 0)
        row.name:SetWidth(Column(1) - PAD - 48)
        row.name:SetWordWrap(false)
        local spot = CreateFrame("Frame", nil, row)
        spot:SetPoint("TOPLEFT", PAD, 0)
        spot:SetPoint("BOTTOMRIGHT", row, "BOTTOMLEFT", Column(1) - 10, 0)
        spot:EnableMouse(true)
        -- trinkets are new and nobody here could try them: the row says so, the tooltip asks for a report
        row.note = UI.Text(row, 11, C.amber, L.experimental, true)
        row.note:SetPoint("LEFT", PAD + 38, -9)
        spot:SetScript("OnEnter", function()
            if DP.trinkets[row.key] then SpellTip(row.key, L.trinketTip, L.trinketTip2) else SpellTip(row.key) end
        end)
        spot:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row.cells = {}
        for at, situation in ipairs(SITUATIONS) do
            local cell = CreateFrame("Button", nil, row)
            cell:SetSize(COLUMN - 12, 26)
            cell:SetPoint("LEFT", Column(at) + 6, 0)
            cell.box = UI.Box(cell, C.line)
            cell.text = UI.Text(cell, 14, C.soft, "", true)
            cell.text:SetPoint("CENTER")
            cell:SetScript("OnEnter", function() cell.box:Tint(C.cyan) end)
            cell:SetScript("OnLeave", function() cell.box:Tint(C.line) end)
            cell:SetScript("OnClick", function() DP.SetSpellMode(row.key, situation, After(DP.SpellMode(row.key, situation))) end)
            row.cells[at] = cell
        end
        return row
    end)
    local none = UI.Text(page, 14, C.soft, L.noCooldowns, true)
    none:SetPoint("CENTER", 0, 10)

    -- what the three words mean, once, below the table
    local last
    for _, mode in ipairs(MODES) do
        local word = UI.Text(page, 12, SHADE[mode], WORD[mode], true)
        if last then word:SetPoint("LEFT", last, "RIGHT", 24, 0) else word:SetPoint("BOTTOMLEFT", PAD, 9) end
        last = UI.Text(page, 12, C.soft, L["means_" .. mode], true)
        last:SetPoint("LEFT", word, "RIGHT", 6, 0)
    end

    UI.OnSync(function()
        if not page:IsVisible() then return end
        local now = DP.Situation()
        for index, situation in ipairs(SITUATIONS) do
            local on = situation == now
            UI.Color(heads[index].text, on and C.pink or C.cyan)
            heads[index].band:SetShown(on)
            heads[index].bar:SetShown(on)
        end
        local list = DP.CooldownList()
        for _, trinket in ipairs(DP.TrinketList()) do list[#list + 1] = trinket.key end
        local rows = Rows(#list)
        none:SetShown(#list == 0)
        for index, key in ipairs(list) do
            local row = rows[index]
            local trinket = DP.trinkets[key] ~= nil
            row.key = key
            row.note:SetShown(trinket)
            row.name:SetPoint("LEFT", PAD + 38, trinket and 7 or 0)
            row.icon:SetTexture(SpellIcon(key))
            row.icon:SetDesaturated(DP.Off(key))
            row.name:SetText(DP.Name(key) or key)
            UI.Color(row.name, DP.Off(key) and C.soft or C.text)
            for at, situation in ipairs(SITUATIONS) do
                local mode = DP.SpellMode(key, situation)
                row.cells[at].text:SetText(UI.Upper(WORD[mode]))
                UI.Color(row.cells[at].text, SHADE[mode])
            end
        end
        view.child:SetHeight(math.max(1, #list * 38))
        view.Update()
    end)
end

-- Page two: the icon as it will look, and the list of what is on.
local function Plate(owner, radius)
    owner.rim = UI.Shape(owner, "BACKGROUND", radius, C.line)
    owner.rim:SetPoint("TOPLEFT", -1, 1)
    owner.rim:SetPoint("BOTTOMRIGHT", 1, -1)
    owner.rim:SetDrawLayer("BACKGROUND", -8)
    owner.fill = UI.Shape(owner, "BACKGROUND", radius, C.back)
    owner.fill:SetAllPoints()
    owner.fill:SetDrawLayer("BACKGROUND", -7)
end

local function Preview(page)
    local stage = CreateFrame("Frame", nil, page)
    stage:SetSize(270, 310)
    stage:SetPoint("TOPLEFT", PAD, -16)
    UI.Box(stage, C.line)
    UI.Text(stage, 11, C.soft, L.preview, true):SetPoint("TOPLEFT", 9, -7)
    local off = UI.Text(stage, 14, C.soft, L.iconOff, true)
    off:SetPoint("CENTER", 0, 36)

    local group = CreateFrame("Frame", nil, stage)
    group:SetPoint("CENTER", stage, "TOPLEFT", 112, -122)
    local main = DP.IconArt(group, 52, 0, 0, 0, .9)
    main:SetPoint("CENTER")
    local hints = {}
    for index = 1, 2 do hints[index] = DP.IconArt(group, 30, HINT[1], HINT[2], HINT[3], 1) end
    local cue = CreateFrame("Frame", nil, group)
    cue:SetSize(70, 26)
    cue:SetPoint("BOTTOM", group, "TOP", 0, 8)
    Plate(cue, 9)
    cue.text = UI.Text(cue, 18, C.text, "", true)
    cue.text:SetPoint("CENTER")
    local plate = CreateFrame("Frame", nil, group)
    plate:SetSize(100, 20)
    plate:SetPoint("TOP", group, "BOTTOM", 0, -6)
    Plate(plate, 8)
    plate.dot = UI.Image(plate, "ARTWORK", "dot")
    plate.dot:SetSize(8, 8)
    plate.dot:SetPoint("LEFT", 9, 0)
    plate.text = UI.Text(plate, 13, C.text, "", true)
    plate.text:SetPoint("LEFT", 22, 0)

    -- a piece of an action bar, two of its buttons marked
    local keys, marks = {}, {}
    for index = 1, 5 do
        local key = CreateFrame("Frame", nil, stage)
        key:SetSize(30, 30)
        key:SetPoint("BOTTOMLEFT", 48 + (index - 1) * 36, 26)
        key.square = UI.Rect(key, "BACKGROUND", C.key)
        key.square:SetAllPoints()
        key.round = UI.Image(key, "BACKGROUND", "dot", C.key)
        key.round:SetAllPoints()
        if index == 2 or index == 4 then
            local tone = index == 2 and NEXT or HINT
            local mark = { frame = UI.Box(key, tone, 2, 2), ring = UI.Image(key, "OVERLAY", "ring", tone) }
            mark.ring:SetPoint("TOPLEFT", -3, 3)
            mark.ring:SetPoint("BOTTOMRIGHT", 3, -3)
            marks[#marks + 1] = mark
        end
        keys[index] = key
    end

    UI.OnSync(function()
        if not page:IsVisible() then return end
        local db, module = DP.db, DP.classModule
        local round = db.shape == "round"
        group:SetShown(db.icon)
        off:SetShown(not db.icon)
        local scale = math.min(db.scale, 1.5)
        group:SetSize(52 * scale, 52 * scale)
        main:SetSize(52 * scale, 52 * scale)
        main:Shape(round)
        local list, first = DP.CooldownList(), nil
        local waits = {}
        for _, key in ipairs(list) do waits[key] = true end
        for _, key in ipairs(DP.RotationOrder()) do
            if not waits[key] and DP.Known(key) and not DP.Off(key) then
                first = key
                break
            end
        end
        main.art:SetTexture(first and SpellIcon(first) or UNKNOWN)
        for index, hint in ipairs(hints) do
            local small = 30 * scale
            hint:SetSize(small, small)
            hint:ClearAllPoints()
            hint:SetPoint("BOTTOMLEFT", group, "BOTTOMRIGHT", 4 + (index - 1) * (small + 3), 0)
            hint:Shape(round)
            hint:SetShown(list[index] ~= nil)
            if list[index] then hint.art:SetTexture(SpellIcon(list[index])) end
        end
        local word = module and module.Walk and db.cue and module.words and module.words.IN
        cue:SetShown(word and true or false)
        if word then
            local tone = module.cueColors and module.cueColors.IN or C.text
            cue.text:SetText(word)
            UI.Color(cue.text, tone)
            UI.Paint(cue.rim, tone, .9)
            cue:SetWidth(math.max(60, cue.text:GetStringWidth() + 28))
        end
        plate:SetShown(db.label)
        local text, now = DP.SituationText()
        plate.text:SetText(UI.Upper(text))
        UI.Paint(plate.dot, TONE[now])
        UI.Paint(plate.rim, TONE[now], .55)
        plate:SetWidth(34 + plate.text:GetStringWidth())
        for _, key in ipairs(keys) do
            key.square:SetShown(not round)
            key.round:SetShown(round)
        end
        for _, mark in ipairs(marks) do
            mark.frame:SetShown(db.glow and not round)
            mark.ring:SetShown(db.glow and round)
        end
    end)
end

local function Display(page)
    Preview(page)
    -- third entry: only of use while the icon is on
    local rows = {
        { L.rowIcon, "icon" }, { L.rowAlways, "always", true }, { L.rowLock, "lock", true }, { L.rowScale, "scale", true },
        { L.rowLabel, "label", true }, { L.rowGlow, "glow" }, { L.rowShape, "shape" }, { L.rowMinimap, "minimap" },
    }
    if DP.classModule and DP.classModule.Walk then rows[#rows + 1] = { L.rowCue, "cue", true } end
    rows[#rows + 1] = { L.rowCollect, "collect" }
    for index, info in ipairs(rows) do
        local key = info[2]
        local row = CreateFrame("Button", nil, page)
        row:SetSize(302, 28)
        row:SetPoint("TOPLEFT", 318, -16 - (index - 1) * 32)
        local label = UI.Text(row, 15, C.text, info[1], true)
        label:SetPoint("LEFT")
        local value = UI.Text(row, 15, C.cyan, "", true)
        value:SetPoint("RIGHT")
        local lead = UI.Rect(row, "ARTWORK", C.line)
        lead:SetHeight(1)
        lead:SetPoint("LEFT", label, "RIGHT", 8, -1)
        local function Step(sign, by)
            local step = CreateFrame("Button", nil, row)
            step:SetSize(20, 20)
            step.box = UI.Box(step, C.line)
            UI.Text(step, 15, C.cyan, sign, true):SetPoint("CENTER", 0, 1)
            step:SetScript("OnEnter", function() step.box:Tint(C.cyan) end)
            step:SetScript("OnLeave", function() step.box:Tint(C.line) end)
            step:SetScript("OnClick", function()
                if row.blocked then return end
                DP.Set("scale", math.max(.6, math.min(2, math.floor((DP.db.scale + by) * 20 + .5) / 20)))
            end)
            return step
        end
        if key == "scale" then
            Step("+", .05):SetPoint("RIGHT")
            value:SetPoint("RIGHT", -26, 0)
            value:SetWidth(52)
            value:SetJustifyH("CENTER")
            local less = Step("-", -.05)
            less:SetPoint("RIGHT", -84, 0)
            lead:SetPoint("RIGHT", less, "LEFT", -8, -1)
        else
            lead:SetPoint("RIGHT", value, "LEFT", -8, -1)
            row:SetScript("OnEnter", function() if not row.blocked then UI.Color(label, C.cyan) end end)
            row:SetScript("OnLeave", function() UI.Color(label, C.text) end)
            if key == "collect" then Tip(row, L.rowCollect, L.collectTip, L.collectTip2) end
            row:SetScript("OnClick", function()
                if row.blocked then return end
                if key == "shape" then
                    DP.Set("shape", DP.db.shape == "round" and "square" or "round")
                else
                    DP.Set(key, not DP.db[key])
                end
            end)
        end
        UI.OnSync(function()
            local now = DP.db[key]
            if key == "scale" then
                value:SetText(("%d %%"):format(now * 100 + .5))
            elseif key == "shape" then
                value:SetText(UI.Upper(now == "round" and L.shapeRound or L.shapeSquare))
            else
                value:SetText(UI.Upper(now and L.switchOn or L.switchOff))
                UI.Color(value, now and C.green or C.soft)
            end
            row.blocked = info[3] and not DP.db.icon or false
            row:SetAlpha(row.blocked and .35 or 1)
        end)
    end
end

-- Page three: which rotation runs, and the order of its spells.
local LEFT = { "items", "spells", "steps", "moves", "other" }
local NOTES = { "fight", "health", "effects", "others", "targets", "kind", "distance", "position", "ticks", "unknown" }

local function Report(rotation)
    local rows, left, lines = 0, 0, {}
    for _, row in ipairs(rotation.rows) do
        if row[1] then rows = rows + 1 end
    end
    for _, count in pairs(rotation.skipped) do left = left + count end
    lines[1] = L.summary:format(rows, left)
    local parts = {}
    for _, key in ipairs(LEFT) do
        if rotation.skipped[key] then parts[#parts + 1] = ("%s: %d"):format(L["left_" .. key], rotation.skipped[key]) end
    end
    if #parts > 0 then lines[#lines + 1] = L.leftOut .. " " .. table.concat(parts, ", ") .. "." end
    for _, key in ipairs(NOTES) do
        if rotation.notes[key] then lines[#lines + 1] = "– " .. L["note_" .. key] end
    end
    return table.concat(lines, "\n")
end

-- The spells of the rotation in use, in the order it asks for them.
function DP.RotationOrder()
    local module = DP.module
    if not module then return {} end
    if module.order then return module.order end
    local ok, rows = pcall(function()
        local mode = DP.Mode()
        return module.List(module.Look(mode), mode)
    end)
    local list, seen = {}, {}
    local function Add(key)
        if not seen[key] then
            seen[key] = true
            list[#list + 1] = key
        end
    end
    for _, row in ipairs(ok and rows or {}) do
        if row[1] == "@cooldowns" then
            for _, other in ipairs(module.others or {}) do Add(other) end
        elseif row[1] then
            Add(row[1])
        end
    end
    return list
end

local function Rotation(page)
    UI.Text(page, 12, C.soft, L.rotations, true):SetPoint("TOPLEFT", PAD, -15)
    local Entries = Pool(function(index)
        local row = CreateFrame("Button", nil, page)
        row:SetSize(280, 26)
        row:SetPoint("TOPLEFT", PAD, -38 - (index - 1) * 28)
        row.mark = UI.Image(row, "ARTWORK", "pointer", C.pink)
        row.mark:SetSize(10, 10)
        row.mark:SetPoint("LEFT", 0, 0)
        row.plus = UI.Text(row, 17, C.cyan, "+", true)
        row.plus:SetPoint("LEFT", 0, 1)
        row.text = UI.Text(row, 15, C.cyan, "", true)
        row.text:SetPoint("LEFT", 16, 0)
        row.note = UI.Text(row, 12, C.soft, "", true)
        row.note:SetPoint("LEFT", row.text, "RIGHT", 8, -1)
        row.drop = CreateFrame("Button", nil, row)
        row.drop:SetSize(20, 20)
        row.drop:SetPoint("RIGHT")
        row.drop.box = UI.Box(row.drop, C.line)
        UI.Text(row.drop, 12, C.red, "X", true):SetPoint("CENTER")
        row.drop:SetScript("OnEnter", function() row.drop.box:Tint(C.red) end)
        row.drop:SetScript("OnLeave", function() row.drop.box:Tint(C.line) end)
        row.drop:SetScript("OnClick", function() DP.RemoveCustom(row.entry.own) end)
        Tip(row.drop, L.remove)
        row:SetScript("OnClick", function()
            local entry = row.entry
            if entry.add then
                DP.ImportWindow()
            elseif entry.own then
                DP.UseCustom(entry.own)
            else
                DP.Set("mode", entry.mode)
            end
        end)
        return row
    end)
    local report = UI.Text(page, 11, C.soft)
    report:SetWidth(280)
    report:SetSpacing(2)

    UI.Text(page, 12, C.soft, L.order, true):SetPoint("TOPLEFT", 320, -15)
    local view = UI.Scroll(page, GLASS - 320)
    view:SetPoint("TOPLEFT", 320, -38)
    view:SetPoint("BOTTOMRIGHT", 0, 8)
    local Spells = Pool(function(index)
        local row = CreateFrame("Button", nil, view.child)
        row:SetSize(GLASS - 320 - PAD, 26)
        row:SetPoint("TOPLEFT", 0, -(index - 1) * 28)
        row.number = UI.Text(row, 12, C.soft, tostring(index), true)
        row.number:SetPoint("LEFT")
        row.number:SetWidth(18)
        row.number:SetJustifyH("RIGHT")
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(22, 22)
        row.icon:SetPoint("LEFT", 26, 0)
        row.icon:SetTexCoord(.08, .92, .08, .92)
        row.name = UI.Text(row, 13, C.text)
        row.name:SetPoint("LEFT", 56, 0)
        row.name:SetWidth(196)
        row.name:SetWordWrap(false)
        row.tag = UI.Text(row, 12, C.amber, "", true)
        row.tag:SetPoint("RIGHT", -4, 0)
        row.over = false
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        -- left: in or out of the rotation. right: cooldown or not, which only an imported list leaves to the player
        local function Explain()
            SpellTip(row.key, DP.Off(row.key) and L.tipOn or L.tipOff, not row.fixed and L.tipMark or nil)
        end
        row:SetScript("OnEnter", function()
            row.over = true
            UI.Color(row.name, C.cyan)
            Explain()
        end)
        row:SetScript("OnLeave", function()
            row.over = false
            UI.Color(row.name, row.dim and C.soft or C.text)
            GameTooltip:Hide()
        end)
        row:SetScript("OnClick", function(_, button)
            local rotation = DP.module
            if button == "RightButton" then
                if not row.fixed and rotation then DP.MarkCooldown(rotation, row.key, not rotation.cooldowns[row.key]) end
            else
                DP.SetOff(row.key, not DP.Off(row.key))
            end
            if row.over then Explain() end
        end)
        return row
    end)

    UI.OnSync(function()
        if not page:IsVisible() then return end
        local class, own, entries = DP.classModule, DP.CustomName(), {}
        for _, mode in ipairs(class and class.modes or {}) do
            local on = not own and DP.db.mode == mode
            entries[#entries + 1] = { mode = mode, text = class.words and class.words[mode] or L[mode] or mode, on = on,
                note = on and mode == "auto" and RotationName() or nil }
        end
        local names = {}
        for name in pairs(DP.db.custom) do names[#names + 1] = name end
        table.sort(names)
        for _, name in ipairs(names) do
            entries[#entries + 1] = { own = name, text = name, on = name == own, note = not DP.Custom(name) and L.broken or nil }
        end
        -- the last line takes in a rotation of the player's own
        entries[#entries + 1] = { add = true, text = L.addOwn }
        local rows = Entries(#entries)
        for index, entry in ipairs(entries) do
            local row = rows[index]
            row.entry = entry
            row.plus:SetShown(entry.add or false)
            row.mark:SetShown(entry.on or false)
            row.text:SetText(UI.Upper(entry.text))
            UI.Color(row.text, entry.on and C.pink or C.cyan)
            row.note:SetText(entry.note and UI.Upper(entry.note) or "")
            row.drop:SetShown(entry.own ~= nil)
        end
        local rotation = DP.module
        report:ClearAllPoints()
        report:SetPoint("TOPLEFT", PAD, -38 - #entries * 28 - 12)
        report:SetText(rotation and rotation.custom and rotation.skipped and Report(rotation) or "")

        local order = DP.RotationOrder()
        local spells = Spells(#order)
        for index, key in ipairs(order) do
            local row = spells[index]
            row.key = key
            row.fixed = not rotation.custom
            local missing, off = not DP.Known(key), DP.Off(key)
            row.dim = missing or off
            row.icon:SetTexture(SpellIcon(key))
            row.icon:SetDesaturated(row.dim)
            row.name:SetText(DP.Name(key) or key)
            if not row.over then UI.Color(row.name, row.dim and C.soft or C.text) end
            local waits = rotation.cooldowns and rotation.cooldowns[key]
            row.tag:SetText(UI.Upper(off and L.offTag or missing and L.notLearned or waits and L.cdTag or ""))
            UI.Color(row.tag, off and C.red or missing and C.soft or C.amber)
        end
        view.child:SetHeight(math.max(1, #order * 28))
        view.Update()
    end)
end

local PAGES = { Cooldowns, Display, Rotation }
local KEYS = { L.keyCooldowns, L.keyDisplay, L.keyRotation, L.keyImport, L.keyReport }
local ROTATION = 3

local function Open(index)
    current = math.min(index, #pages)
    for at, page in ipairs(pages) do page:SetShown(at == current) end
    DP.SyncMenus()
end

-- What stands on the glass above and below every page: who flies, and what the five keys do.
local function Frame(screen)
    local class = UI.Text(screen, 15, C.text, "", true)
    class:SetPoint("TOPLEFT", PAD, -8)
    local rotation = UI.Text(screen, 15, C.green, "", true)
    rotation:SetPoint("LEFT", class, "RIGHT", 10, 0)
    local now = UI.Text(screen, 15, C.text, "", true)
    now:SetPoint("TOPRIGHT", -PAD, -8)
    local word = UI.Text(screen, 12, C.soft, L.situationTitle, true)
    word:SetPoint("RIGHT", now, "LEFT", -8, -1)
    local upper, lower = UI.Rect(screen, "ARTWORK", C.line), UI.Rect(screen, "ARTWORK", C.line)
    upper:SetHeight(1)
    upper:SetPoint("TOPLEFT", PAD, -31)
    upper:SetPoint("TOPRIGHT", -PAD, -31)
    lower:SetHeight(1)
    lower:SetPoint("BOTTOMLEFT", PAD, 32)
    lower:SetPoint("BOTTOMRIGHT", -PAD, 32)
    local each, labels = GLASS / #KEYS, {}
    for index, text in ipairs(KEYS) do
        local function Press()
            if index == 4 then DP.ImportWindow() elseif index == 5 then DP.ReportWindow() else Open(index) end
        end
        local label = CreateFrame("Button", nil, screen)
        label:SetSize(each - 14, 20)
        label:SetPoint("BOTTOMLEFT", (index - 1) * each + 7, 6)
        label.fill = UI.Rect(label, "BACKGROUND", C.cyan)
        label.fill:SetAllPoints()
        label.text = UI.Text(label, 14, C.cyan, text, true)
        label.text:SetPoint("CENTER")
        label:SetScript("OnClick", Press)
        labels[index] = label
        -- the key itself, on the case right below its word
        local key = UI.Key(menu, "", 104, Press)
        key:SetPoint("BOTTOM", menu, "BOTTOMLEFT", 20 + (index - .5) * each, 22)
        local arrow = UI.Image(key, "OVERLAY", "pointer", C.mark)
        arrow:SetSize(9, 9)
        arrow:SetPoint("CENTER")
        arrow:SetRotation(math.pi / 2)
    end
    UI.OnSync(function()
        local module = DP.classModule
        class:SetText(UI.Upper(module and module.title or L.noClass))
        rotation:SetText(UI.Upper(RotationName()))
        local text, situation = DP.SituationText()
        now:SetText(UI.Upper(text))
        UI.Color(now, TONE[situation])
        for index, label in ipairs(labels) do
            label.fill:SetShown(index == current)
            UI.Color(label.text, index == current and C.ink or C.cyan)
        end
    end)
end

-- Beside the glass: the knob for the situation, the lamps for the one that applies, and the main switch.
local function Side()
    local x = -(SIDE + 16) / 2
    local function Groove(y)
        local dark = UI.Rect(menu, "ARTWORK", C.pit)
        dark:SetSize(104, 1)
        dark:SetPoint("TOP", menu, "TOPRIGHT", x, y)
        local light = UI.Rect(menu, "ARTWORK", C.edge, .6)
        light:SetSize(104, 1)
        light:SetPoint("TOP", dark, "BOTTOM")
    end
    UI.Text(menu, 12, C.mark, L.situationTitle, true):SetPoint("TOP", menu, "TOPRIGHT", x, -62)
    local stops = { { "auto", L.knobAuto }, { "boss", L.boss }, { "trash", L.trash }, { "solo", L.solo } }
    local knob = UI.Knob(menu, stops, function() return DP.db.situation end, DP.SetSituation)
    knob:SetPoint("TOP", menu, "TOPRIGHT", x, -104)
    Tip(knob, L.situationTitle, L.knobTip)
    Groove(-200)

    UI.Text(menu, 12, C.mark, L.applies, true):SetPoint("TOP", menu, "TOPRIGHT", x, -210)
    local tiles = {}
    for index, situation in ipairs(SITUATIONS) do
        local tile = CreateFrame("Frame", nil, menu)
        tile:SetSize(104, 22)
        tile:SetPoint("TOP", menu, "TOPRIGHT", x, -230 - (index - 1) * 26)
        UI.Shape(tile, "BACKGROUND", 3, C.pit):SetAllPoints()
        tile.light = UI.Shape(tile, "BORDER", 3, TONE[situation], .2)
        tile.light:SetPoint("TOPLEFT", 1, -1)
        tile.light:SetPoint("BOTTOMRIGHT", -1, 1)
        tile.text = UI.Text(tile, 13, C.soft, L[situation], true)
        tile.text:SetPoint("CENTER")
        tiles[situation] = tile
    end
    Groove(-314)

    UI.Text(menu, 12, C.mark, L.master, true):SetPoint("TOP", menu, "TOPRIGHT", x, -324)
    local lever = UI.Lever(menu, function() return DP.db.enabled end, function(on) DP.Set("enabled", on) end)
    lever:SetPoint("TOP", menu, "TOPRIGHT", x, -344)
    UI.Text(menu, 11, C.mark, L.switchOn, true):SetPoint("RIGHT", lever, "LEFT", -6, 12)
    UI.Text(menu, 11, C.mark, L.switchOff, true):SetPoint("RIGHT", lever, "LEFT", -6, -12)
    Groove(-400)

    -- the type plate
    local plate = CreateFrame("Frame", nil, menu)
    plate:SetSize(104, 36)
    plate:SetPoint("BOTTOM", menu, "BOTTOMRIGHT", x, 24)
    UI.Shape(plate, "BACKGROUND", 3, C.pit):SetAllPoints()
    local face = UI.Shape(plate, "BORDER", 2, C.key)
    face:SetPoint("TOPLEFT", 1, -1)
    face:SetPoint("BOTTOMRIGHT", -1, 1)
    UI.Text(plate, 11, C.mark, "WoW Forever", true):SetPoint("TOP", 0, -5)
    UI.Text(plate, 11, C.mark, L.series:format((DP.version or ""):match("[%d%.]+") or ""), true):SetPoint("BOTTOM", 0, 5)

    UI.OnSync(function()
        local now = DP.Situation()
        for situation, tile in pairs(tiles) do
            tile.light:SetShown(situation == now)
            UI.Color(tile.text, situation == now and TONE[situation] or C.soft)
        end
    end)
end

local function Build()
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
    tinsert(UISpecialFrames, "DPSPilotMenu")
    local screen = UI.Case(menu, L.deck, SIDE, FOOT)
    Frame(screen)
    Side()
    for index, build in ipairs(PAGES) do
        local page = CreateFrame("Frame", nil, screen)
        page:SetPoint("TOPLEFT", 0, -32)
        page:SetPoint("BOTTOMRIGHT", 0, 33)
        build(page)
        pages[index] = page
    end
    -- the situation changes by itself: the screen follows while it is open
    local wait = 0
    menu:SetScript("OnUpdate", function(_, passed)
        wait = wait + passed
        if wait >= .5 then
            wait = 0
            DP.SyncMenus()
        end
    end)
    menu:Hide()
end

-- The lists on the screen fill themselves anew: nothing to rebuild when a rotation comes or goes.
function DP.CustomChanged()
    DP.SyncMenus()
end

-- A smaller instrument of the same make, for the two windows that take or give text.
local function Device(name, title, height)
    local device = CreateFrame("Frame", name, UIParent)
    device:SetSize(600, height)
    device:SetPoint("CENTER")
    device:SetFrameStrata("FULLSCREEN_DIALOG")
    device:SetMovable(true)
    device:SetClampedToScreen(true)
    device:EnableMouse(true)
    device:RegisterForDrag("LeftButton")
    device:SetScript("OnDragStart", device.StartMoving)
    device:SetScript("OnDragStop", device.StopMovingOrSizing)
    tinsert(UISpecialFrames, name)
    return device, UI.Case(device, title, 0, FOOT)
end

local function Entry(parent, size, tone, lines)
    local box = CreateFrame("EditBox", nil, parent)
    if not box:SetFont(UI.MEDIA .. "Fonts\\Body.ttf", size, "") then box:SetFont(STANDARD_TEXT_FONT, size, "") end
    box:SetTextColor(tone[1], tone[2], tone[3])
    box:SetAutoFocus(false)
    box:SetMultiLine(lines)
    box:SetMaxLetters(0)
    return box
end

-- a framed field on the glass with a scrolling text in it, from below `above` down to the foot of the screen
local function Sheet(screen, above)
    local area = CreateFrame("Frame", nil, screen)
    area:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -8)
    area:SetPoint("BOTTOMRIGHT", -PAD, 34)
    UI.Box(area, C.line)
    local view = UI.Scroll(area, 512)
    view:SetPoint("TOPLEFT", 8, -8)
    view:SetPoint("BOTTOMRIGHT", -8, 8)
    local box = Entry(view.child, 12, C.text, true)
    box:SetPoint("TOPLEFT")
    box:SetWidth(498)
    box:SetScript("OnTextChanged", function(self)
        view.child:SetHeight(math.max(1, self:GetHeight()))
        view.Update()
    end)
    area:EnableMouse(true)
    area:SetScript("OnMouseDown", function() box:SetFocus() end)
    return box
end

local function Field(screen, width)
    local field = CreateFrame("Frame", nil, screen)
    field:SetSize(width, 24)
    UI.Box(field, C.line)
    return field
end

local SIMULATOR = "https://wowsims.com/forever/"
local importer
local function Problem(word)
    importer.status:SetText(word and L[word] or "")
end

local function BuildImporter()
    local screen
    importer, screen = Device("DPSPilotImport", L.importTitle, 540)
    -- where the text comes from: the address of the simulator to copy, and what to do there
    local from = UI.Text(screen, 13, C.soft, L.importSim, true)
    from:SetPoint("TOPLEFT", PAD, -18)
    local site = Field(screen, 300)
    site:SetPoint("TOPLEFT", 110, -12)
    importer.site = Entry(site, 12, C.cyan, false)
    importer.site:SetPoint("TOPLEFT", 8, 0)
    importer.site:SetPoint("BOTTOMRIGHT", -8, 0)
    importer.site:SetScript("OnEscapePressed", importer.site.ClearFocus)
    importer.site:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    importer.site:SetScript("OnTextChanged", function(self, typed)
        if typed then
            self:SetText(SIMULATOR)
            self:HighlightText()
        end
    end)
    local steps = UI.Text(screen, 12, C.text, L.importSteps)
    steps:SetPoint("TOPLEFT", PAD, -48)
    steps:SetSpacing(4)
    local label = UI.Text(screen, 13, C.soft, L.importNameLabel, true)
    label:SetPoint("TOPLEFT", PAD, -116)
    local field = Field(screen, 300)
    field:SetPoint("TOPLEFT", 110, -110)
    importer.name = Entry(field, 13, C.cyan, false)
    importer.name:SetPoint("TOPLEFT", 8, 0)
    importer.name:SetPoint("BOTTOMRIGHT", -8, 0)
    importer.name:SetScript("OnEscapePressed", importer.name.ClearFocus)
    local hint = UI.Text(screen, 12, C.soft, L.importHint)
    hint:SetPoint("TOPLEFT", PAD, -146)
    importer.text = Sheet(screen, hint)
    importer.text:SetScript("OnEscapePressed", importer.text.ClearFocus)
    importer.status = UI.Text(screen, 12, C.amber)
    importer.status:SetPoint("BOTTOMLEFT", PAD, 10)
    importer.status:SetWidth(528)
    importer.status:SetWordWrap(false)

    importer.take = UI.Key(importer, L.importDo, 150, function()
        local problem = DP.Import(importer.name:GetText(), importer.text:GetText())
        Problem(problem)
        if not problem then
            importer:Hide()
            DP.Options(ROTATION)
        end
    end, true)
    importer.take:SetPoint("BOTTOMRIGHT", -22, 22)
    UI.Key(importer, L.importCancel, 130, function() importer:Hide() end):SetPoint("RIGHT", importer.take, "LEFT", -12, 0)
end

local FORM = "https://forms.gle/Y7hq7YbWRnqmLHDs6"
local reporter
function DP.ReportWindow()
    if not reporter then
        local screen
        reporter, screen = Device("DPSPilotReport", L.reportTitle, 470)
        -- the game opens no web pages: the address of the form is there to be copied
        local label = UI.Text(screen, 13, C.soft, L.reportForm, true)
        label:SetPoint("TOPLEFT", PAD, -18)
        local field = Field(screen, 300)
        field:SetPoint("LEFT", label, "RIGHT", 12, 0)
        local link = Entry(field, 12, C.cyan, false)
        link:SetPoint("TOPLEFT", 8, 0)
        link:SetPoint("BOTTOMRIGHT", -8, 0)
        link:SetScript("OnEscapePressed", link.ClearFocus)
        -- not the method itself as the handler: the game hands a handler more than the frame, and HighlightText would
        -- take that for a position in the text
        link:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
        link:SetScript("OnTextChanged", function(self, typed)
            if typed then
                self:SetText(FORM)
                self:HighlightText()
            end
        end)
        reporter.link = link
        local hint = UI.Text(screen, 12, C.soft, L.reportHint)
        hint:SetPoint("TOPLEFT", PAD, -52)
        local box = Sheet(screen, hint)
        box:SetScript("OnEscapePressed", function() reporter:Hide() end)
        reporter.text = box
        local all = UI.Key(reporter, L.reportSelect, 170, function()
            box:SetFocus()
            box:HighlightText()
        end, true)
        all:SetPoint("BOTTOMRIGHT", -22, 22)
        -- after sending the counting starts over, or the same fights would be sent twice
        reporter.sent = UI.Key(reporter, L.reportSent, 150, function()
            DP.DataSent()
            reporter:Hide()
        end)
        reporter.sent:SetPoint("RIGHT", all, "LEFT", -12, 0)
        reporter.all = all
        reporter.cancel = UI.Key(reporter, L.importCancel, 130, function() reporter:Hide() end)
    end
    -- nothing counted, nothing to mark as sent: the other key moves up
    local counted = DP.Collected() > 0
    reporter.sent:SetShown(counted)
    reporter.cancel:ClearAllPoints()
    reporter.cancel:SetPoint("RIGHT", counted and reporter.sent or reporter.all, "LEFT", -12, 0)
    reporter.text:SetText(DP.ReportText())
    reporter.link:SetText(FORM)
    reporter:Show()
    reporter.text:SetFocus()
    reporter.text:HighlightText()
end

function DP.ImportWindow()
    if not importer then BuildImporter() end
    importer.site:SetText(SIMULATOR)
    importer.name:SetText("")
    importer.text:SetText("")
    Problem(nil)
    importer:Show()
    importer.name:SetFocus()
end

function DP.Options(index)
    if not menu then Build() end
    if menu:IsShown() and not index then
        menu:Hide()
        return
    end
    menu:Show()
    Open(index or current)
end
