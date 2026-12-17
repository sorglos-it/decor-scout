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

local function item(name, costs, needs, found, achievements, unchecked)
    return { decorID = 1, name = name, costs = costs or {}, factions = needs or {}, found = found ~= false,
             achievements = achievements or {}, unchecked = unchecked or {} }
end
local function vendor(name, items) return { name = name, zone = "Dornogal", items = items } end
local function crystals(amount) return { kind = "currency", id = 3316, amount = amount } end
local function tokens(amount) return { kind = "currency", id = 3100, amount = amount } end
local function need(name, standing) return { name = name, standing = standing } end
local function deed(name, category) return { name = name, category = category } end

-- achievements: two categories share a title, one name stands twice, another in two categories
local titles = { "General", "Housing", "Housing" }
local inCategory = { { 10, 11 }, { 20, 21, 22, 23 }, { 30, 31 } }
local achievements = {
    [10] = { "Level 10", true }, [11] = { "Cook", false },
    [20] = { "Home Sweet Home", true }, [21] = { "Decorator", false }, [22] = { "Cook", true },
    [23] = { "Traque\194\160: la cime", true },
    [30] = { "Twin", true }, [31] = { "Twin", false },
}
categoryLists = 0
GetCategoryList = function() categoryLists = categoryLists + 1; return { 1, 2, 3 } end
GetCategoryInfo = function(id) return titles[id], -1, 0 end
GetCategoryNumAchievements = function(id, all)
    ok(all, "counts every achievement, also those the list hides")
    return #inCategory[id], 0, 0
end
GetAchievementInfo = function(a, b)
    local id = b and inCategory[a][b] or a
    return id, achievements[id][1], 10, achievements[id][2]
end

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

test("an achievement is found by its name in its category, in any case", function()
    eq(R.Achievement(deed("home sweet HOME", "Housing")), "ok", "done")
    eq(R.Achievement(deed("Decorator", "Housing")), "low", "not done")
end)

test("names and categories match by their letters and digits, whatever the dashes and spaces", function()
    eq(R.Achievement(deed("Traque \226\128\147 la cime", "Housing")), "ok", "a dash in the text, a colon in the list")
    eq(R.Achievement(deed("Cook", "HOUSING.")), "ok", "the category in another case, with a full stop")
end)

test("an achievement that cannot be found cannot be checked", function()
    eq(R.Achievement(deed("Nobody", "Housing")), "unknown", "no such name")
    eq(R.Achievement(deed("Nobody", nil)), "unknown", "no such name, no category")
end)

test("the category picks among names that stand in several categories", function()
    eq(R.Achievement(deed("Cook", "Housing")), "ok", "the one in its category")
    eq(R.Achievement(deed("Cook", "General")), "low", "the other one")
end)

test("a category named differently, or not at all, searches every category", function()
    eq(R.Achievement(deed("Decorator", "Nowhere")), "low", "unknown category")
    eq(R.Achievement(deed("Decorator", "General")), "low", "wrong category")
    eq(R.Achievement(deed("Decorator", nil)), "low", "no category")
    eq(R.Achievement(deed("Cook", "Nowhere")), "unknown", "two achievements, one done")
end)

test("a name that stands twice counts only when both agree", function()
    eq(R.Achievement(deed("Twin", "Housing")), "unknown", "one done, one not")
    achievements[31][2] = true
    eq(R.Achievement(deed("Twin", "Housing")), "ok", "both done")
    achievements[30][2], achievements[31][2] = false, false
    eq(R.Achievement(deed("Twin", "Housing")), "low", "neither done")
end)

test("the achievement list is read once, whether an achievement is done every time", function()
    eq(R.Achievement(deed("Decorator", "Housing")), "low", "not done")
    achievements[21][2] = true
    eq(R.Achievement(deed("Decorator", "Housing")), "ok", "done since")
    eq(R.Achievement(deed("Twin", "Housing")), "unknown", "another name, same list")
    eq(categoryLists, 1, "category list read once")
end)

test("a missing achievement blocks and is named", function()
    local v = vendor("Jorid", { item("Chair", nil, nil, true, { deed("Decorator", "Housing") }) })
    R.Evaluate(v)
    eq(v.buyable, 0, "blocked")
    eq(v.reason, "Needs achievement: Decorator", "reason")
    eq(v.items[1].achievements[1].state, "low", "state")
end)

test("an achievement that cannot be found blocks as not checkable", function()
    local v = vendor("Jorid", { item("Chair", nil, nil, true, { deed("Nobody", "Housing") }) })
    R.Evaluate(v)
    eq(v.buyable, 0, "blocked")
    eq(v.reason, "Needs achievement: Nobody (cannot be checked)", "reason")
end)

