-- Kor'kron Hub: startup and /khub.
local ADDON_NAME, Hub = ...

Hub:RegisterEvent("ADDON_LOADED", function(name)
    if name ~= ADDON_NAME then return end
    KorkronHubDB = KorkronHubDB or {}
    Hub.db = KorkronHubDB
    Hub.db.minimap = Hub.db.minimap or { angle = 180 }
end)

Hub:RegisterEvent("PLAYER_LOGIN", function()
    Hub.MinimapButton.Create()
end)

-- /khub errors is for sending problems to the author, so the help line leaves it out
local function ShowErrors(rest)
    if rest == "clear" then
        Hub.errors = {}
        Hub:Print("errors cleared.")
        return
    end
    if #Hub.errors == 0 then
        Hub:Print("no errors.")
        return
    end
    for _, e in ipairs(Hub.errors) do
        Hub:Print(string.format("%s (x%d): %s", date("%H:%M", e.time), e.count, e.message))
    end
end

local function HandleCommand(msg)
    local cmd, rest = strtrim(msg or ""):lower():match("^(%S*)%s*(.-)$")
    if cmd == "" then
        Hub.Window:Toggle()
    elseif cmd == "errors" then
        ShowErrors(rest)
    else
        Hub:Print("|cffffd100/khub|r opens the Kor'kron Hub: every Kor'kron mod in one place.")
    end
end

SLASH_KORKRONHUB1 = "/khub"
SlashCmdList.KORKRONHUB = function(msg) Hub.Safe(HandleCommand, msg) end
