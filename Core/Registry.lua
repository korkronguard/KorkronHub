-- Kor'kron Hub: what the ring shows. Mods register themselves; the catalog (Data/Mods.lua) covers the rest.
--
-- A Kor'kron mod joins the Hub with `## OptionalDeps: KorkronHub` in its .toc and, while loading:
--   if KorkronHub then KorkronHub.Register("KorkronRoster", {
--       name = "Roster", icon = "Interface\\Icons\\...", about = "One or two sentences.",
--       buttons = { { text = "Work Orders", tooltip = "optional", onClick = function() ... end }, ... },
--   }) end
-- The id is the mod's folder name. A mod in the catalog may leave out name, icon and about.
local _, Hub = ...

local registered = {} -- id -> what the mod registered
local extra = {}      -- registered ids that aren't in the catalog, in the order they came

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

-- "ready" (loaded), "off" (installed but turned off in the AddOns list) or "missing"
local function State(id)
    if registered[id] or C_AddOns.IsAddOnLoaded(id) then return "ready" end
    local _, _, _, _, reason = C_AddOns.GetAddOnInfo(id)
    return reason == "MISSING" and "missing" or "off"
end

-- an installed mod that doesn't register yet gets one button: its own slash command, as typed with nothing after it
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

-- every mod in the ring, in order: the catalog's (the ones you don't have only if there's somewhere to get them),
-- then the other registered ones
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