test("a done achievement leaves the decor buyable", function()
    local v = vendor("Jorid", { item("Chair", nil, nil, true, { deed("Home Sweet Home", "Housing") }) })
    R.Evaluate(v)
    eq(v.buyable, 1, "buyable")
    eq(v.reason, nil, "no reason")
end)

-- holidays: today is 17 Dec 2026 at noon (wow-stub.lua)
local function at(month, day, hour, year) return { year = year or 2026, month = month, monthDay = day, hour = hour, minute = 0 } end
local function holiday(id, icon, from, to)
    return { eventID = id, iconTexture = icon, calendarType = "HOLIDAY",
             startTime = from or at(12, 15, 10), endTime = to or at(1, 2, 6, 2027) }
end
local function winterVeil() return { ids = { [141] = true }, icons = { [235482] = true } } end

test("a holiday vendor counts while today's calendar lists its holiday", function()
    calendarDay = { holiday(1666, 1), holiday(141) }
    eq(R.Holiday(winterVeil()), "ok", "by its id")
    calendarDay = { holiday(5000, 235482) }
    eq(R.Holiday(winterVeil()), "ok", "a regional copy by its icon")
end)

test("another holiday, or the same id that is no holiday, does not count", function()
    calendarDay = { holiday(372, 235440) }
    eq(R.Holiday(winterVeil()), "low", "another holiday")
    calendarDay = { holiday(141) }
    calendarDay[1].calendarType = "RAID_LOCKOUT"
    eq(R.Holiday(winterVeil()), "low", "not a holiday")
end)

test("a holiday counts only between its start and its end", function()
    calendarDay = { holiday(141, nil, at(12, 17, 13)) }
    eq(R.Holiday(winterVeil()), "low", "starts later today")
    calendarDay = { holiday(141, nil, at(12, 1, 10), at(12, 17, 11)) }
    eq(R.Holiday(winterVeil()), "low", "ended earlier today")
    calendarDay = { holiday(141, nil, at(12, 17, 12), at(12, 17, 13)) }
    eq(R.Holiday(winterVeil()), "ok", "began this very minute")
    calendarDay = { holiday(141, nil, at(12, 1, 10), at(12, 17, 12)) }
    eq(R.Holiday(winterVeil()), "low", "ended this very minute")
    calendarDay = { holiday(141, nil, at(12, 17, 12)) }
    calendarDay[1].startTime.minute = 1
    eq(R.Holiday(winterVeil()), "low", "starts in a minute")
end)

test("today is counted from the month the calendar shows", function()
    local asked
    C_Calendar.GetNumDayEvents = function(offset, day) asked = offset .. "/" .. day; return #calendarDay end
    calendarDay = { holiday(141) }
    C_Calendar.GetMonthInfo = function() return { year = 2026, month = 10 } end
    eq(R.Holiday(winterVeil()), "ok", "found")
    eq(asked, "2/17", "two months after the one shown")
    C_Calendar.GetMonthInfo = function() return { year = 2027, month = 1 } end
    R.Holiday(winterVeil())
    eq(asked, "-1/17", "a month before the one shown, across the year")
end)

test("a calendar that has not loaded, is locked or fails cannot be checked", function()
    eq(R.Holiday(winterVeil()), "unknown", "nothing listed yet")
    calendarDay = { holiday(141) }
    C_ChatInfo = { InChatMessagingLockdown = function() return true end }
    eq(R.Holiday(winterVeil()), "unknown", "locked, e.g. in a dungeon")
    C_ChatInfo = { InChatMessagingLockdown = function() return false end }
    eq(R.Holiday(winterVeil()), "ok", "unlocked")
    C_Calendar.GetDayEvent = function() error("secret value") end
    eq(R.Holiday(winterVeil()), "unknown", "an error")
end)

test("a holiday vendor blocks while its holiday does not run", function()
    local v = vendor("Burlee", { item("Snowman"), item("Tree") })
    v.items[1].holiday = winterVeil()
    calendarDay = { holiday(372, 235440) }
    R.Evaluate(v)
    eq(v.buyable, 1, "only the other decor")
    eq(v.items[1].reason, "Vendor only there during its event", "reason")
    eq(v.items[1].holiday.state, "low", "state")
    calendarDay = {}
    R.Evaluate(v)
    eq(v.items[1].reason, "Vendor only there during its event (cannot be checked)", "not loaded")
    calendarDay = { holiday(141) }
    R.Evaluate(v)
    eq(v.buyable, 2, "buyable while it runs")
end)

test("a need that cannot be checked blocks with its own words", function()
    local v = vendor("Jorid", { item("Chair", nil, nil, true, nil, { "Quest: Decor Treasure Hunt" }) })
    R.Evaluate(v)
    eq(v.buyable, 0, "blocked")
    eq(v.reason, "Quest: Decor Treasure Hunt (cannot be checked)", "reason")
end)
