local _, Hub = ...

local registered = {}
local extra = {}

local function CatalogEntry(id)
    for _, entry in ipairs(Hub.CATALOG) do
        if entry.id == id then return entry end
    end
end

function Hub.Register(id, spec)
    local entry = CatalogEntry(id)
    assert(type(id) == "string" and type(spec) == "table" and type(spec.buttons) == "table",
        "KorkronHub.Register(id, { name, icon, about, buttons })")
    assert(entry or (spec.name and spec.icon and spec.about), "KorkronHub.Register: " .. id .. " needs a name, icon and about")
    if not entry and not registered[id] then table.insert(extra, id) end
    registered[id] = spec
    Hub.Window:Refresh()
end

local function State(id)
    if registered[id] or C_AddOns.IsAddOnLoaded(id) then return "ready" end
    local _, _, _, _, reason = C_AddOns.GetAddOnInfo(id)
    return reason == "MISSING" and "missing" or "off"
end

local function OpenButton(entry)
    return { { text = "Open", onClick = function() SlashCmdList[entry.slash]("") end } }
end

local function Describe(id, entry)
    local spec = registered[id] or {}
    entry = entry or {}
    local mod = {
        id = id,
        name = spec.name or entry.name,
        icon = spec.icon or entry.icon,
        about = spec.about or entry.about,
        url = entry.url,
        state = State(id),
    }
    if mod.state == "ready" then mod.buttons = spec.buttons or OpenButton(entry) end
    return mod
end

function Hub.Mods()
    local list = {}
    for _, entry in ipairs(Hub.CATALOG) do
        local mod = Describe(entry.id, entry)
        if mod.state ~= "missing" or mod.url then table.insert(list, mod) end
    end
    for _, id in ipairs(extra) do
        table.insert(list, Describe(id, nil))
    end
    return list
end
