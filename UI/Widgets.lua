local _, Hub = ...

local Style = Hub.Style
local UI = {}
Hub.UI = UI

function UI.CreateWindow(name, width, height, title)
    local frame = CreateFrame("Frame", name, UIParent)
    frame:SetSize(width, height)
    frame:SetPoint("CENTER")
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetFrameStrata("HIGH")
    frame:SetToplevel(true)
    frame:HookScript("OnShow", function(self) self:Raise() end)
    frame:Hide()
    tinsert(UISpecialFrames, name)
    Style.Window(frame, title)
    return frame
end

function UI.Tip(owner, title, ...)
    GameTooltip:SetOwner(owner, "ANCHOR_TOP")
    GameTooltip:AddLine(title)
    for i = 1, select("#", ...) do
        GameTooltip:AddLine((select(i, ...)), 1, 1, 1, true)
    end
    GameTooltip:Show()
end

function UI.Button(parent, text, width, onClick)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(width or 100, 24)
    Style.Button(btn)
    btn:SetText(text:upper())
    btn:SetScript("OnClick", function(...) Hub.Safe(onClick, ...) end)
    return btn
end

function UI.Text(parent, kind, size, color, wrap)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    Style.Font(fs, kind, size, color)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(wrap and true or false)
    return fs
end
