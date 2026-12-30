-- DPS-Pilot runs alone. With MaxDps loaded as well, a window offers to switch MaxDps off for this character.
local _, DP = ...
local UI, L, Call = DP.UI, DP.L, DP.Call
local C = UI.C
local window

function DP.MaxDpsLoaded()
    return Call(C_AddOns and C_AddOns.IsAddOnLoaded, "MaxDps") == true or type(_G.MaxDps) == "table"
end

local function SwitchOff()
    if Call(InCombatLockdown) == true then
        DP.Say(L.noticeFight)
        return
    end
    -- for this character only, as the addon list does it
    local me = Call(UnitGUID, "player")
    if type(me) ~= "string" or not (C_AddOns and C_AddOns.DisableAddOn) then
        DP.Say(L.noticeFailed)
        return
    end
    C_AddOns.DisableAddOn("MaxDps", me)
    if C_AddOns.SaveAddOns then C_AddOns.SaveAddOns() end
    ReloadUI()
end

local function Build()
    window = CreateFrame("Frame", "DPSPilotNotice", UIParent)
    window:SetSize(520, 250)
    window:SetPoint("CENTER", 0, 120)
    window:SetFrameStrata("DIALOG")
    window:EnableMouse(true)
    local screen = UI.Case(window, L.noticeTitle, 0, 50)
    local body = UI.Text(screen, 13, C.text)
    body:SetPoint("TOPLEFT", 16, -14)
    body:SetWidth(448)
    body:SetSpacing(3)
    local weave = Call(C_AddOns and C_AddOns.IsAddOnLoaded, "WeavePilot") == true
    body:SetText(L.noticeText .. (weave and " " .. L.noticeWeave or ""))
    window.off = UI.Key(window, L.noticeOff, 270, SwitchOff, true)
    window.off:SetPoint("BOTTOMRIGHT", -22, 22)
    window.later = UI.Key(window, L.noticeLater, 130, function() window:Hide() end)
    window.later:SetPoint("RIGHT", window.off, "LEFT", -12, 0)
end

function DP.MaxDpsNotice()
    if not DP.MaxDpsLoaded() then return end
    if not window then Build() end
    window:Show()
end
