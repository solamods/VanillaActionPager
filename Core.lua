local addonName, ns = ...

ns.Core = {}

local eventFrame = CreateFrame("Frame")
local registeredEvents = {}

function ns.Core:RegisterEvent(event, handler)
    if not registeredEvents[event] then
        registeredEvents[event] = {}
        eventFrame:RegisterEvent(event)
    end
    table.insert(registeredEvents[event], handler)
end

function ns.Core:UnregisterEvent(event)
    registeredEvents[event] = nil
    eventFrame:UnregisterEvent(event)
end

eventFrame:SetScript("OnEvent", function(self, event, ...)
    local handlers = registeredEvents[event]
    if handlers then
        for _, handler in ipairs(handlers) do
            handler(event, ...)
        end
    end
end)

-- Addon initialization
ns.Core:RegisterEvent("ADDON_LOADED", function(event, loadedAddon)
    if loadedAddon ~= addonName then return end

    ns.InitDB()
    ns.PageManager:Init()
    ns.Core:RegisterSlashCommands()

    ns.Debug:Info("Core", "VanillaActionPager v" .. (GetAddOnMetadata(addonName, "Version") or "?") .. " loaded")
    ns.Core:UnregisterEvent("ADDON_LOADED")
end)

-- Slash commands
function ns.Core:RegisterSlashCommands()
    SLASH_VANILLAACTIONPAGER1 = "/vap"
    SLASH_VANILLAACTIONPAGER2 = "/vanillaactionpager"

    SlashCmdList["VANILLAACTIONPAGER"] = function(msg)
        local cmd = strtrim(msg):lower()

        if cmd == "" or cmd == "help" then
            ns.Core:PrintHelp()
        elseif cmd == "toggle" then
            local enabled = not ns.IsEnabled()
            ns.SetEnabled(enabled)
            print("|cff00ccff[VanillaActionPager]|r " .. (enabled and "Enabled" or "Disabled"))
        elseif cmd == "config" or cmd == "settings" then
            ns.SettingsPanel:Toggle()
        elseif cmd == "status" then
            ns.Core:PrintStatus()
        elseif cmd == "debug" then
            ns.db.debug = not ns.db.debug
            print("|cff00ccff[VanillaActionPager]|r Debug " .. (ns.db.debug and "enabled" or "disabled"))
        elseif cmd == "log" then
            ns.Debug:PrintBuffer()
        elseif cmd:match("^set ") then
            ns.Core:HandleSet(cmd:sub(5))
        elseif cmd:match("^restore ") then
            local page = tonumber(cmd:sub(9))
            if page and page >= ns.MIN_PAGE and page <= ns.MAX_PAGE then
                ns.SetRestorePage(page)
                print("|cff00ccff[VanillaActionPager]|r Restore page set to " .. page)
            else
                print("|cff00ccff[VanillaActionPager]|r Invalid page (1-" .. ns.MAX_PAGE .. ")")
            end
        elseif cmd == "reset" then
            VanillaActionPagerDB = nil
            ns.InitDB()
            ns.PageManager:Init()
            print("|cff00ccff[VanillaActionPager]|r Settings reset to defaults")
        else
            print("|cff00ccff[VanillaActionPager]|r Unknown command: " .. cmd)
            ns.Core:PrintHelp()
        end
    end
end

function ns.Core:HandleSet(args)
    local modifier, pageStr = args:match("^(%S+)%s+(%S+)$")
    if not modifier then
        print("|cff00ccff[VanillaActionPager]|r Usage: /vap set <shift|ctrl|alt> <1-6|off>")
        return
    end

    modifier = modifier:upper()
    local valid = false
    for _, m in ipairs(ns.MODIFIERS) do
        if m == modifier then valid = true break end
    end

    if not valid then
        print("|cff00ccff[VanillaActionPager]|r Invalid modifier. Use: shift, ctrl, alt")
        return
    end

    local page
    if pageStr == "off" or pageStr == "0" then
        page = 0
    else
        page = tonumber(pageStr)
    end

    if not page or (page ~= 0 and (page < ns.MIN_PAGE or page > ns.MAX_PAGE)) then
        print("|cff00ccff[VanillaActionPager]|r Invalid page. Use 1-" .. ns.MAX_PAGE .. " or 'off'")
        return
    end

    ns.SetMapping(modifier, page)
    if page == 0 then
        print("|cff00ccff[VanillaActionPager]|r " .. modifier .. " paging disabled")
    else
        print("|cff00ccff[VanillaActionPager]|r " .. modifier .. " now pages to bar " .. page)
    end
end

function ns.Core:PrintHelp()
    local lines = {
        "|cff00ccff[VanillaActionPager]|r Commands:",
        "  /vap - Show this help",
        "  /vap toggle - Enable/disable the addon",
        "  /vap set <shift|ctrl|alt> <1-6|off> - Map modifier to bar page",
        "  /vap restore <1-6> - Set the default bar page to return to",
        "  /vap config - Open settings panel",
        "  /vap status - Show current mappings",
        "  /vap debug - Toggle debug output",
        "  /vap log - Print debug log buffer",
        "  /vap reset - Reset all settings to defaults",
    }
    for _, line in ipairs(lines) do
        print(line)
    end
end

function ns.Core:PrintStatus()
    print("|cff00ccff[VanillaActionPager]|r Status:")
    print("  Enabled: " .. (ns.IsEnabled() and "Yes" or "No"))
    print("  Restore page: " .. ns.GetRestorePage())
    for _, modifier in ipairs(ns.MODIFIERS) do
        local page = ns.GetMapping(modifier)
        local status = page > 0 and ("bar " .. page) or "off"
        print("  " .. modifier .. ": " .. status)
    end
end
