-- ============================================================
-- housing-vendors / tests/wow-stub.lua
-- Just enough of the game for the add-on to load, plus a tiny test
-- runner. Every test case starts from a fresh Lua state with this
-- file, the add-on files and its test file; each test file sets up
-- the game functions it needs itself.
-- ============================================================

-- runner -----------------------------------------------------
cases = {}
function test(name, fn) cases[#cases + 1] = { name = name, fn = fn } end

local function show(value)
    if type(value) == "string" then return string.format("%q", value) end
    return tostring(value)
end

function eq(actual, expected, what)
    if actual ~= expected then
        error((what or "value") .. ": expected " .. show(expected) .. ", got " .. show(actual), 2)
    end
end

function ok(condition, what)
    if not condition then error(what or "condition failed", 2) end
end

-- game -------------------------------------------------------
GetLocale = function() return "enUS" end
SlashCmdList = {}
hash_SlashCmdList = {}   -- the commands the game has read from SlashCmdList, in upper case
UISpecialFrames = {}
printed = {}
print = function(text) printed[#printed + 1] = text end
strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
InCombatLockdown = function() return false end
ACHIEVEMENT_FLAGS_ACCOUNT = 0x20000
bit = { band = function(a, b)   -- enough for a mask of one bit, as the add-on uses it
    return math.floor(a / b) % 2 == 1 and b or 0
end }
---As the game's own function in an English client: a comma between thousands.
function BreakUpLargeNumbers(n)
    local text, count = tostring(n), 1
    while count > 0 do text, count = text:gsub("^(%d+)(%d%d%d)", "%1,%2") end
    return text
end
-- the game's words the source text labels contain (enUS)
LOOT_JOURNAL_LEGENDARIES_SOURCE_ACHIEVEMENT, LOOT_JOURNAL_LEGENDARIES_SOURCE_QUEST = "Achievement", "Quest"
CATEGORY, LANDING_PAGE_RENOWN_LABEL, BLIZZARD_STORE, FACTION = "Category", "Renown", "Shop", "Faction"
LFG_TYPE_ZONE = "Zone"

Enum = {
    HousingCatalogEntryType = { Decor = 1 },
    ContentTrackingType = { Appearance = 0, Mount = 1, Achievement = 2, Decor = 3 },
    ContentTrackingTargetType = { JournalEncounter = 0, Vendor = 1, Achievement = 2, Profession = 3, Quest = 4 },
    ContentTrackingResult = { Success = 0, DataPending = 1, Failure = 2 },
}

UnitSex = function(unit) return unit == "player" and 2 or nil end   -- the player's character: 2 male, 3 female
UnitFactionGroup = function(unit) if unit == "player" then return "Alliance", "Alliance" end end
UnitClass = function(unit) if unit == "player" then return "Monk", "MONK", 10 end end
UnitRace = function(unit) if unit == "player" then return "Human", "Human", 1 end end
local classes = { [8] = "Mage", [10] = "Monk" }
local races = { [1] = "Human", [3] = "Dwarf", [7] = "Gnome", [52] = "Dracthyr", [70] = "Dracthyr" }
C_CreatureInfo = {
    GetClassInfo = function(id) return classes[id] and { className = classes[id], classID = id } end,
    GetRaceInfo = function(id) return races[id] and { raceName = races[id], raceID = id } end,
}
-- quests by id: name, once the game has it; here = done by this character, account = the game's answer for the account
quests, questsAsked = {}, {}
C_QuestLog = {
    GetTitleForQuestID = function(id) return quests[id] and quests[id].name end,
    RequestLoadQuestByID = function(id) questsAsked[#questsAsked + 1] = id end,
    IsQuestFlaggedCompleted = function(id) return quests[id] ~= nil and quests[id].here == true end,
    IsQuestFlaggedCompletedOnAccount = function(id) return quests[id] ~= nil and quests[id].account == true end,
}
C_Garrison = { GetBuildingInfo = function(id) if id == 111 then return 111, "Trading Post" end end }
-- places by area id (enUS names, 12.1.7)
areas = { [15524] = "Razorwind Shores", [16105] = "Founder's Point", [1637] = "Orgrimmar", [1519] = "Stormwind City",
          [7333] = "Warspear", [7332] = "Stormshield", [8499] = "Zuldazar", [8717] = "Boralus Harbor",
          [8567] = "Tiragarde Sound", [809] = "Gates of Ironforge" }
C_Map = { GetAreaInfo = function(id) return areas[id] end }

-- The calendar lists `calendarDay` for today, 17 Dec 2026 at noon; nothing listed = not loaded yet.
calendarDay, calendarOpened = {}, 0
C_DateAndTime = {
    GetCurrentCalendarTime = function() return { year = 2026, month = 12, monthDay = 17, hour = 12, minute = 0 } end,
}
C_Calendar = {
    OpenCalendar = function() calendarOpened = calendarOpened + 1 end,
    GetMonthInfo = function() return { year = 2026, month = 12 } end,
    GetNumDayEvents = function() return #calendarDay end,
    GetDayEvent = function(_, _, index) return calendarDay[index] end,
}

-- The player's settings: the calendar shows holidays. A setting the game does not know answers nil.
cvars = { calendarShowHolidays = true }
C_CVar = { GetCVarBool = function(name) return cvars[name] end }

-- Timers wait until a test runs them, so a test controls time.
timers = {}
C_Timer = {
    After = function(seconds, fn) timers[#timers + 1] = { seconds = seconds, fn = fn } end,
    NewTimer = function(seconds, fn)
        local timer = { seconds = seconds, fn = fn }
        function timer:Cancel() self.cancelled = true end
        timers[#timers + 1] = timer
        return timer
    end,
}

---Runs every waiting timer, also those queued meanwhile; returns how many ran.
function runTimers()
    local ran = 0
    while #timers > 0 do
        local timer = table.remove(timers, 1)
        if not timer.cancelled then
            timer.fn()
            ran = ran + 1
            if ran > 100000 then error("timers never settle", 2) end
        end
    end
    return ran
end

frames = {}
local FRAME_TYPES = { Frame = true, Button = true, EventFrame = true }   -- the kinds the add-on makes
function CreateFrame(kind)
    -- the game stops with an error on a frame type it does not know
    if not FRAME_TYPES[kind] then error("CreateFrame: unknown frame type " .. tostring(kind), 2) end
    local frame = { scripts = {}, events = {} }
    function frame:SetScript(name, fn) self.scripts[name] = fn end
    function frame:RegisterEvent(event) self.events[event] = true end
    function frame:UnregisterEvent(event) self.events[event] = nil end
    function frame:UnregisterAllEvents() self.events = {} end
    frames[#frames + 1] = frame
    return frame
end

---Sends a game event to every frame that registered it.
function fire(event, ...)
    for _, frame in ipairs(frames) do
        if frame.events[event] and frame.scripts.OnEvent then frame.scripts.OnEvent(frame, event, ...) end
    end
end
