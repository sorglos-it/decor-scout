-- housing-vendors / tests/test_VendorList.lua
-- A click checks again before it sends the player.
local _, ns = ...

local have = 800
C_CurrencyInfo = { GetCurrencyInfo = function() return { name = "Crystals", quantity = have, iconFileID = 1 } end }
sent, stops = nil, 0
ns.Waypoint.Go = function(_, decorID) sent = decorID end
ns.Waypoint.Stop = function() stops = stops + 1 end

local function vendor()
    return { name = "Jorid", zone = "Dornogal", items = {
        { decorID = 7, name = "Chair", costs = { { kind = "currency", id = 3316, amount = 750 } },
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
    ns.VendorList.OnClick(vendor())
    eq(sent, 7, "sent")
    eq(stops, 0, "nothing taken away first")
end)

test("a click sends to the decor that can be bought, though another one there cannot", function()
    have = 100
    local v = vendor()
    v.items[2] = { decorID = 8, name = "Table", costs = { { kind = "currency", id = 3316, amount = 10 } },
                   factions = {}, achievements = {}, unchecked = {}, found = true }
    ns.VendorList.OnClick(v)
    eq(stops, 0, "not refused")
    eq(sent, 8, "the decor that can be bought")
end)
