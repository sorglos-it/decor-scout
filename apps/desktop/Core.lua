-- ============================================================
-- housing-vendors / Core.lua
-- Slash command and events: searches while the window is open and
-- keeps the list current when decor, currencies or reputation change.
-- ============================================================
local _, ns = ...
local L = ns.L

local QUIET = 1     -- seconds without a new event before a burst is acted on
local RESCANS = 3   -- automatic searches per opening while vendor data still arrives

-- What an event asks for. A waiting action of higher rank covers a lower one.
local ACTIONS = {
    HOUSING_STORAGE_UPDATED            = "search",   -- what is owned changed
    HOUSING_STORAGE_ENTRY_UPDATED      = "search",
    HOUSE_DECOR_ADDED_TO_CHEST         = "search",
    TRACKING_TARGET_INFO_UPDATE        = "arrived",  -- vendor data that was missing came in
    TRACKABLE_INFO_UPDATE              = "arrived",
    CONTENT_TRACKING_UPDATE            = "arrived",
    CURRENCY_DISPLAY_UPDATE            = "check",    -- what can be afforded changed
    BAG_UPDATE_DELAYED                 = "check",
    UPDATE_FACTION                     = "check",
    MAJOR_FACTION_RENOWN_LEVEL_CHANGED = "check",
}
local RANK = { check = 1, arrived = 2, search = 3 }

local events = CreateFrame("Frame")
local vendors, stats      -- result of the last finished search
local pending, timer      -- the action waiting until a burst of events settles
local rescans = 0

function ns.Print(text)
    print("|cff1786c5" .. L.TITLE .. ":|r " .. text)
end

local function statusLine()
    local text = stats.loading > 0
        and L.STATUS_LOADING:format(#vendors, stats.atVendor, stats.loading)
        or L.STATUS:format(#vendors, stats.atVendor)
    if stats.failed > 0 then text = text .. " " .. L.READ_ERRORS:format(stats.failed) end
    return text
end

local function showList()
    ns.Requirements.EvaluateAll(vendors)
    local tracking = C_ContentTracking.GetCollectableSourceTrackingEnabled()
    ns.VendorList.SetVendors(vendors, tracking and L.EMPTY or L.EMPTY_TRACKING)
    ns.VendorList.SetStatus(statusLine())
end

local function search()
    if not ns.Scanner.IsAvailable() then
        ns.VendorList.SetStatus(L.NOT_AVAILABLE)
        return
    end
    ns.VendorList.SetStatus(L.SEARCHING:format(0))
    ns.Scanner.Start(function(done, total)
        ns.VendorList.SetStatus(L.SEARCHING:format(math.floor(done * 100 / total)))
    end, function(found, counts)
        if not found then
            ns.VendorList.SetStatus(L.NO_ANSWER)
            return
        end
        vendors, stats = found, counts
        showList()
    end)
end

local function later(action)
    if pending and RANK[pending] > RANK[action] then return end
    pending = action
    if timer then timer:Cancel() end
    timer = C_Timer.NewTimer(QUIET, function()
        local run = pending
        pending, timer = nil, nil
        if run == "check" then
            if vendors then showList() end
            return
        end
        if run == "arrived" then rescans = rescans + 1 end
        search()
    end)
end

events:SetScript("OnEvent", function(_, event)
    local action = ACTIONS[event]
    if action == "arrived" and not (stats and stats.loading > 0 and rescans < RESCANS) then return end
    later(action)
end)

function ns.OnShow()
    for event in pairs(ACTIONS) do
        pcall(events.RegisterEvent, events, event)   -- an event a game version lacks is skipped
    end
    rescans = 0
    search()
end

function ns.OnHide()
    events:UnregisterAllEvents()
    if timer then timer:Cancel() end
    pending, timer = nil, nil
    ns.Scanner.Stop()
end

function ns.Rescan()
    rescans = 0
    search()
end

local function debugLines()
    local s = stats or { entries = 0, missing = 0, atVendor = 0, other = 0, loading = 0, failed = 0 }
    local list, unread, unsure = vendors or {}, 0, 0
    for _, vendor in ipairs(list) do
        for _, item in ipairs(vendor.items) do
            if not item.found then unread = unread + 1 end
            for _, need in ipairs(item.factions) do
                if need.state == "unknown" then unsure = unsure + 1 end
            end
        end
    end
    local tracking = ns.Scanner.IsAvailable() and C_ContentTracking.GetCollectableSourceTrackingEnabled()
    ns.Print(L.DEBUG:format(s.entries, s.missing, s.atVendor, s.other, s.loading, s.failed,
        #list, unread, unsure, tracking and L.YES or L.NO, TomTom and L.YES or L.NO))
    ns.Print(L.DEBUG_LOOKUP:format(s.byTarget or 0, s.byDecor or 0, s.unconfirmed or 0))
    if s.error then ns.Print(L.DEBUG_ERROR:format(s.error)) end
end

SLASH_HOUSINGVENDORS1 = "/hv"
SLASH_HOUSINGVENDORS2 = "/housingvendors"
SlashCmdList.HOUSINGVENDORS = function(input)
    local command = strtrim(input or ""):lower()
    if command == "" then
        ns.VendorList.Toggle()
    elseif command == "debug" then
        debugLines()
    else
        ns.Print(L.HELP)
    end
end

-- the add-on button next to the minimap (TOC: AddonCompartmentFunc)
function HousingVendors_OnCompartmentClick()
    ns.VendorList.Toggle()
end
