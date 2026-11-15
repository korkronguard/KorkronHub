local ADDON_NAME, Hub = ...

KorkronHub = Hub

Hub.name = ADDON_NAME
Hub.TITLE = "|cffc41f3bKor'kron|r Hub"

local CHAT_TAG = "|cffc41f3bKor'kron Hub:|r "

function Hub:Print(text)
    DEFAULT_CHAT_FRAME:AddMessage(CHAT_TAG .. text)
end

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
