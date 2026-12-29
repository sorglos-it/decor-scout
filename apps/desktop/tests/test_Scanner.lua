-- decor-scout / tests/test_Scanner.lua
-- Missing decor found in the catalog and grouped by the vendors that sell it.
local _, ns = ...
local S = ns.Scanner
local VENDOR, QUEST = 1, 4

-- In this stub a catalog result is its own entry info; byNumber holds what the catalog knows by decor number.
local byNumber = {}
C_HousingCatalog = {
    GetCatalogEntryInfo = function(entry) return entry end,
    GetCatalogEntryInfoByRecordID = function(kind, id)
        eq(kind, Enum.HousingCatalogEntryType.Decor, "kind")
        return byNumber[id]
    end,
}
local SHIPPED = ns.VendorSpots
ns.VendorSpots = {}   -- each test lists the vendors it needs
local untrackable, targets, sellers = {}, {}, {}
C_ContentTracking = {
    IsTrackable = function(kind, id)
        eq(kind, Enum.ContentTrackingType.Decor, "tracking type")
        return not untrackable[id]
    end,
    GetCurrentTrackingTarget = function(kind, id)
        eq(kind, Enum.ContentTrackingType.Decor, "tracking type")
        local target = targets[id]
        if target then return target[1], target[2] end
    end,
    GetVendorTrackingInfo = function(id) return sellers[id] end,
}

local COST = "|cFFFFD200Cost: |r10|Hcurrency:3316|h|T1:0|t|h"
local SOURCE = "|cFFFFD200Vendor: |rJorid|n|cFFFFD200Zone: |rDornogal|n" .. COST
local UNPLACED = "|cFFFFD200Vendor: |rJorid|n" .. COST   -- names no place, so the game's tracking has to

local function decor(id, owned)
    return { recordID = id, entryType = 1, name = "Decor " .. id, iconTexture = 100 + id,
             totalNumStored = owned or 0, remainingRedeemable = 0, totalNumPlaced = 0, sourceText = SOURCE }
end

local function unplaced(id)
    local entry = decor(id)
    entry.sourceText = UNPLACED
    return entry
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
    seller, how = S.Seller(1, 2, "Vendor: Wrong Vendor|nVendor: Jorid")
    eq(seller.creatureName, "Jorid", "both named: the target's answer")
    eq(how, "byTarget", "how")
    seller, how = S.Seller(1, 2, "no names here")
    eq(seller.creatureName, "Jorid", "first answer")
    eq(how, "unconfirmed", "how")
    eq(S.Seller(nil, 3, "x"), nil, "no answer")
    eq(S.Seller(3, 2, "no names here"), nil, "only the decor's own number answers, unconfirmed")
    sellers[4] = { creatureName = "Pascal-K1N6" }   -- a hyphen in the name, as 12.1.7's English texts write it
    seller, how = S.Seller(nil, 4, "|cFFFFD200Vendor: |rPascal-K1N6")
    eq(how, "byDecor", "a name with a hyphen is found as written")
end)

