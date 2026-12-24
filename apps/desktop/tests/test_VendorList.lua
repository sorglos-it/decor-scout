-- housing-vendors / tests/test_VendorList.lua
-- A click checks again before it sends the player.
local _, ns = ...

local have = 800
C_CurrencyInfo = { GetCurrencyInfo = function() return { name = "Crystals", quantity = have, iconFileID = 1 } end }
sent, sentTo, stops = nil, nil, 0
ns.Waypoint.Go = function(v, decorID) sentTo, sent = v, decorID end
ns.Waypoint.Stop = function() stops = stops + 1 end
ns.Waypoint.GoToSpot = function(v) spotted = v end
local tracking = {}
C_ContentTracking = {
    IsTracking = function(kind, id)
        eq(kind, Enum.ContentTrackingType.Decor, "kind")
        return tracking[id] == true
    end,
}

local function vendor()
    return { name = "Jorid", zone = "Dornogal", items = {
        { decorID = 7, name = "Chair", needs = {}, costs = { { kind = "currency", id = 3316, amount = 750 } },
          factions = {}, achievements = {}, unchecked = {}, found = true },
    } }
end

test("a click checks the price again before it sends", function()
    local v = vendor()
    ns.Requirements.Evaluate(v)
    eq(v.buyable, 1, "buyable at the search")
    have = 50
    ns.VendorList.OnClick(v)
    eq(sent, nil, "not sent")
    eq(stops, 1, "the waypoint of an earlier click is taken away")
    ok(printed[1]:find("No waypoint. Not enough Crystals: 50 of 750", 1, true), "reason")
end)

test("a click sends to a decor that can be bought", function()
    local v = vendor()
    ns.VendorList.OnClick(v)
    eq(sent, 7, "sent")
    eq(sentTo, v, "to the clicked vendor")
    eq(stops, 0, "nothing taken away first")
end)

test("a click sends to the decor that can be bought, though another one there cannot", function()
    have = 100
    local v = vendor()
    v.items[2] = { decorID = 8, name = "Table", needs = {}, costs = { { kind = "currency", id = 3316, amount = 10 } },
                   factions = {}, achievements = {}, unchecked = {}, found = true }
    tracking[7] = true   -- the player tracks the one that cannot be bought
    ns.VendorList.OnClick(v)
    eq(stops, 0, "not refused")
    eq(sent, 8, "the decor that can be bought")
end)

local function table8()
    return { decorID = 8, name = "Table", needs = {}, costs = {}, factions = {}, achievements = {}, unchecked = {}, found = true }
end

test("a click sends once, to the first decor that can be bought", function()
    local calls = 0
    ns.Waypoint.Go = function(v, decorID) calls = calls + 1; sentTo, sent = v, decorID end
    local v = vendor()
    v.items[2] = table8()
    ns.VendorList.OnClick(v)
    eq(calls, 1, "sent once")
    eq(sent, 7, "the first one")
end)

test("a click prefers decor of the vendor the player tracks already: it takes no new tracking slot", function()
    local v = vendor()
    v.items[2] = table8()
    tracking[8] = true
    ns.VendorList.OnClick(v)
    eq(sent, 8, "the tracked one")
end)

test("a click names in chat what its row names", function()
    have = 5
    local v = vendor()
    table.insert(v.items, 1, { decorID = 8, name = "Table", needs = {}, costs = { { kind = "currency", id = 3316, amount = 10 } },
                               factions = {}, achievements = {}, unchecked = {}, found = true })
    ns.Requirements.EvaluateAll({ v })
    local row = v.reason
    eq(row, "Not enough Crystals: 5 of 750", "the row names the tooltip's first decor")
    ns.VendorList.OnClick(v)
    eq(printed[1], "|cff1786c5Housing Vendors:|r No waypoint. " .. row, "the chat names what the row names")
end)

test("a click names the reason as it stands at the click, not at the search", function()
    have = 5
    local v = vendor()
    ns.Requirements.EvaluateAll({ v })
    eq(v.reason, "Not enough Crystals: 5 of 750", "the reason at the search")
    have = 600
    ns.VendorList.OnClick(v)
    eq(printed[1], "|cff1786c5Housing Vendors:|r No waypoint. Not enough Crystals: 600 of 750", "the reason at the click")
end)

-- decor for which the game names another vendor than the list does: its tracking would lead there
local function moved(id)
    local item = table8()
    item.decorID, item.moved = id, true
    return item
end

test("a click goes through decor the game leads to this vendor for, not through decor it leads elsewhere for", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1), moved(2), table8() } }
    tracking[2] = true   -- tracked or not: the game would lead to the other vendor
    ns.VendorList.OnClick(v)
    eq(sent, 8, "sent")
    eq(spotted, nil, "the game knows the way")
end)

test("a click on a vendor the game leads elsewhere for goes to the add-on's own spot", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1), moved(2), table8() } }
    v.items[3].found = false   -- the only decor the game leads here for cannot be bought
    tracking[1] = true
    ns.VendorList.OnClick(v)
    eq(spotted, v, "to the clicked vendor")
    eq(sent, nil, "nothing tracked")
    eq(stops, 0, "not refused")
end)

test("among several decor the game leads here for, the first one or a tracked one is taken", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1), table8(), table8() } }
    v.items[3].decorID = 9
    ns.VendorList.OnClick(v)
    eq(sent, 8, "the first")
    tracking[9] = true
    ns.VendorList.OnClick(v)
    eq(sent, 9, "the tracked one")
end)
