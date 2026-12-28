-- housing-vendors / tests/test_VendorList.lua
-- A click leads to the vendor, and says what blocks when nothing there can be bought.
local _, ns = ...

local have = 800
C_CurrencyInfo = { GetCurrencyInfo = function() return { name = "Crystals", quantity = have, iconFileID = 1 } end }
ns.Waypoint.Go = function(v, decorID) sentTo, sent = v, decorID end
ns.Waypoint.GoToSpot = function(v) spotted = v end
-- decor for which the game's tracking leads to another vendor who sells it too
local elsewhere = {}
ns.Scanner.LeadsTo = function(decorID, v)
    ok(v.items, "asked for the clicked vendor")
    return not elsewhere[decorID]
end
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

local function table8()
    return { decorID = 8, name = "Table", needs = {}, costs = {}, factions = {}, achievements = {}, unchecked = {}, found = true }
end

local PREFIX = "|cff1786c5Missing Decor Vendors:|r "

test("a click leads to a vendor where nothing can be bought too, and says what blocks", function()
    local v = vendor()
    ns.Requirements.Evaluate(v)
    eq(v.buyable, 1, "buyable at the search")
    have = 50
    ns.VendorList.OnClick(v)
    eq(sent, 7, "sent")
    eq(sentTo, v, "to the clicked vendor")
    eq(printed[1], PREFIX .. "Not enough Crystals: 50 of 750", "reason")
end)

test("a click leads to a vendor where something can be bought, and says nothing of its own", function()
    local v = vendor()
    ns.VendorList.OnClick(v)
    eq(sent, 7, "sent")
    eq(sentTo, v, "to the clicked vendor")
    eq(#printed, 0, "nothing blocks")
end)

test("a click goes through decor that can be bought before decor that cannot", function()
    have = 100
    local v = vendor()
    v.items[2] = table8()
    ns.Requirements.EvaluateAll({ v })
    ns.VendorList.OnClick(v)
    eq(sent, 8, "the decor that can be bought")
    eq(#printed, 0, "one of them can be bought")
end)

test("a click goes through decor the player tracks already, also when that cannot be bought", function()
    have = 100
    local v = vendor()
    v.items[2] = table8()
    ns.Requirements.EvaluateAll({ v })
    tracking[7] = true   -- the one that cannot be bought: the way is the same, and it takes no new tracking slot
    ns.VendorList.OnClick(v)
    eq(sent, 7, "the tracked one")
end)

test("a click sends once, to the first decor", function()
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
    eq(printed[1], PREFIX .. row, "the chat names what the row names")
end)

test("a click names the reason as it stands at the click, not at the search", function()
    have = 5
    local v = vendor()
    ns.Requirements.EvaluateAll({ v })
    eq(v.reason, "Not enough Crystals: 5 of 750", "the reason at the search")
    have = 600
    ns.VendorList.OnClick(v)
    eq(printed[1], PREFIX .. "Not enough Crystals: 600 of 750", "the reason at the click")
end)

local function moved(id)
    local item = table8()
    item.decorID, elsewhere[id] = id, true
    return item
end

test("a click goes through decor the game leads to this vendor for, not through decor it leads elsewhere for", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1), moved(2), table8() } }
    tracking[2] = true   -- tracked or not: the game would lead to the other vendor
    ns.VendorList.OnClick(v)
    eq(sent, 8, "sent")
    eq(spotted, nil, "the game knows the way")
end)

test("decor that cannot be bought shows the way too, where the rest would lead elsewhere", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1), moved(2), table8() } }
    v.items[3].found = false   -- the only decor the game leads here for cannot be bought
    ns.VendorList.OnClick(v)
    eq(sent, 8, "sent")
    eq(spotted, nil, "the game knows the way")
    eq(#printed, 0, "the other two can be bought")
end)

test("a click on a vendor the game leads elsewhere for goes to the add-on's own spot", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1), moved(2) } }
    tracking[1] = true
    ns.VendorList.OnClick(v)
    eq(spotted, v, "to the clicked vendor")
    eq(sent, nil, "nothing tracked")
    eq(#printed, 0, "both can be bought")
end)

test("a click goes to the add-on's own spot of a vendor where nothing can be bought, too", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1) } }
    v.items[1].found = false
    ns.VendorList.OnClick(v)
    eq(spotted, v, "to the clicked vendor")
    eq(sent, nil, "nothing tracked")
    eq(printed[1], PREFIX .. "Price could not be read.", "reason")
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
