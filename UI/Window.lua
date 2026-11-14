-- Kor'kron Hub: the window. The guild's emblem in the middle, the Kor'kron mods in a ring around it, and under
-- the ring the picked mod: what it does, then its buttons (or where to get it).
local _, Hub = ...

local UI, Style = Hub.UI, Hub.Style
local C = Style.COLOR
local Window = {}
Hub.Window = Window

local WIDTH = 360
local RADIUS = 112                        -- ring centre to a mod's centre
local NODE, EMBLEM = 52, 100              -- across
local LABEL_H = 14                        -- a mod's name under its icon
local RING_Y = -(Style.BAND + 12 + NODE / 2 + RADIUS) -- the ring's centre, below the title band
local PANEL_Y = RING_Y - RADIUS - NODE / 2 - LABEL_H - 12 -- the divider under the ring
local BODY_Y = PANEL_Y - 96               -- under the picked mod's name and three lines of "about"
local BUTTON_W, BUTTON_GAP, PER_ROW, ROW_H = 104, 8, 3, 30
local BOTTOM = 18                         -- space under the last row, the frame's edge included

local frame, panel
local nodes, buttons = {}, {}
local selected -- the picked mod's id

-- where mod i of n sits, from the ring's centre: the first at the top, the rest clockwise
function Window.RingPoint(i, n, radius)
    local angle = math.pi / 2 - (i - 1) * 2 * math.pi / n
    return math.cos(angle) * radius, math.sin(angle) * radius
end

local STATE_TIP = {
    ready = "Click to see its buttons.",
    off = "Installed, but turned off in your AddOns list.",
    missing = "You don't have this one yet. Click to see where to get it.",
}

local function CreateNode()
    local node = CreateFrame("Button", nil, frame)
    Style.Ring(node, NODE)
    node.label = UI.Text(node, "bold", 12)
    node.label:SetPoint("TOP", node, "BOTTOM", 0, -3)
    node.label:SetWidth(120)
    node.label:SetJustifyH("CENTER")
    node:SetScript("OnClick", function(self) Hub.Safe(Window.Select, Window, self.mod.id) end)
    node:SetScript("OnEnter", function(self)
        UI.Tip(self, "|cffc41f3bKor'kron|r " .. self.mod.name, self.mod.about, STATE_TIP[self.mod.state])
    end)
    node:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return node
end

