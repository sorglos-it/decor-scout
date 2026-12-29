-- ============================================================
-- decor-scout / Core.lua
-- Slash command and searching: when the window opens, on "Search again",
-- and by itself while vendor data still arrives.
-- ============================================================
local _, ns = ...
local L = ns.L

local RETRY = 2     -- seconds before searching again while vendor data still arrives
local RESCANS = 3   -- such searches after each opening or "Search again"

local vendors, stats      -- result of the last finished search
local timer               -- the next search while vendor data still arrives, or the second look at a finished one
local rescans = 0

function ns.Print(text)
    -- the colon as the client's language writes it: French puts a space before it
    print("|cff1786c5" .. L.TITLE .. (HEADER_COLON or ":") .. "|r " .. text)
end

local function statusLine()
    local text = stats.loading > 0
        and L.STATUS_LOADING:format(#vendors, stats.atVendor, stats.loading)
        or L.STATUS:format(#vendors, stats.atVendor)
    if stats.failed > 0 then
        text = text .. " " .. L.READ_ERRORS:format(stats.failed)
    elseif stats.complete > 0 then   -- not beside entries that could not be read: one may be missing at these vendors
        text = text .. " " .. L.STATUS_COMPLETE:format(stats.complete)
    end
    return text
end

local function showList()
    ns.Requirements.EvaluateAll(vendors)
    ns.VendorList.SetVendors(vendors, L.EMPTY)
    ns.VendorList.SetStatus(statusLine())
end

local function search()
    if timer then timer:Cancel() end
    timer = nil
    if not ns.Scanner.IsAvailable() then
        ns.VendorList.SetStatus(L.NOT_AVAILABLE)
        return
    end
    ns.VendorList.SetStatus(L.SEARCHING:format(0))
    C_Calendar.OpenCalendar()   -- holiday vendors are checked against the calendar, which loads on request
    ns.Scanner.Start(function(done, total)
        ns.VendorList.SetStatus(L.SEARCHING:format(math.floor(done * 100 / total)))
    end, function(found, counts)
        if not found then
            ns.VendorList.SetStatus(L.NO_ANSWER)
            return
        end
        vendors, stats = found, counts
        showList()
        -- shortcut: retries on a timer, not on the game's tracking events; if "still loading"
        -- outlasts the retries in game, wait for the event that reports the data instead
        local again = stats.loading > 0 and rescans < RESCANS
        if timer then timer:Cancel() end   -- one search can answer twice; keep one waiting search
        timer = C_Timer.NewTimer(RETRY, function()
            if not again then return showList() end   -- once more, with the quest names that have arrived since
            rescans = rescans + 1   -- a try counts when it runs: a search that answers twice is one try
            search()
        end)
    end)
end

-- opening the window and "Search again" both start over with all retries
function ns.Rescan()
    rescans = 0
    search()
end
ns.OnShow = ns.Rescan

function ns.OnHide()
    if timer then timer:Cancel() end
    timer = nil
    ns.Scanner.Stop()
end

local function debugLines()
    local s = stats or { entries = 0, missing = 0, atVendor = 0, other = 0, loading = 0, failed = 0 }
    local list, unread, unsure = vendors or {}, 0, 0
    for _, vendor in ipairs(list) do
        for _, item in ipairs(vendor.items) do
            if not item.found then unread = unread + 1 end
            for _, needs in ipairs({ item.needs, item.factions, item.achievements, { item.holiday } }) do
                for _, need in ipairs(needs) do
                    if need.state == "unknown" then unsure = unsure + 1 end
                end
            end
            unsure = unsure + #item.unchecked
        end
    end
    local tracking = ns.Scanner.IsAvailable() and C_ContentTracking.GetCollectableSourceTrackingEnabled()
    ns.Print(L.DEBUG:format(s.entries, s.missing, s.atVendor, s.other, s.loading, s.failed,
        #list, unread, unsure, tracking and L.YES or L.NO, TomTom and L.YES or L.NO))
    ns.Print(L.DEBUG_LOOKUP:format(s.byTarget or 0, s.byDecor or 0, s.unconfirmed or 0))
    if s.error then ns.Print(L.DEBUG_ERROR:format(s.error)) end
end

SLASH_DECORSCOUT1 = "/decorscout"
SlashCmdList.DECORSCOUT = function(input)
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
function DecorScout_OnCompartmentClick()
    ns.VendorList.Toggle()
end

-- The add-on's first command. It goes where the game puts what it reads from SlashCmdList, so another add-on
-- with "/hv" replaces it there. Last in the file: should a patch remove that table, only this line fails.
hash_SlashCmdList["/HV"] = SlashCmdList.DECORSCOUT
