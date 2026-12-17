-- housing-vendors / tests/test_Scanner.lua
-- Missing decor found in the catalog and grouped by the vendor that sells it.
local _, ns = ...
local S = ns.Scanner
local VENDOR, QUEST = 1, 4

-- In this stub a catalog result is its own entry info.
C_HousingCatalog = { GetCatalogEntryInfo = function(entry) return entry end }
local untrackable, targets, sellers = {}, {}, {}
C_ContentTracking = {
    IsTrackable = function(kind, id)
        eq(kind, Enum.ContentTrackingType.Decor, "tracking type")
        return not untrackable[id]
    end,
    GetCurrentTrackingTarget = function(_, id)
        local target = targets[id]
        if target then return target[1], target[2] end
    end,
    GetVendorTrackingInfo = function(id) return sellers[id] end,
}

local SOURCE = "|cFFFFD200Vendor: |rJorid|n|cFFFFD200Zone: |rDornogal|n|cFFFFD200Cost: |r10|Hcurrency:3316|h|T1:0|t|h"

local function decor(id, owned)
    return { recordID = id, entryType = 1, name = "Decor " .. id, iconTexture = 100 + id,
             totalNumStored = owned or 0, remainingRedeemable = 0, totalNumPlaced = 0, sourceText = SOURCE }
end

local function atJorid(id, zone)
    targets[id] = { VENDOR, 900000 + id }
    sellers[900000 + id] = { creatureName = "Jorid", zoneName = zone or "Dornogal" }
end

local function newStats()
    return { entries = 0, missing = 0, atVendor = 0, other = 0, loading = 0, failed = 0,
             byTarget = 0, byDecor = 0, unconfirmed = 0 }
end

local function add(...)
    local groups, vendors, stats = {}, {}, newStats()
    for _, entry in ipairs({ ... }) do S.Add(entry, groups, vendors, stats) end
    return vendors, stats
end

test("the vendor the source text names is taken", function()
    sellers[1] = { creatureName = "Jorid" }
    sellers[2] = { creatureName = "Wrong Vendor" }
    local seller, how = S.Seller(1, 2, "Vendor: Jorid")
    eq(seller.creatureName, "Jorid", "by target")
    eq(how, "byTarget", "how")
    seller, how = S.Seller(1, 2, "Vendor: Wrong Vendor")
    eq(seller.creatureName, "Wrong Vendor", "by decor")
    eq(how, "byDecor", "how")
    seller, how = S.Seller(1, 2, "no names here")
    eq(seller.creatureName, "Jorid", "first answer")
    eq(how, "unconfirmed", "how")
    eq(S.Seller(nil, 3, "x"), nil, "no answer")
end)

test("owned decor is left out", function()
    atJorid(1)
    local vendors, stats = add(decor(1, 1))
    eq(#vendors, 0, "vendors")
    eq(stats.missing, 0, "missing")
end)

test("decor without a vendor is counted elsewhere", function()
    untrackable[2] = true
    targets[3] = { QUEST, 77 }
    local vendors, stats = add(decor(2), decor(3))
    eq(#vendors, 0, "vendors")
    eq(stats.other, 2, "elsewhere")
end)

test("decor whose source is still loading is counted", function()
    targets[5] = { VENDOR, 900005 }   -- vendor target, but no vendor data yet
    local vendors, stats = add(decor(4), decor(5))
    eq(#vendors, 0, "vendors")
    eq(stats.loading, 2, "loading")
end)

test("decor of one vendor is grouped; the same name in two zones is two vendors", function()
    atJorid(6)
    atJorid(7)
    atJorid(8, "Elsewhere")
    local vendors, stats = add(decor(6), decor(7), decor(8))
    eq(#vendors, 2, "vendors")
    eq(#vendors[1].items, 2, "decor at the first")
    eq(vendors[2].zone, "Elsewhere", "second zone")
    eq(stats.atVendor, 3, "at vendors")
    eq(stats.byTarget, 3, "lookups by target")
end)

test("each decor carries the price read from its source text", function()
    atJorid(9)
    local vendors = add(decor(9))
    local item = vendors[1].items[1]
    ok(item.found, "found")
    eq(item.costs[1].amount, 10, "amount")
    eq(item.icon, 109, "icon")
    eq(item.decorID, 9, "decor")
    ok(item.factions and item.achievements and item.unchecked, "every list of needs")
    eq(item.holiday, nil, "no holiday price, no holiday need")
end)

test("a holiday price gives the decor a holiday need", function()
    atJorid(10)
    local entry = decor(10)
    entry.sourceText = "|cFFFFD200Vendor: |rJorid|n|cFFFFD200Cost: |r5|Hitem:264162|h|T1:0|t|h"
    ok(add(entry)[1].items[1].holiday.ids[141], "Winter Veil")
end)

local function searcher(results, answers)
    C_HousingCatalog.GetAllFilterTagGroups = function() return { { groupID = 1 }, { groupID = 2 } } end
    C_HousingCatalog.CreateCatalogSearcher = function()
        -- every setter the scanner calls is accepted
        local s = setmetatable({}, { __index = function() return function() end end })
        function s:SetResultsUpdatedCallback(fn) self.callback = fn end
        function s:GetCatalogSearchResults() return results end
        function s:RunSearch() if answers then self.callback() end end
        return s
    end
end

test("a large catalog is walked across frames and reported once", function()
    local results = {}
    for id = 1, 250 do
        atJorid(id)
        results[id] = decor(id)
    end
    searcher(results, true)
    local progress, reports, found, counts = 0, 0
    S.Start(function() progress = progress + 1 end, function(v, s) reports, found, counts = reports + 1, v, s end)
    runTimers()
    eq(reports, 1, "reports")
    ok(progress >= 2, "progress shown")
    eq(#found, 1, "vendors")
    eq(#found[1].items, 250, "decor")
    eq(counts.entries, 250, "entries")
end)

test("no answer from the catalog ends the search empty", function()
    searcher({}, false)
    local reports, found = 0, "unset"
    S.Start(function() end, function(v) reports, found = reports + 1, v end)
    runTimers()
    eq(reports, 1, "reports")
    eq(found, nil, "vendors")
end)

test("a stopped search reports nothing", function()
    atJorid(1)
    searcher({ decor(1) }, true)
    local reports = 0
    S.Start(function() end, function() reports = reports + 1 end)
    S.Stop()
    runTimers()
    -- the first slice runs at once; what matters is that nothing waits to report later
    ok(reports <= 1, "at most the slice that already ran")
    eq(#timers, 0, "nothing waiting")
end)

test("one unreadable entry does not end the search", function()
    atJorid(1)
    local broken = setmetatable({}, { __index = function() error("broken entry") end })
    searcher({ decor(1), broken }, true)
    local counts
    S.Start(function() end, function(_, s) counts = s end)
    runTimers()
    eq(counts.failed, 1, "failed")
    eq(counts.atVendor, 1, "at vendors")
    ok(counts.error:find("broken entry", 1, true), "error kept")
end)
