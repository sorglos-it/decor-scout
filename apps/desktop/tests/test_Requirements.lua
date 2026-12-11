-- housing-vendors / tests/test_Requirements.lua
-- Can the player buy it: currencies and items counted, reputation compared, gold ignored.
local _, ns = ...
local R = ns.Requirements

local currencies = {
    [3316] = { name = "Crystals", quantity = 900, iconFileID = 11 },
    [3100] = { name = "Tokens", quantity = 300, iconFileID = 12 },
}
C_CurrencyInfo = { GetCurrencyInfo = function(id) return currencies[id] end }

requested = nil
C_Item = {
    GetItemCount = function(id, bank, uses, reagents, account)
        ok(bank and not uses and reagents and account, "counts bags and every bank")
        return id == 169610 and 4 or 0
    end,
    GetItemNameByID = function(id) return id == 169610 and "Spare Part" or nil end,
    GetItemIconByID = function() return 13 end,
    RequestLoadItemDataByID = function(id) requested = id end,
}

FACTION_ALLIANCE, FACTION_HORDE = "Alliance", "Horde"
UnitFactionGroup = function() return "Alliance", "Alliance" end
FACTION_STANDING_LABEL5, FACTION_STANDING_LABEL6, FACTION_STANDING_LABEL7 = "Friendly", "Honored", "Revered"

local factions = {
    [1000] = { factionID = 1000, name = "Only A Header", isHeader = true },
    [2510] = { factionID = 2510, name = "Valdrakken Accord", reaction = 7 },
    [2590] = { factionID = 2590, name = "Council of Dornogal", reaction = 5 },
    [2640] = { factionID = 2640, name = "Brann", reaction = 4 },
}
C_Reputation = { GetFactionDataByID = function(id) return factions[id] end }
C_MajorFactions = {
    GetMajorFactionData = function(id) return id == 2590 and { factionID = id } or nil end,
    GetCurrentRenownLevel = function() return 7 end,
}
C_GossipInfo = {
    GetFriendshipReputation = function(id)
        if id == 2640 then return { friendshipFactionID = 2640, reaction = "Buddy" } end
        return { friendshipFactionID = 0 }
    end,
    GetFriendshipReputationRanks = function() return { currentLevel = 3, maxLevel = 8 } end,
}

local function item(name, costs, needs, found)
    return { decorID = 1, name = name, costs = costs or {}, factions = needs or {}, found = found ~= false }
end
local function vendor(name, items) return { name = name, zone = "Dornogal", items = items } end
local function crystals(amount) return { kind = "currency", id = 3316, amount = amount } end
local function tokens(amount) return { kind = "currency", id = 3100, amount = amount } end
local function need(name, standing) return { name = name, standing = standing } end

test("currencies and items are counted", function()
    eq(R.Have(crystals(1)), 900, "currency")
    eq(R.Have({ kind = "item", id = 169610, amount = 1 }), 4, "item")
    eq(R.Have({ kind = "currency", id = 1, amount = 1 }), 0, "unknown currency")
end)

test("enough of every currency leaves the decor buyable", function()
    local v = vendor("V", { item("Chair", { crystals(750) }) })
    R.Evaluate(v)
    eq(v.buyable, 1, "buyable")
    eq(v.items[1].reason, nil, "reason")
    eq(v.items[1].costs[1].have, 900, "have")
end)

test("too little of a currency blocks with a reason", function()
    local v = vendor("V", { item("Chair", { tokens(750) }) })
    R.Evaluate(v)
    eq(v.buyable, 0, "buyable")
    eq(v.items[1].reason, "Not enough Tokens: 300 of 750", "reason")
    eq(v.reason, v.items[1].reason, "vendor reason")
end)

test("too few items block", function()
    local v = vendor("V", { item("Chair", { { kind = "item", id = 169610, amount = 5 } }) })
    R.Evaluate(v)
    eq(v.items[1].reason, "Not enough Spare Part: 4 of 5", "reason")
end)

test("a decor sold for gold only is never blocked", function()
    local v = vendor("V", { item("Chair") })
    R.Evaluate(v)
    eq(v.buyable, 1, "buyable")
end)

test("renown below the need blocks, at the need passes", function()
    local state, current = R.Faction(need("Council of Dornogal", "Renown 10"))
    eq(state, "low", "renown 10")
    eq(current, "Renown 7", "current")
    eq((R.Faction(need("Council of Dornogal", "Renown 7"))), "ok", "renown 7")
    eq((R.Faction(need("Council of Dornogal", "名望7"))), "ok", "number in another language")
    local v = vendor("V", { item("Chair", nil, { need("Council of Dornogal", "Renown 10") }) })
    R.Evaluate(v)
    eq(v.items[1].reason, "Needs Council of Dornogal: Renown 10", "reason")
end)

test("a standing name is compared with the player's standing", function()
    eq((R.Faction(need("Valdrakken Accord", "Honored"))), "ok", "revered meets honored")
    eq((R.Faction(need("Council of Dornogal", "Honored"))), "low", "friendly misses honored")
end)

test("the other side's vendor is blocked", function()
    eq((R.Faction(need("Alliance", "Friendly"))), "ok", "own side")
    eq((R.Faction(need("Horde", "Friendly"))), "low", "other side")
end)

test("a need that cannot be checked blocks and says so", function()
    eq((R.Faction(need("Nobody Knows", "Honored"))), "unknown", "unknown faction")
    eq((R.Faction(need("Only A Header", "Honored"))), "unknown", "header without reputation")
    local v = vendor("V", { item("Chair", nil, { need("Nobody Knows", "Honored") }) })
    R.Evaluate(v)
    eq(v.buyable, 0, "buyable")
    eq(v.reason, "Needs Nobody Knows: Honored (cannot be checked)", "reason")
end)

test("friendship ranks: the same name passes, another is unknown", function()
    eq((R.Faction(need("Brann", "Buddy"))), "ok", "same rank")
    eq((R.Faction(need("Brann", "Best Friend"))), "unknown", "other rank")
    eq((R.Faction(need("Brann", "Rank 3"))), "ok", "rank number reached")
    eq((R.Faction(need("Brann", "Rank 4"))), "low", "rank number missed")
end)

test("at the top friendship rank every rank need is met", function()
    C_GossipInfo.GetFriendshipReputationRanks = function() return { currentLevel = 8, maxLevel = 8 } end
    eq((R.Faction(need("Brann", "Best Friend"))), "ok", "named rank")
    eq((R.Faction(need("Brann", "Friendly"))), "ok", "standing name")
end)

test("a price that could not be read blocks", function()
    local v = vendor("V", { item("Chair", nil, nil, false) })
    R.Evaluate(v)
    eq(v.buyable, 0, "buyable")
    eq(v.reason, "Price could not be read.", "reason")
end)

test("the list starts with the vendors that have the most to buy", function()
    local a = vendor("A", { item("Blocked", { tokens(750) }) })
    local b = vendor("B", { item("One", { crystals(1) }), item("Two") })
    local c = vendor("C", { item("Z Blocked", { tokens(750) }), item("Y Buyable") })
    local list = { a, c, b }
    R.EvaluateAll(list)
    eq(list[1].name, "B", "first")
    eq(list[2].name, "C", "second")
    eq(list[3].name, "A", "third")
    eq(c.items[1].name, "Y Buyable", "buyable decor first")
end)

test("the name of an item not yet cached is requested", function()
    eq((R.CostInfo({ kind = "item", id = 5, amount = 1 })), "Item 5", "placeholder")
    eq(requested, 5, "requested")
    eq((R.CostInfo(crystals(1))), "Crystals", "currency name")
end)
