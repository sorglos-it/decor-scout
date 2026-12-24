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
    GetCurrentTrackingTarget = function(kind, id)
        eq(kind, Enum.ContentTrackingType.Decor, "tracking type")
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
    local vendors, stats = add(decor(11))
    eq(#vendors, 0, "vendors")
    eq(stats.loading, 1, "loading")
end)

test("an answer with an empty name counts as none", function()
    sellers[5] = { creatureName = "" }
    eq(S.Seller(5, 3, "Vendor: Jorid"), nil, "from the target")
    eq(S.Seller(nil, 5, "Vendor: Jorid"), nil, "from the decor's own number")
    targets[12] = { VENDOR, 5 }
    local vendors, stats = add(decor(12))
    eq(#vendors, 0, "vendors")
    eq(stats.loading, 1, "still loading")
end)

test("a vendor the game gives no zone is listed without one, whichever number found it", function()
    targets[13] = { VENDOR, 900013 }
    sellers[900013] = { creatureName = "Jorid" }   -- zoneName is nilable
    targets[20] = { VENDOR, 900020 }
    sellers[900020] = { creatureName = "Somebody Else", zoneName = "Dornogal" }   -- the text does not name it
    sellers[20] = { creatureName = "Jorid" }   -- the decor's own number names the text's vendor
    local vendors, stats = add(decor(13), decor(20))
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
    local vendors, stats = add(decor(18), decor(19))
    eq(#vendors, 0, "not listed")
    eq(stats.other, 2, "elsewhere")
    eq(stats.unconfirmed, 0, "no answer taken")
end)

test("a class hall's decor is not sent to a vendor its text does not name: that one stands in another hall", function()
    atJorid(20)
    atJorid(21)
    atJorid(22)
    atJorid(23)
    sellers[900020].creatureName, sellers[900020].zoneName = "Kelsey Steelspark", "The Hall of Shadows"
    sellers[900021], sellers[900023] = sellers[900020], sellers[900020]
    ns.VendorNeeds[20], ns.VendorNeeds[21], ns.VendorNeeds[22] = { { "class", 7 } }, { { "quest", 5 } }, { { "class", 7 } }
    ns.VendorNeeds[23] = {}
    local vendors, stats = add(decor(20), decor(21), decor(22), decor(23))
    eq(#vendors, 2, "vendors")
    eq(vendors[1].items[1].decorID, 21, "one of no hall stays")
    eq(vendors[1].items[2].decorID, 23, "one whose vendor asks for nothing stays")
    eq(vendors[2].items[1].decorID, 22, "a vendor the text names stays")
    eq(stats.other, 1, "elsewhere")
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

test("owned decor is left out: stored, placed or still to redeem", function()
    atJorid(1)
    local placed, redeemable = decor(1), decor(1)
    placed.totalNumPlaced, redeemable.remainingRedeemable = 1, 1
    local vendors, stats = add(decor(1, 1), placed, redeemable)
    eq(#vendors, 0, "vendors")
    eq(stats.missing, 0, "missing")
end)

test("decor without a vendor is counted elsewhere", function()
    untrackable[2] = true
    targets[3] = { QUEST, 77 }
    local vendors, stats = add(decor(2), decor(3))
    eq(#vendors, 0, "vendors")
    eq(stats.other, 2, "elsewhere")
    eq(stats.missing, 2, "missing")
    eq(stats.loading, 0, "nothing loading")
end)

test("decor whose source is still loading is counted", function()
    targets[5] = { VENDOR, 900005 }   -- vendor target, but no vendor data yet
    local vendors, stats = add(decor(4), decor(5))
    eq(#vendors, 0, "vendors")
    eq(stats.loading, 2, "loading")
    eq(stats.missing, 2, "missing")
    eq(stats.other, 0, "not elsewhere too")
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

test("the vendor's zone picks its block when no line is the vendor's name", function()
    atJorid(12)
    local entry = decor(12)
    entry.sourceText = "|cFFFFD200Vendor: |rJorid the Wise|n|cFFFFD200Zone: |rDornogal|n|cFFFFD200Cost: |r10|Hcurrency:3316|h|T1:0|t|h"
        .. "|n|n|cFFFFD200Vendor: |rKara|n|cFFFFD200Zone: |rElsewhere|n|cFFFFD200Cost: |r20|Hcurrency:3316|h|T1:0|t|h"
    local item = add(entry)[1].items[1]
    ok(item.found, "price found")
    eq(item.costs[1].amount, 10, "the price in Dornogal")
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

test("the catalog is asked for every decor not collected yet, with every filter open, in every tag group", function()
    Enum.HouseEditorMode = { None = 0, BasicDecor = 1, ExpertDecor = 2, Layout = 3 }   -- as in 12.1.7
    searcher({}, true)
    S.Start(function() end, function() end)
    eq(made.set.SetUncollected, true, "not collected")
    eq(made.set.SetCollected, false, "collected")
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

-- A decor sold in both housing zones, as the texts write it: one part per zone.
local function part(vendor, zones, amount)
    local lines = "|cFFFFD200Vendor: |r" .. vendor
    for _, zone in ipairs(zones) do lines = lines .. "|n|cFFFFD200Zone: |r" .. zone end
    return lines .. "|n|cFFFFD200Cost: |r" .. amount .. "|Hcurrency:3363|h|T1:0|t|h"
end
local HORDE_PART = part("Gronthul", { "Razorwind Shores" }, 10)
local ALLIANCE_PART = part("Ren", { "Founder's Point" }, 20)

-- One missing decor with this text, for which the game names this vendor.
local function sold(id, text, vendor, zone)
    targets[id] = { VENDOR, 900000 + id }
    sellers[900000 + id] = { creatureName = vendor, zoneName = zone }
    local entry = decor(id)
    entry.sourceText = text
    return entry
end

local function playerIs(side)
    UnitFactionGroup = function(unit) if unit == "player" then return side, "the client's word" end end
end

test("a vendor in the other faction's housing zone gives way to the one in the player's own", function()
    local text = HORDE_PART .. "|n|n" .. ALLIANCE_PART
    local vendors, stats = add(sold(1, text, "Gronthul", "Razorwind Shores"), sold(2, text, "Ren", "Founder's Point"))
    eq(#vendors, 1, "Alliance: one vendor, whichever the game names")
    eq(vendors[1].name, "Ren", "Alliance: vendor")
    eq(vendors[1].zone, "Founder's Point", "Alliance: zone")
    eq(vendors[1].items[1].costs[1].amount, 20, "Alliance: that vendor's price")
    eq(vendors[1].items[1].moved, true, "the game would lead to the other one")
    eq(vendors[1].items[2].moved, false, "the game names this one itself")
    eq(stats.atVendor, 2, "at vendors")
    playerIs("Horde")
    vendors = add(sold(1, text, "Gronthul", "Razorwind Shores"), sold(2, text, "Ren", "Founder's Point"))
    eq(#vendors, 1, "Horde: one vendor")
    eq(vendors[1].name, "Gronthul", "Horde: vendor")
    eq(vendors[1].zone, "Razorwind Shores", "Horde: zone")
    eq(vendors[1].items[1].moved, false, "the game names this one itself")
    eq(vendors[1].items[2].moved, true, "the game would lead to the other one")
end)

test("decor only the other faction's housing zone sells counts as elsewhere", function()
    local vendors, stats = add(sold(1, HORDE_PART, "Gronthul", "Razorwind Shores"))
    eq(#vendors, 0, "not listed")
    eq(stats.other, 1, "elsewhere")
    eq(stats.byTarget, 0, "no answer taken")
end)

test("a vendor who stands in both housing zones is listed in the player's own", function()
    local vendors = add(sold(1, part("Brother Dovetail", { "Razorwind Shores", "Founder's Point" }, 5),
                             "Brother Dovetail", "Razorwind Shores"))
    eq(vendors[1].name, "Brother Dovetail", "vendor")
    eq(vendors[1].zone, "Founder's Point", "zone")
end)

test("every place of one faction alone is kept from the other", function()
    local SIDES = {
        Horde = { "Razorwind Shores", "Orgrimmar", "Warspear", "Zuldazar" },
        Alliance = { "Founder's Point", "Stormwind City", "Stormshield", "Boralus Harbor", "Tiragarde Sound", "Gates of Ironforge" },
    }
    for side in pairs(SIDES) do
        playerIs(side)
        for shoppers, zones in pairs(SIDES) do
            for _, zone in ipairs(zones) do
                local vendors = add(sold(1, part("Somebody", { zone }, 5), "Somebody", zone))
                eq(#vendors, shoppers == side and 1 or 0, side .. " player, " .. zone)
            end
        end
    end
end)

test("a player of neither faction yet gets no vendor of either", function()
    playerIs("Neutral")
    local text = HORDE_PART .. "|n|n" .. ALLIANCE_PART
    eq(#add(sold(1, text, "Gronthul", "Razorwind Shores"), sold(2, text, "Ren", "Founder's Point")), 0, "vendors")
end)

test("a vendor the text does not name gives way to the one it names in the player's own place", function()
    local text = HORDE_PART .. "|n|n" .. ALLIANCE_PART
    local vendors, stats = add(sold(1, text, "T.J. Jinglepocket", "Gates of Ironforge"), sold(2, text, "Test Vendor", ""))
    eq(#vendors, 1, "vendors")
    eq(vendors[1].name, "Ren", "vendor")
    ok(vendors[1].items[1].found, "with a price")
    eq(vendors[1].items[1].moved, true, "the game would lead to the other one")
    eq(stats.unconfirmed, 2, "unconfirmed")
end)

test("a vendor the text does not name stays when the text names none in the player's own place", function()
    local vendors = add(sold(1, HORDE_PART, "Somebody Else", "Dornogal"))
    eq(vendors[1].name, "Somebody Else", "vendor")
    eq(vendors[1].zone, "Dornogal", "zone")
    eq(vendors[1].items[1].moved, false, "the game's own")
end)

test("a vendor the text does not name stays when the text names its zone, in any letter case", function()
    -- as with The Last Architect, or a name the client spells unlike the text
    local vendors = add(sold(1, part("Jorid", { "Haut-Roc" }, 5) .. "|n|n" .. ALLIANCE_PART, "Jorit", "Haut-Roc"),
                        sold(2, part("Jorid", { "HAUT-ROC" }, 5) .. "|n|n" .. ALLIANCE_PART, "Jorit", "Haut-Roc"))
    eq(#vendors, 1, "vendors")
    eq(vendors[1].name, "Jorit", "vendor")
    eq(vendors[1].items[1].moved, false, "the game's own")
    eq(vendors[1].items[1].costs[1].amount, 5, "the price at its zone")
end)

test("a vendor both factions can reach stays, though the text also names one in the player's own place", function()
    local vendors = add(sold(1, SOURCE .. "|n|n" .. ALLIANCE_PART, "Jorid", "Dornogal"))
    eq(vendors[1].name, "Jorid", "vendor")
    eq(vendors[1].items[1].moved, false, "the game's own")
end)

test("a place the client does not know, or writes in another letter case, breaks nothing", function()
    areas = { [16105] = "Cap Fondateur", [15524] = "Rivages de Tranchevent" }
    local text = part("Gronthul", { "rivages de Tranchevent" }, 10) .. "|n|n" .. part("Ren", { "cap Fondateur" }, 20)
    local vendors = add(sold(1, text, "Gronthul", "Rivages de Tranchevent"), sold(2, text, "Ren", "Cap Fondateur"))
    eq(#vendors, 1, "vendors")
    eq(vendors[1].zone, "Cap Fondateur", "as the game writes it")
end)

test("a vendor whose name is written in two ways is one row", function()
    -- as in French: a moved decor brings the name its text writes, the other one the game's
    local vendors = add(sold(1, part("Botaniste Boh'an", { "Founder's Point" }, 10), "Botaniste Boh'an", "Founder's Point"),
                        sold(2, HORDE_PART .. "|n|n" .. part("botaniste Boh\226\128\153an", { "Founder's Point" }, 20),
                             "Gronthul", "Razorwind Shores"))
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
