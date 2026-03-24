local addonName, ns = ...

ns.Debug = {}

local LEVELS = { DEBUG = 1, INFO = 2, WARN = 3, ERROR = 4 }
local LEVEL_COLORS = {
    DEBUG = "ff888888",
    INFO  = "ffffffff",
    WARN  = "ffffcc00",
    ERROR = "ffff4444",
}

local MAX_ENTRIES = 500
local buffer = {}
local bufferIndex = 0

local CHAT_PREFIX = "|cff00ccff[VanillaActionPager]|r "

local function AddToBuffer(level, category, message)
    bufferIndex = bufferIndex + 1
    if bufferIndex > MAX_ENTRIES then
        bufferIndex = 1
    end
    buffer[bufferIndex] = {
        time = date("[%H:%M:%S]"),
        level = level,
        category = category,
        message = message,
    }
end

local function FormatEntry(entry)
    return string.format("%s %s/%s: %s", entry.time, entry.level, entry.category, entry.message)
end

local function Log(level, category, message)
    AddToBuffer(level, category, message)

    -- Always print WARN and ERROR to chat
    if LEVELS[level] >= LEVELS.WARN then
        local color = LEVEL_COLORS[level]
        print(CHAT_PREFIX .. string.format("|c%s%s|r", color, FormatEntry(buffer[bufferIndex])))
    elseif ns.db and ns.db.debug and LEVELS[level] >= LEVELS.DEBUG then
        print(CHAT_PREFIX .. FormatEntry(buffer[bufferIndex]))
    end
end

function ns.Debug:Log(category, message)
    Log("DEBUG", category, message)
end

function ns.Debug:Info(category, message)
    Log("INFO", category, message)
end

function ns.Debug:Warn(category, message)
    Log("WARN", category, message)
end

function ns.Debug:Error(category, message)
    Log("ERROR", category, message)
end

function ns.Debug:GetBuffer()
    return buffer
end

function ns.Debug:PrintBuffer()
    for i = 1, #buffer do
        print(CHAT_PREFIX .. FormatEntry(buffer[i]))
    end
end