test("a vendor only the decor's own number names, and its text does not, is still loading", function()
    targets[11] = { VENDOR, 900011 }   -- the vendor data of the game's target has not arrived yet
    sellers[11] = { creatureName = "Arms Trader", zoneName = "Tanaris" }   -- another collectable has number 11 too
    local vendors, stats = add(unplaced(11))
    eq(#vendors, 0, "vendors")
    eq(stats.loading, 1, "loading")
end)

test("an answer with an empty name counts as none", function()
    sellers[5] = { creatureName = "" }
    eq(S.Seller(5, 3, "Vendor: Jorid"), nil, "from the target")
    eq(S.Seller(nil, 5, "Vendor: Jorid"), nil, "from the decor's own number")
    targets[12] = { VENDOR, 5 }
    local vendors, stats = add(unplaced(12))
    eq(#vendors, 0, "vendors")
    eq(stats.loading, 1, "still loading")
end)

test("a vendor the game gives no zone is listed without one, whichever number found it", function()
    targets[13] = { VENDOR, 900013 }
    sellers[900013] = { creatureName = "Jorid" }   -- zoneName is nilable
    targets[20] = { VENDOR, 900020 }
    sellers[900020] = { creatureName = "Somebody Else", zoneName = "Dornogal" }   -- the text does not name it
    sellers[20] = { creatureName = "Jorid" }   -- the decor's own number names the text's vendor
    local vendors, stats = add(unplaced(13), unplaced(20))
    eq(#vendors, 1, "vendors")
    eq(vendors[1].zone, "", "zone")
    eq(#vendors[1].items, 2, "both decor")
    eq(stats.byTarget, 1, "by the target")
    eq(stats.byDecor, 1, "by the decor's own number")
end)

test("an answer the text does not confirm and that has no zone counts as elsewhere: it has no place", function()
    targets[18] = { VENDOR, 900018 }
    sellers[900018] = { creatureName = "Decor Z. Tauren" }   -- 12.1.7: a test vendor at 0,0 in no zone
    targets[19] = { VENDOR, 900019 }
    sellers[900019] = { creatureName = "Decor Z. Tauren", zoneName = "" }
    local vendors, stats = add(unplaced(18), unplaced(19))
    eq(#vendors, 0, "not listed")
    eq(stats.other, 2, "elsewhere")
    eq(stats.unconfirmed, 0, "no answer taken")
    eq(stats.atVendor, 0, "at no vendor")
end)

test("a room in the catalog is no decor", function()
    atJorid(14)
    local room = decor(14)
    room.entryType = 2   -- Enum.HousingCatalogEntryType.Room
    local vendors, stats = add(room)
    eq(stats.missing, 0, "missing")
    eq(#vendors, 0, "vendors")
end)

test("the vendor lookups are counted by the way they answered", function()
    targets[15] = { VENDOR, 900015 }
    sellers[900015] = { creatureName = "Somebody Else", zoneName = "Dornogal" }
    sellers[15] = { creatureName = "Jorid", zoneName = "Dornogal" }   -- the decor's own number names Jorid, as its text does
    targets[16] = { VENDOR, 900016 }
    sellers[900016] = { creatureName = "Somebody Else", zoneName = "Dornogal" }   -- the text names no answer's vendor
    atJorid(17)
    local _, stats = add(decor(15), decor(16), decor(17))
    eq(stats.byTarget, 1, "by target")
    eq(stats.byDecor, 1, "by decor")
    eq(stats.unconfirmed, 1, "unconfirmed")
end)

test("owned decor is not missing, its vendor only names it: stored, placed or still to redeem", function()
    atJorid(1)
    ns.VendorNeeds[1] = { { "quest", 5 } }
    local placed, redeemable, pending, gift = decor(2), decor(3), unplaced(4), unplaced(5)
    placed.totalNumPlaced, redeemable.remainingRedeemable = 1, 1
    pending.totalNumStored, gift.totalNumStored, untrackable[5] = 1, 1, true   -- no vendor told yet, and none at all
    local vendors, stats = add(decor(1, 1), placed, redeemable, pending, gift)
    eq(#vendors, 1, "vendors")
    eq(#vendors[1].items, 0, "missing there")
    eq(table.concat(vendors[1].owned, ", "), "Decor 1, Decor 2, Decor 3", "owned there")
    eq(stats.missing, 0, "missing")
    eq(stats.atVendor, 0, "at vendors")
    eq(stats.byTarget, 0, "lookups")
    eq(stats.loading + stats.other, 0, "loading or elsewhere")
    eq(#questsAsked, 0, "nobody needs the name of a quest for decor the player has")
end)

test("decor without a vendor is counted elsewhere", function()
    untrackable[2] = true
    targets[3] = { QUEST, 77 }
    local vendors, stats = add(unplaced(2), unplaced(3))
    eq(#vendors, 0, "vendors")
    eq(stats.other, 2, "elsewhere")
    eq(stats.missing, 2, "missing")
    eq(stats.loading, 0, "nothing loading")
end)

test("decor whose source is still loading is counted", function()
    targets[5] = { VENDOR, 900005 }   -- vendor target, but no vendor data yet
    local vendors, stats = add(unplaced(4), unplaced(5))
    eq(#vendors, 0, "vendors")
    eq(stats.loading, 2, "loading")
    eq(stats.missing, 2, "missing")
    eq(stats.other, 0, "not elsewhere too")
end)

test("decor of one vendor is grouped; the same name in two zones is two vendors", function()
    atJorid(6)
    atJorid(7)
    atJorid(8)
    local elsewhere = decor(8)
    elsewhere.sourceText = SOURCE:gsub("Dornogal", "Elsewhere")
    local vendors, stats = add(decor(6), decor(7), elsewhere)
    eq(#vendors, 2, "vendors")
    eq(#vendors[1].items, 2, "decor at the first")
    eq(vendors[2].zone, "Elsewhere", "second zone")
    eq(stats.atVendor, 3, "at vendors")
    eq(stats.byTarget, 3, "lookups by target")
end)

test("each decor carries the price read from its source text", function()
    atJorid(9)
    local vendors, stats = add(decor(9))
    local item = vendors[1].items[1]
    eq(stats.missing, 1, "missing")
    eq(item.name, "Decor 9", "name, for the tooltip")
    ok(item.found, "found")
    eq(item.costs[1].amount, 10, "amount")
    eq(item.icon, 109, "icon")
    eq(item.decorID, 9, "decor")
    ok(item.factions and item.achievements and item.unchecked, "every list of needs")
    eq(item.holiday, nil, "no holiday price, no holiday need")
end)

test("the vendor's own needs stand in for the quest the text names, and the quest's name is asked for at once", function()
    atJorid(9)
    atJorid(10)
    ns.VendorNeeds[9] = { { "quest", 5 } }
    local known, unknown = decor(9), decor(10)
    known.sourceText = SOURCE .. "|n|n|cFFFFD200Quest: |rDecor Treasure Hunt"
    unknown.sourceText = known.sourceText
    local items = add(known, unknown)[1].items
    eq(items[1].needs[1][2], 5, "the vendor's quest")
    eq(#items[1].unchecked, 0, "the text's quest no longer counts")
    eq(questsAsked[1], 5, "its name is asked for")
    eq(#items[2].needs, 0, "a decor the list does not know")
    eq(items[2].unchecked[1], "Quest: Decor Treasure Hunt", "keeps the text's quest")
end)

test("a holiday price gives the decor a holiday need", function()
    atJorid(10)
    local entry = decor(10)
    entry.sourceText = "|cFFFFD200Vendor: |rJorid|n|cFFFFD200Cost: |r5|Hitem:264162|h|T1:0|t|h"
    ok(add(entry)[1].items[1].holiday.ids[141], "Winter Veil")
end)

-- the setters the game's searcher has (12.1.7); each keeps the value it was given
local SETTERS = { "SetAllowedIndoors", "SetAllowedOutdoors", "SetAutoUpdateOnParamChanges", "SetBaseVariantOnly",
    "SetCollected", "SetCustomizableOnly", "SetEditorModeContext", "SetFilterTagStatus", "SetFilteredCategoryID",
    "SetFilteredSubcategoryID", "SetFirstAcquisitionBonusOnly", "SetSearchText", "SetSortType", "SetStoredOnly",
    "SetUncollected" }
local made   -- the searcher the scanner made
-- answers: true = at once, "next frame" = on the next frame, false = never
local function searcher(results, answers)
    C_HousingCatalog.GetAllFilterTagGroups = function() return { { groupID = 1 }, { groupID = 2 } } end
    C_HousingCatalog.CreateCatalogSearcher = function()
        local s = { set = {}, groups = {}, searched = 0 }
        -- as the add-on expects of the game's searcher: while auto-update is not off, a change starts a search
        local function changed(self)
            if self.set.SetAutoUpdateOnParamChanges ~= false then self.searched = self.searched + 1 end
        end
        for _, name in ipairs(SETTERS) do
            s[name] = function(self, value) self.set[name] = value; changed(self) end
        end
        function s:SetAllInFilterTagGroup(group, on) self.groups[group] = on; changed(self) end
        function s:SetResultsUpdatedCallback(fn) self.callback = fn end
        function s:GetCatalogSearchResults() return results end
        function s:RunSearch()
            if answers == "next frame" then C_Timer.After(0, function() self.callback() end)
            elseif answers then self.callback() end
        end
        made = s
        return s
    end
end

test("the catalog is asked for every decor, collected or not, with every filter open, in every tag group", function()
    Enum.HouseEditorMode = { None = 0, BasicDecor = 1, ExpertDecor = 2, Layout = 3 }   -- as in 12.1.7
    searcher({}, true)
    S.Start(function() end, function() end)
    eq(made.set.SetUncollected, true, "not collected")
    eq(made.set.SetCollected, true, "collected")
    eq(made.set.SetStoredOnly, false, "not only stored")
    eq(made.set.SetCustomizableOnly, false, "not only dyeable")
    eq(made.set.SetFirstAcquisitionBonusOnly, false, "not only with a first-acquisition bonus")
    eq(made.set.SetAllowedIndoors, true, "indoors")
    eq(made.set.SetAllowedOutdoors, true, "outdoors")
    eq(made.set.SetBaseVariantOnly, true, "each decor once, not each of its variants")
    eq(made.set.SetEditorModeContext, Enum.HouseEditorMode.BasicDecor, "the decor editor's catalog")
    eq(made.set.SetAutoUpdateOnParamChanges, false, "searches only when asked")
    eq(made.searched, 0, "no setting started a search of its own")
    eq(made.groups[1], true, "tag group 1")
    eq(made.groups[2], true, "tag group 2")
end)

test("a large catalog is walked across frames and reported once", function()
    local results = {}
    for id = 1, 250 do
        atJorid(id)
        results[id] = decor(id)
    end
    searcher(results, true)
    local progress, reports, found, counts = {}, 0
    S.Start(function(done, total) progress[#progress + 1] = done .. "/" .. total end,
            function(v, s) reports, found, counts = reports + 1, v, s end)
    eq(timers[1].seconds, 0, "the next portion on the next frame")
    runTimers()
    eq(reports, 1, "reports")
    eq(table.concat(progress, " "), "100/250 200/250", "progress after each portion of 100")
    eq(#found, 1, "vendors")
    eq(#found[1].items, 250, "decor")
    eq(counts.entries, 250, "entries")
    eq(counts.missing, 250, "missing")
    eq(counts.atVendor, 250, "at vendors")
    eq(counts.byTarget, 250, "by target")
    eq(counts.other, 0, "elsewhere")
    eq(counts.loading, 0, "loading")
    eq(counts.failed, 0, "unreadable")
    eq(counts.complete, 0, "vendors where nothing is missing")
end)

test("a vendor gets a row only for missing decor; one where the player owns everything is only counted", function()
    byNumber[1] = decor(1)
    ns.VendorSpots = { { 2339, 50, 25, 14771, 1, 1 } }   -- Jorid's line, as nearly every vendor has one
    local several, atBen = decor(2, 1), decor(5, 1)
    several.sourceText = SOURCE:gsub("Jorid", "Ann") .. "|n|n" .. SOURCE
        .. "|n|n" .. SOURCE:gsub("Jorid", "Zed"):gsub("Dornogal", "Orgrimmar")   -- Zed serves the Horde only
    atBen.sourceText = SOURCE:gsub("Jorid", "Ben")
    searcher({ several, atBen, decor(4, 1), decor(1), decor(3, 1) }, true)
    local found, counts
    S.Start(function() end, function(v, s) found, counts = v, s end)
    eq(#found, 1, "vendors")
    eq(found[1].name, "Jorid", "the one who sells something missing")
    eq(#found[1].items, 1, "missing there")
    eq(table.concat(found[1].owned, ", "), "Decor 2, Decor 3, Decor 4", "owned there, by name")
    eq(counts.complete, 2, "vendors where nothing is missing: Ann and Ben")
    eq(counts.entries, 5, "entries")
    eq(counts.missing, 1, "missing")
end)

test("no answer from the catalog ends the search empty", function()
    searcher({}, false)
    local reports, found = 0, "unset"
    S.Start(function() end, function(v) reports, found = reports + 1, v end)
    eq(timers[1].seconds, 10, "the catalog may take 10 seconds")
    runTimers()
    eq(reports, 1, "reports")
    eq(found, nil, "vendors")
end)

test("a catalog answer that comes after the window closed is not walked", function()
    atJorid(1)
    searcher({ decor(1) }, false)
    local reports = 0
    S.Start(function() end, function() reports = reports + 1 end)
    S.Stop()
    made.callback()   -- the catalog answers late
    runTimers()
    eq(reports, 0, "reports")
end)

test("closing the window ends a walk across frames", function()
    local results = {}
    for id = 1, 250 do
        atJorid(id)
        results[id] = decor(id)
    end
    searcher(results, true)
    local reports = 0
    S.Start(function() end, function() reports = reports + 1 end)
    S.Stop()   -- the first slice has run
    runTimers()
    eq(reports, 0, "reports")
end)

test("unreadable entries do not end the search, and the first error is kept", function()
    atJorid(1)
    local broken = setmetatable({}, { __index = function() error("broken entry") end })
    local later = setmetatable({}, { __index = function() error("later entry") end })
    searcher({ decor(1), broken, later }, true)
    local counts
    S.Start(function() end, function(_, s) counts = s end)
    runTimers()
    eq(counts.failed, 2, "failed")
    eq(counts.atVendor, 1, "at vendors")
    ok(counts.error:find("broken entry", 1, true), "the first error kept: " .. counts.error)
end)

test("a catalog entry the game gives no info for is skipped", function()
    C_HousingCatalog.GetCatalogEntryInfo = function(entry) if entry ~= "gone" then return entry end end
    local vendors, stats = add("gone")
    eq(#vendors, 0, "vendors")
    eq(stats.missing, 0, "missing")
end)

test("housing counts as there only with the catalog searcher and decor tracking", function()
    C_HousingCatalog.CreateCatalogSearcher = function() end
    eq(S.IsAvailable(), true, "all there")
    C_HousingCatalog.CreateCatalogSearcher = nil
    eq(S.IsAvailable(), false, "no catalog searcher")
    C_HousingCatalog.CreateCatalogSearcher = function() end
    Enum.ContentTrackingType.Decor = nil
    eq(S.IsAvailable(), false, "no decor tracking")
    Enum.ContentTrackingType = nil
    eq(S.IsAvailable(), false, "no tracking types")
    Enum.ContentTrackingType = { Decor = 3 }
    C_ContentTracking = nil
    eq(S.IsAvailable(), false, "no collection tracking")
    C_ContentTracking, C_HousingCatalog = {}, nil
    eq(S.IsAvailable(), false, "no housing catalog")
end)

test("Search again during a walk across frames: only the newest search reports", function()
    local results = {}
    for id = 1, 150 do
        atJorid(id)
        results[id] = decor(id)
    end
    searcher(results, "next frame")
    local reports = {}
    S.Start(function() end, function() reports[#reports + 1] = "first" end)
    table.remove(timers, 1).fn()   -- the catalog answers; the walk does its first 100 entries
    S.Start(function() end, function() reports[#reports + 1] = "second" end)
    runTimers()
    eq(table.concat(reports, " "), "second", "reports")
end)

test("searching again reuses the catalog searcher, as Blizzard's own catalog does", function()
    searcher({}, true)
    local count, create = 0, C_HousingCatalog.CreateCatalogSearcher
    C_HousingCatalog.CreateCatalogSearcher = function() count = count + 1; return create() end
    S.Start(function() end, function() end)
    S.Stop()
    S.Start(function() end, function() end)
    eq(count, 1, "searchers made")
end)

-- A decor sold at several vendors, as the texts write it: one part per vendor.
local function part(vendor, zones, amount)
    local lines = "|cFFFFD200Vendor: |r" .. vendor
    for _, zone in ipairs(zones) do lines = lines .. "|n|cFFFFD200Zone: |r" .. zone end
    return lines .. "|n|cFFFFD200Cost: |r" .. amount .. "|Hcurrency:3363|h|T1:0|t|h"
end
local HORDE_PART = part("Gronthul", { "Razorwind Shores" }, 10)
local ALLIANCE_PART = part("Ren", { "Founder's Point" }, 20)
local NOBODY = "|cFFFFD200Promotion|r"

-- One missing decor with this text. The game's tracking names this vendor for it, or none.
local function sold(id, text, vendor, zone)
    untrackable[id] = vendor == nil
    targets[id] = { VENDOR, 900000 + id }
    sellers[900000 + id] = vendor and { creatureName = vendor, zoneName = zone }
    local entry = decor(id)
    entry.sourceText = text
    return entry
end

-- The rows of a list as one line: "name@zone:decor,decor name@zone:decor".
local function rows(vendors)
    local said = {}
    for _, vendor in ipairs(vendors) do
        local ids = {}
        for _, item in ipairs(vendor.items) do ids[#ids + 1] = item.decorID end
        said[#said + 1] = vendor.name .. "@" .. vendor.zone .. ":" .. table.concat(ids, ",")
    end
    return table.concat(said, " ")
end

local function playerIs(side)
    UnitFactionGroup = function(unit) if unit == "player" then return side, "the client's word" end end
end

test("decor stands at every vendor its text names, also when the game's tracking knows none", function()
    local text = SOURCE .. "|n|n" .. part("Kara", { "Elsewhere" }, 20)
    local vendors, stats = add(sold(1, text), sold(2, SOURCE))
    eq(rows(vendors), "Jorid@Dornogal:1,2 Kara@Elsewhere:1", "rows")
    eq(vendors[1].items[1].costs[1].amount, 10, "the first vendor's price")
    eq(vendors[2].items[1].costs[1].amount, 20, "the second one's")
    eq(stats.atVendor, 2, "each decor counts once")
    eq(stats.other + stats.loading, 0, "none elsewhere, none loading")
end)

test("a vendor its text names twice is one row with the decor once", function()
    local vendors = add(sold(1, SOURCE .. "|n|n" .. SOURCE))
    eq(rows(vendors), "Jorid@Dornogal:1")
end)

test("a vendor in several places is listed at the first one that serves the player", function()
    local both = part("Brother Dovetail", { "Razorwind Shores", "Founder's Point" }, 5)
    local many = part("Pawdo", { "Dornogal", "Stormwind City", "Orgrimmar" }, 5)
    eq(rows(add(sold(1, both), sold(2, many))), "Brother Dovetail@Founder's Point:1 Pawdo@Dornogal:2", "Alliance")
    playerIs("Horde")
    eq(rows(add(sold(1, both), sold(2, many))), "Brother Dovetail@Razorwind Shores:1 Pawdo@Dornogal:2", "Horde")
end)

test("each faction sees its own vendor of the housing zones, whichever the game's tracking names", function()
    local text = HORDE_PART .. "|n|n" .. ALLIANCE_PART
    local vendors, stats = add(sold(1, text, "Gronthul", "Razorwind Shores"), sold(2, text, "Ren", "Founder's Point"))
    eq(rows(vendors), "Ren@Founder's Point:1,2", "Alliance")
    eq(vendors[1].items[1].costs[1].amount, 20, "that vendor's price")
    eq(stats.atVendor, 2, "at vendors")
    playerIs("Horde")
    eq(rows((add(sold(1, text, "Gronthul", "Razorwind Shores"), sold(2, text, "Ren", "Founder's Point")))),
       "Gronthul@Razorwind Shores:1,2", "Horde")
end)

test("decor whose text names only the other faction's vendors counts as elsewhere, whatever the tracking says", function()
    local pending = sold(3, HORDE_PART)
    untrackable[3] = false
    local vendors, stats = add(sold(1, HORDE_PART, "Gronthul", "Razorwind Shores"),
                               sold(2, HORDE_PART, "Lillistrasza", "The Waking Shores"), pending)   -- a child who sells nothing
    eq(#vendors, 0, "not listed")
    eq(stats.other, 3, "elsewhere")
    eq(stats.loading, 0, "nothing to wait for")
    eq(stats.atVendor, 0, "at no vendor")
    eq(stats.byTarget, 0, "no answer taken")
end)

test("every place of one faction alone is kept from the other", function()
    local SIDES = {
        Horde = { "Razorwind Shores", "Orgrimmar", "Warspear", "Zuldazar" },
        Alliance = { "Founder's Point", "Stormwind City", "Stormshield", "Boralus Harbor", "Gates of Ironforge" },
    }
    for side in pairs(SIDES) do
        playerIs(side)
        for shoppers, zones in pairs(SIDES) do
            for _, zone in ipairs(zones) do
                eq(#add(sold(1, part("Somebody", { zone }, 5))), shoppers == side and 1 or 0, side .. " player, " .. zone)
                eq(#add(sold(1, NOBODY, "Somebody", zone)), shoppers == side and 1 or 0, "by the game: " .. side .. ", " .. zone)
            end
        end
        eq(#add(sold(1, part("Janey Forrest", { "Tiragarde Sound" }, 5))), 1, "both can buy there: " .. side)
    end
end)

test("a player of neither faction yet gets no vendor of either", function()
    playerIs("Neutral")
    eq(#add(sold(1, HORDE_PART .. "|n|n" .. ALLIANCE_PART, "Ren", "Founder's Point")), 0, "vendors")
end)

test("the game's tracking counts only where the text names no vendor", function()
    byNumber[1] = { sourceText = SOURCE }
    ns.VendorSpots = { { 2339, 50, 25, 14771, 1, 1, more = { 3 } } }
    local vendors, stats = add(sold(1, SOURCE, "Somebody Else", "Suramar"), sold(2, NOBODY, "Somebody Else", "Suramar"),
                               sold(3, NOBODY, "Somebody Else", "Suramar"))
    eq(rows(vendors), "Jorid@Dornogal:1,3 Somebody Else@Suramar:2,3", "beside the vendors of the add-on's list")
    eq(stats.unconfirmed, 3, "it is asked for every decor all the same, so its answer is there by the click")
end)

test("a decor of a vendor in its text is not loading, however long the game's tracking takes", function()
    targets[1], untrackable[1] = nil, nil
    local vendors, stats = add(decor(1))
    eq(rows(vendors), "Jorid@Dornogal:1")
    eq(stats.loading, 0, "loading")
end)

test("a vendor of the add-on's list carries its spot, found by the text of a decor", function()
    byNumber[7] = { sourceText = part("Kara", { "Elsewhere" }, 5) .. "|n|n" .. SOURCE }
    local spot = { 2339, 50, 25, 14771, 7, 2 }   -- the second vendor decor 7 names
    ns.VendorSpots = { { 84, 1, 1, 0, 8, 1 }, spot }   -- a decor the catalog does not know names nobody
    local vendors = add(sold(1, SOURCE), sold(2, part("Kara", { "Elsewhere" }, 5)))
    eq(vendors[1].spot, spot, "Jorid's")
    eq(vendors[2].spot, nil, "Kara has none")
end)

test("a line names its vendor by several decor, where texts write the name in several ways", function()
    byNumber[7] = { sourceText = part("Capitaine Lancy", { "Dornogal" }, 5) }
    byNumber[8] = { sourceText = part("Lancy", { "Dornogal" }, 5) }
    ns.VendorSpots = { { 84, 67.8, 73.1, 1519, 7, 1, 8, 1 } }
    local vendors = add(sold(1, part("capitaine Lancy", { "Dornogal" }, 5)), sold(2, part("Lancy", { "dornogal" }, 5)))
    eq(rows(vendors), "capitaine Lancy@Dornogal:1,2", "one row, as the first decor writes it")
    eq(vendors[1].spot, ns.VendorSpots[1], "spot")
end)

test("a line may serve one faction alone", function()
    byNumber[7] = { sourceText = SOURCE }
    ns.VendorSpots = { { 2339, 50, 25, 14771, 7, 1, side = "Horde" } }
    eq(#add(sold(1, SOURCE)), 0, "Alliance")
    eq(#add(sold(1, NOBODY, "Jorid", "Dornogal")), 0, "Alliance, by the game's tracking")
    playerIs("Horde")
    eq(#add(sold(1, SOURCE)), 1, "Horde")
end)

test("where a text names another vendor to each faction, each finds the way to its own", function()
    local solelo, lonalo = part("Solelo", { "Stormwind City" }, 5), part("Lonalo", { "Orgrimmar" }, 5)
    local alliance = { 84, 49, 80, 1519, 7, 1, side = "Alliance", more = { 2 } }
    local horde = { 85, 58, 50, 1637, 7, 1, side = "Horde", more = { 2 } }
    local results, found = {}, nil
    searcher(results, true)
    local function search(side, text, lines)
        playerIs(side)
        byNumber[7], ns.VendorSpots = { sourceText = text }, lines
        results[1], results[2] = sold(1, text), sold(2, NOBODY)
        S.Start(function() end, function(vendors) found = vendors end)
    end
    for _, lines in ipairs({ { alliance, horde }, { horde, alliance } }) do
        search("Horde", lonalo, lines)
        eq(rows(found), "Lonalo@Orgrimmar:1,2", "Horde")
        eq(found[1].spot, horde, "in Orgrimmar")
        search("Alliance", solelo, lines)
        eq(rows(found), "Solelo@Stormwind City:1,2", "Alliance")
        eq(found[1].spot, alliance, "in Stormwind City")
    end
end)

test("a vendor also stands with the decor the list gives it, though that decor's text does not name it", function()
    byNumber[7] = { sourceText = SOURCE }
    ns.VendorSpots = { { 2339, 50, 25, 14771, 7, 1, more = { 1, 2 } } }
    local vendors = add(sold(1, part("Kara", { "Elsewhere" }, 20)), sold(2, SOURCE), sold(3, NOBODY))
    eq(rows(vendors), "Kara@Elsewhere:1 Jorid@Dornogal:1,2", "beside the text's vendor, and once where the text names it")
    eq(vendors[2].spot, ns.VendorSpots[1], "spot")
    eq(vendors[2].items[1].costs[1].amount, 20, "the price the text gives")
end)

test("a vendor no text names is called as the language file says", function()
    playerIs("Horde")
    ns.L.VENDOR_277030, ns.L.VENDOR_1 = "Max Copperpinch", "Somebody"
    ns.VendorSpots = { { 85, 52.6, 77.7, 1637, npc = 277030, more = { 1 } }, { 87, 30, 60, 809, npc = 1, more = { 1 } } }
    local vendors = add(sold(1, part("Roz", { "Razorwind Shores" }, 20) .. "|n|n" .. part("Burlee", { "Founder's Point" }, 20)))
    eq(rows(vendors), "Roz@Razorwind Shores:1 Max Copperpinch@Orgrimmar:1")
    ok(vendors[2].items[1].found, "the price is the one all the text's vendors ask")
    playerIs("Alliance")
    eq(rows((add(sold(1, part("Burlee", { "Founder's Point" }, 20))))), "Burlee@Founder's Point:1 Somebody@Gates of Ironforge:1",
       "not where only the Horde shops")
end)

test("a vendor the text does not name asks what the text's vendor in the same place asks", function()
    byNumber[7] = { sourceText = SOURCE }
    ns.VendorSpots = { { 2339, 50, 25, 14771, 7, 1, more = { 1 } } }
    local vendors = add(sold(1, part("Kara", { "Elsewhere" }, 20) .. "|n|n" .. part("Lena", { "Dornogal" }, 30)))
    eq(vendors[3].name, "Jorid", "vendor")
    eq(vendors[3].items[1].costs[1].amount, 30, "Lena's price")
end)

test("each line of the shipped list says where the vendor stands, who it is and what it sells", function()
    for i, spot in ipairs(SHIPPED) do
        local map, x, y, area = unpack(spot)
        ok(map >= 0 and x >= 0 and x <= 100 and y >= 0 and y <= 100 and area >= 0, i .. ": place")
        ok(spot.npc and #spot == 4 and #spot.more > 0 or not spot.npc and #spot > 4 and #spot % 2 == 0, i .. ": vendor")
        ok(spot.side == nil or spot.side == "Horde" or spot.side == "Alliance" or i == 1, i .. ": side")   -- the first serves nobody
        for decorID in pairs(spot.free or {}) do ok(ns.VendorNeeds[decorID], i .. ": free of nothing, decor " .. decorID) end
    end
    ok(#SHIPPED > 250, "vendors in the list: " .. #SHIPPED)
end)

test("a vendor who sells a decor without what the others ask for it is free of that, and of the text's quest", function()
    byNumber[7] = { sourceText = SOURCE }
    ns.VendorNeeds[1], ns.VendorNeeds[2] = { { "quest", 5 } }, { { "quest", 6 } }
    ns.VendorSpots = { { 2339, 50, 25, 14771, 7, 1, free = { [1] = true } } }
    local quest = "|n|n|cFFFFD200Quest: |rFurniture Favor"
    local vendors = add(sold(1, SOURCE .. "|n|n" .. part("Kara", { "Elsewhere" }, 20) .. quest), sold(2, SOURCE))
    eq(#vendors[1].items[1].needs, 0, "Jorid asks for nothing")
    eq(#vendors[1].items[1].unchecked, 0, "nor does the text's quest count for him")
    eq(vendors[2].items[1].needs[1][2], 5, "Kara asks for the quest")
    eq(vendors[1].items[2].needs[1][2], 6, "Jorid's other decor is not free of its own")
end)

test("each search reads the list's vendors anew: the catalog may not know their decor at the first one", function()
    ns.VendorSpots = { { 2339, 50, 25, 14771, 7, 1 } }
    searcher({ sold(1, SOURCE) }, true)
    local found
    local function done(vendors) found = vendors end
    S.Start(function() end, done)
    eq(found[1].spot, nil, "not known yet")
    byNumber[7] = { sourceText = SOURCE }
    S.Start(function() end, done)
    eq(found[1].spot, ns.VendorSpots[1], "known now")
end)

test("a place the client does not know, or writes in another letter case, breaks nothing", function()
    areas = { [16105] = "Cap Fondateur", [15524] = "Rivages de Tranchevent" }
    ns.L.VENDOR_277030 = "Max"
    ns.VendorSpots = { { 85, 52.6, 77.7, 1637, npc = 277030, more = { 3 } } }
    local text = part("Gronthul", { "rivages de Tranchevent" }, 10) .. "|n|n" .. part("Ren", { "cap Fondateur" }, 20)
    eq(rows((add(sold(1, text), sold(2, NOBODY, "Ren", "Cap Fondateur"), sold(3, NOBODY)))),
       "Ren@Cap Fondateur:1,2 Max@:3", "as the game writes it, and nothing where it has no name")
end)

test("a vendor whose name is written in two ways is one row", function()
    local vendors = add(sold(1, part("Botaniste Boh'an", { "Founder's Point" }, 10)),
                        sold(2, part("botaniste Boh\226\128\153an", { "Founder's Point" }, 20)))
    eq(#vendors, 1, "vendors")
    eq(#vendors[1].items, 2, "decor")
    eq(vendors[1].items[2].costs[1].amount, 20, "each with its own text's price")
end)

test("an entry whose text cannot be read leaves no row without decor", function()
    atJorid(1)
    ns.SourceText.Offer = function() error("broken text") end
    searcher({ decor(1) }, true)
    local found, counts
    S.Start(function() end, function(vendors, stats) found, counts = vendors, stats end)
    runTimers()
    eq(counts.failed, 1, "counted as unreadable")
    eq(#found, 0, "no row: a click on it would have no decor and no reason")
end)

-- Whether the game's way for a decor ends at the vendor of a row.
local JORID = { name = "Jorid", zone = "Dornogal" }

test("the game leads to a vendor when its tracking names it, in that place", function()
    sold(1, SOURCE, "Jorid", "Dornogal")
    eq(S.LeadsTo(1, JORID), true, "the same one")
    sold(2, SOURCE, "Kara", "Dornogal")
    eq(S.LeadsTo(2, JORID), false, "another vendor")
    sold(3, SOURCE, "Jorid", "Elsewhere")
    eq(S.LeadsTo(3, JORID), false, "in another place")
    sold(4, SOURCE)
    eq(S.LeadsTo(4, JORID), false, "a decor it does not track")
    sold(5, SOURCE, "Jorid", "Dornogal")
    targets[5] = { QUEST, 77 }
    eq(S.LeadsTo(5, JORID), false, "a decor it leads to a quest for")
    targets[5] = nil
    eq(S.LeadsTo(5, JORID), false, "still loading")
    sold(7, SOURCE)
    untrackable[7], sellers[7] = nil, { creatureName = "Jorid", zoneName = "Dornogal" }
    eq(S.LeadsTo(7, JORID), true, "named under the decor's own number")
    sold(6, SOURCE, "jorid", "dornogal")
    eq(S.LeadsTo(6, JORID), true, "written in another way")
end)

test("a vendor's place is the game's own name for it where the list has the area", function()
    sold(1, SOURCE, "Toraan", "The Vindicaar")
    areas[8701] = "The Vindicaar"
    eq(S.LeadsTo(1, { name = "Toraan", zone = "Krokuun", spot = { 831, 50, 50, 8701 } }), true, "the text says Krokuun")
    eq(S.LeadsTo(1, { name = "Toraan", zone = "The Vindicaar", spot = { 830, 50, 50, 8574 } }), false, "another area")
    sold(2, SOURCE, "Ozorg")   -- the game gives this vendor no zone
    eq(S.LeadsTo(2, { name = "Ozorg", zone = "Broken Shore", spot = { 647, 44, 37, 0 } }), false,
       "no area: the game's own way ends elsewhere or nowhere")
    eq(S.LeadsTo(2, { name = "Ozorg", zone = "Broken Shore", spot = { 647, 44, 37, 7679 } }), true, "the client has no name for the area")
    eq(S.LeadsTo(2, { name = "Ozorg", zone = "" }), true, "a vendor only the game names, without a zone")
end)
