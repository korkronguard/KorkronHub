-- Kor'kron Hub: minimap button (drag to move around the minimap edge).
local _, Hub = ...

local MinimapButton = {}
Hub.MinimapButton = MinimapButton

local button

local function UpdatePosition()
    local angle = math.rad(Hub.db.minimap.angle)
    local radius = (Minimap:GetWidth() / 2) + 5
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function OnDragUpdate()
    local mx, my = Minimap:GetCenter()
    local scale = Minimap:GetEffectiveScale()
    local cx, cy = GetCursorPosition()
    cx, cy = cx / scale, cy / scale
    Hub.db.minimap.angle = math.deg(math.atan2(cy - my, cx - mx)) % 360
    UpdatePosition()
end

function MinimapButton.Create()
    button = CreateFrame("Button", "KorkronHubMinimapButton", Minimap)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForDrag("LeftButton")
    Hub.Style.Ring(button, 31):SetTexture(Hub.EMBLEM)

    button:SetScript("OnClick", function() Hub.Safe(Hub.Window.Toggle, Hub.Window) end)
    button:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", OnDragUpdate) end)
    button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(Hub.TITLE)
        GameTooltip:AddLine("Click: open", 0, 1, 0)
        GameTooltip:AddLine("Drag: move button", 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    UpdatePosition()
end
