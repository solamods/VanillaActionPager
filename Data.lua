local addonName, ns = ...

-- SavedVariables schema version
local SCHEMA_VERSION = 1

-- Default modifier-to-page mappings
-- WoW action bar pages: 1 = main bar, 2-6 = additional bars
local DEFAULT_MAPPINGS = {
    SHIFT = 2,  -- Shift pages to bar 2
    CTRL  = 0,  -- 0 = disabled
    ALT   = 0,  -- 0 = disabled
}

local DEFAULT_DB = {
    schemaVersion = SCHEMA_VERSION,
    enabled = true,
    mappings = {},
    debug = false,
    restorePage = 1, -- page to return to on key release
}

function ns.InitDB()
    if not VanillaActionPagerDB then
        VanillaActionPagerDB = {}
    end

    local db = VanillaActionPagerDB

    -- Schema migration
    if not db.schemaVersion or db.schemaVersion < SCHEMA_VERSION then
        db.schemaVersion = SCHEMA_VERSION
    end

    -- Fill defaults
    if db.enabled == nil then db.enabled = DEFAULT_DB.enabled end
    if db.debug == nil then db.debug = DEFAULT_DB.debug end
    if db.restorePage == nil then db.restorePage = DEFAULT_DB.restorePage end

    if not db.mappings then
        db.mappings = {}
    end

    for modifier, page in pairs(DEFAULT_MAPPINGS) do
        if db.mappings[modifier] == nil then
            db.mappings[modifier] = page
        end
    end

    ns.db = db
end

function ns.GetMapping(modifier)
    return ns.db and ns.db.mappings[modifier] or 0
end

function ns.SetMapping(modifier, page)
    if ns.db then
        ns.db.mappings[modifier] = page
    end
end

function ns.IsEnabled()
    return ns.db and ns.db.enabled or false
end

function ns.SetEnabled(enabled)
    if ns.db then
        ns.db.enabled = enabled
    end
end

function ns.GetRestorePage()
    return ns.db and ns.db.restorePage or 1
end

function ns.SetRestorePage(page)
    if ns.db then
        ns.db.restorePage = page
    end
end

-- Valid modifier keys (left/right variants map to these)
ns.MODIFIERS = { "SHIFT", "CTRL", "ALT" }

-- Map raw modifier key names to canonical names
ns.MODIFIER_MAP = {
    LSHIFT = "SHIFT", RSHIFT = "SHIFT",
    LCTRL  = "CTRL",  RCTRL  = "CTRL",
    LALT   = "ALT",   RALT   = "ALT",
}

-- Action bar page range
ns.MIN_PAGE = 1
ns.MAX_PAGE = 6
