local addonName, ns = ...

ns.PageManager = {}

-- Track which modifiers are currently held
local activeModifiers = {}

-- Track if we paged away from the restore page
local isPaged = false

function ns.PageManager:Init()
    activeModifiers = {}
    isPaged = false

    ns.Core:RegisterEvent("MODIFIER_STATE_CHANGED", function(event, key, state)
        ns.PageManager:OnModifierChanged(key, state)
    end)

    -- Return to restore page on entering combat if no modifier held
    ns.Core:RegisterEvent("PLAYER_REGEN_DISABLED", function()
        if not ns.IsEnabled() then return end
        -- If entering combat with no modifiers held, ensure we're on restore page
        if not ns.PageManager:AnyModifierHeld() then
            ns.PageManager:RestorePage()
        end
    end)

    ns.Debug:Info("PageManager", "Initialized")
end

function ns.PageManager:OnModifierChanged(key, state)
    if not ns.IsEnabled() then return end

    local modifier = ns.MODIFIER_MAP[key]
    if not modifier then return end

    local targetPage = ns.GetMapping(modifier)
    if targetPage == 0 then return end -- This modifier is disabled

    if state == 1 then
        -- Modifier pressed
        activeModifiers[modifier] = true
        ns.Debug:Log("PageManager", modifier .. " pressed -> page " .. targetPage)
        ns.PageManager:SetPage(targetPage)
    else
        -- Modifier released
        activeModifiers[modifier] = nil

        -- Check if any other mapped modifier is still held
        local highestPriority = ns.PageManager:GetHighestPriorityPage()
        if highestPriority then
            ns.Debug:Log("PageManager", modifier .. " released, " .. highestPriority.modifier .. " still held -> page " .. highestPriority.page)
            ns.PageManager:SetPage(highestPriority.page)
        else
            ns.Debug:Log("PageManager", modifier .. " released -> restore page " .. ns.GetRestorePage())
            ns.PageManager:RestorePage()
        end
    end
end

-- When multiple modifiers are held, use priority order: SHIFT > CTRL > ALT
-- The last pressed takes priority, but on release we fall back to remaining
function ns.PageManager:GetHighestPriorityPage()
    for _, modifier in ipairs(ns.MODIFIERS) do
        if activeModifiers[modifier] then
            local page = ns.GetMapping(modifier)
            if page > 0 then
                return { modifier = modifier, page = page }
            end
        end
    end
    return nil
end

function ns.PageManager:AnyModifierHeld()
    for modifier, held in pairs(activeModifiers) do
        if held and ns.GetMapping(modifier) > 0 then
            return true
        end
    end
    return false
end

function ns.PageManager:SetPage(page)
    if page < ns.MIN_PAGE or page > ns.MAX_PAGE then return end

    local currentPage = GetActionBarPage()
    if currentPage ~= page then
        ChangeActionBarPage(page)
        isPaged = true
        ns.Debug:Log("PageManager", "Changed to page " .. page)
    end
end

function ns.PageManager:RestorePage()
    local restorePage = ns.GetRestorePage()
    local currentPage = GetActionBarPage()
    if currentPage ~= restorePage then
        ChangeActionBarPage(restorePage)
        ns.Debug:Log("PageManager", "Restored to page " .. restorePage)
    end
    isPaged = false
end
