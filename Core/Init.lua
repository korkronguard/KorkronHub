-- Kor'kron Hub: namespace, chat output, error capture, game events.
local ADDON_NAME, Hub = ...

KorkronHub = Hub -- the other Kor'kron mods call KorkronHub.Register

Hub.name = ADDON_NAME
Hub.TITLE = "|cffc41f3bKor'kron|r Hub"

-- the guild's emblem, in the middle of the ring and on the minimap button: a stand-in until the guild picks its
-- branding (then the in-game tabard, or the guild's own art shipped in a Media folder)
Hub.EMBLEM = "Interface\\Icons\\INV_BannerPVP_01"

local CHAT_TAG = "|cffc41f3bKor'kron Hub:|r "

function Hub:Print(text)
    DEFAULT_CHAT_FRAME:AddMessage(CHAT_TAG .. text)
end

-- errors ------------------------------------------------------------------------
-- WoW hides addon errors by default, so a failure would silently stop a feature. Everything
-- event-, click- and command-driven runs through Safe: errors are kept for /khub errors
-- and announced once in chat (again after /khub errors clear).
Hub.errors = {}

local function RecordError(err)
    err = tostring(err)
    for _, e in ipairs(Hub.errors) do
        if e.message == err then
            e.count = e.count + 1
            return
        end
    end
    local first = #Hub.errors == 0
    table.insert(Hub.errors, { message = err, count = 1, time = time() })
    if #Hub.errors > 20 then table.remove(Hub.errors, 1) end
    if first then
        Hub:Print("something went wrong. Type |cffffd100/khub errors|r to see what, and send it to the addon author.")
    end
end

local function Traceback(e)
    local stack = debugstack and debugstack(2, 4, 0)
    return tostring(e) .. (stack and ("\n" .. stack) or "")
end

function Hub.Safe(fn, ...)
    local n = select("#", ...)
    local ok, result
    if n == 0 then
        ok, result = xpcall(fn, Traceback)
    else
        local args = { ... }
        ok, result = xpcall(function() return fn(unpack(args, 1, n)) end, Traceback)
    end
    if not ok then
        RecordError(result)
        return nil
    end
    return result
end

-- game events --------------------------------------------------------------------

local eventFrame = CreateFrame("Frame")
local eventHandlers = {}

function Hub:RegisterEvent(event, handler)
    if not eventHandlers[event] then
        eventFrame:RegisterEvent(event)
        eventHandlers[event] = {}
    end
    table.insert(eventHandlers[event], handler)
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
    for _, handler in ipairs(eventHandlers[event]) do
        Hub.Safe(handler, ...)
    end
end)
