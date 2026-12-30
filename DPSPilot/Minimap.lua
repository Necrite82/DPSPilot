-- The button on the minimap: settings on a left click, the next situation on a right click.
local _, DP = ...
local L = DP.L
local button

local function Place()
    local angle = math.rad(tonumber(DP.db.minimapAngle) or 250)
    local radius = Minimap:GetWidth() / 2 + 5
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function FollowCursor()
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    DP.db.minimapAngle = math.deg(math.atan2(cy / scale - my, cx / scale - mx))
    Place()
end

local function Tip(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText("DPS-Pilot")
    GameTooltip:AddLine(L.situation:format(DP.SituationText()) .. " · " .. L[DP.CooldownMode()], 1, .82, .3)
    GameTooltip:AddLine(L.minimapLeft, .8, .83, .86)
    GameTooltip:AddLine(L.minimapRight, .8, .83, .86)
    GameTooltip:AddLine(L.minimapDrag, .8, .83, .86)
    GameTooltip:Show()
end

function DP.UpdateMinimapButton()
    if button then button:SetShown(DP.db.minimap) end
end

function DP.CreateMinimapButton()
    if button or not Minimap then return end
    button = CreateFrame("Button", "DPSPilotMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetSize(20, 20)
    background:SetPoint("TOPLEFT", 7, -5)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\AddOns\\DPSPilot\\Media\\icon")
    icon:SetSize(19, 19)
    icon:SetPoint("TOPLEFT", 6, -5)
    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")

    button:SetScript("OnClick", function(self, mouse)
        if mouse == "RightButton" then
            DP.NextSituation()
            if GameTooltip:IsOwned(self) then Tip(self) end
        else
            DP.Options()
        end
    end)
    button:SetScript("OnDragStart", function(self)
        GameTooltip:Hide()
        self:SetScript("OnUpdate", FollowCursor)
    end)
    button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    button:SetScript("OnEnter", Tip)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    Place()
    DP.UpdateMinimapButton()
end