local function DrawRing(mods)
    for i, mod in ipairs(mods) do
        local node = nodes[i] or CreateNode()
        nodes[i] = node
        node.mod = mod
        node.modId = mod.id
        node.icon:SetTexture(mod.icon)
        local picked, off = mod.id == selected, mod.state ~= "ready"
        Style.SetRingState(node, picked, off)
        local color = picked and C.pale or off and C.muted or C.soft
        node.label:SetText(mod.name)
        node.label:SetTextColor(color[1], color[2], color[3])
        local x, y = Window.RingPoint(i, #mods, RADIUS)
        node:ClearAllPoints()
        node:SetPoint("CENTER", frame, "TOP", x, RING_Y + y)
        node:Show()
    end
    for i = #mods + 1, #nodes do
        nodes[i]:Hide()
    end
end

local function CreateButton()
    local btn = UI.Button(frame, "", BUTTON_W, function(self, mouse) self.def.onClick(mouse) end)
    btn:SetScript("OnEnter", function(self)
        if self.def.tooltip then UI.Tip(self, self.def.text, self.def.tooltip) end
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return btn
end

-- the mod's buttons, three to a row, the first in red; returns the height they take
local function DrawButtons(defs)
    for i, def in ipairs(defs) do
        local btn = buttons[i] or CreateButton()
        buttons[i] = btn
        btn.def = def
        btn:SetText(def.text:upper())
        Style.SetButtonKind(btn, i == 1)
        local col, row = (i - 1) % PER_ROW, math.floor((i - 1) / PER_ROW)
        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", frame, "TOP", -WIDTH / 2 + 16 + col * (BUTTON_W + BUTTON_GAP), BODY_Y - row * ROW_H)
        btn:Show()
    end
    for i = #defs + 1, #buttons do
        buttons[i]:Hide()
    end
    return math.ceil(#defs / PER_ROW) * ROW_H
end

-- returns the height the body takes
local function DrawBody(mod)
    panel.note:Hide()
    panel.url:Hide()
    local ready = mod and mod.state == "ready"
    local height = DrawButtons(ready and mod.buttons or {})
    if not mod or ready then return height end
    panel.note:Show()
    if mod.state == "off" then
        panel.note:SetText("Installed, but turned off. Turn it on in the AddOns list on the character screen.")
        return 32
    end
    panel.note:SetText("You don't have it yet. In WowUp, pick Install from URL and paste this address (click it, then Ctrl+C):")
    panel.url.address = mod.url
    panel.url:SetText(mod.url)
    panel.url:Show()
    return 64
end

local function DrawPanel(mods)
    local mod
    for _, m in ipairs(mods) do
        if m.id == selected then mod = m end
    end
    if mod then
        panel.name:SetText("Kor'kron " .. mod.name)
        panel.about:SetText(mod.about)
    else
        selected = nil
        panel.name:SetText("Kor'kron Hub")
        panel.about:SetText("Click a mod in the ring to see what it can do.")
    end
    frame:SetHeight(-BODY_Y + DrawBody(mod) + BOTTOM)
end

local function Build()
    frame = UI.CreateWindow("KorkronHubWindow", WIDTH, -BODY_Y + BOTTOM, "Kor'kron Hub")

    local emblem = CreateFrame("Frame", nil, frame)
    emblem:SetPoint("CENTER", frame, "TOP", 0, RING_Y)
    Style.Emblem(emblem, EMBLEM):SetTexture(Hub.EMBLEM)

    panel = {}
    local divider = Style.Divider(frame)
    divider:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, PANEL_Y)
    divider:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, PANEL_Y)
    panel.name = UI.Text(frame, "title", 20, C.gold)
    panel.name:SetPoint("TOPLEFT", frame, "TOP", -WIDTH / 2 + 16, PANEL_Y - 14)
    panel.name:SetWidth(WIDTH - 32)
    panel.about = UI.Text(frame, "body", 13, C.soft, true)
    panel.about:SetPoint("TOPLEFT", panel.name, "BOTTOMLEFT", 0, -6)
    panel.about:SetWidth(WIDTH - 32)
    panel.about:SetJustifyV("TOP")
    panel.note = UI.Text(frame, "body", 13, C.soft, true)
    panel.note:SetPoint("TOPLEFT", frame, "TOP", -WIDTH / 2 + 16, BODY_Y)
    panel.note:SetWidth(WIDTH - 32)

    -- the address to copy: picked whole when clicked, and put back if someone types in it
    local url = CreateFrame("EditBox", nil, frame, "BackdropTemplate")
    Style.EditBox(url)
    url:SetSize(WIDTH - 32, 22)
    url:SetPoint("TOPLEFT", panel.note, "BOTTOMLEFT", 0, -8)
    url:SetAutoFocus(false)
    url:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    url:SetScript("OnTextChanged", function(self, userInput)
        if userInput then
            self:SetText(self.address)
            self:HighlightText()
        end
    end)
    url:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    panel.url = url

    frame:HookScript("OnShow", function() Hub.Safe(Window.Refresh, Window) end)
end

function Window:Refresh()
    if not (frame and frame:IsShown()) then return end
    local mods = Hub.Mods()
    DrawRing(mods)
    DrawPanel(mods)
end

function Window:Select(id)
    selected = id
    self:Refresh()
end

function Window:Toggle()
    if not frame then Build() end
    frame:SetShown(not frame:IsShown())
end
