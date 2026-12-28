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
    GetItemIconByID = function(id) return id == 169610 and 13 or nil end,
    RequestLoadItemDataByID = function(id) requested = id end,
}

FACTION_ALLIANCE, FACTION_HORDE = "Alliance", "Horde"
FACTION_STANDING_LABEL5, FACTION_STANDING_LABEL6, FACTION_STANDING_LABEL7 = "Friendly", "Honored", "Revered"
FACTION_STANDING_LABEL8 = "Exalted"

local factions = {
    [1000] = { factionID = 1000, name = "Only A Header", isHeader = true },
    [2510] = { factionID = 2510, name = "Valdrakken Accord", reaction = 7,
               isHeader = true, isHeaderWithRep = true },   -- heads five factions and has a standing of its own
    [2590] = { factionID = 2590, name = "Council of Dornogal", reaction = 5 },
    [2640] = { factionID = 2640, name = "Brann", reaction = 4 },
    [1133] = { factionID = 1133, name = "Bilgewater Cartel", reaction = 8 },
    [2673] = { factionID = 2673, name = "Bilgewater Cartel", reaction = 6 },
    [1376] = { factionID = 1376, name = "Op\195\169ration\194\160Bouclier", reaction = 6 },
}
C_Reputation = { GetFactionDataByID = function(id) return factions[id] end }
C_MajorFactions = {
    GetMajorFactionData = function(id) return id == 2590 and { factionID = id } or nil end,
    GetCurrentRenownLevel = function(id) return id == 2590 and 7 or 0 end,
}
C_GossipInfo = {
    GetFriendshipReputation = function(id)
        if id == 2640 then return { friendshipFactionID = 2640, reaction = "Buddy" } end
        return { friendshipFactionID = 0 }
    end,
    GetFriendshipReputationRanks = function(id)   -- a faction without friendship ranks answers 0 of 0
        if id == 2640 then return { currentLevel = 3, maxLevel = 8 } end
        return { currentLevel = 0, maxLevel = 0 }
    end,
}

local function item(name, costs, needs, found, achievements, unchecked)
    return { decorID = 1, name = name, needs = {}, costs = costs or {}, factions = needs or {}, found = found ~= false,
             achievements = achievements or {}, unchecked = unchecked or {} }
end
local function vendor(name, items) return { name = name, zone = "Dornogal", items = items } end
local function crystals(amount) return { kind = "currency", id = 3316, amount = amount } end
local function tokens(amount) return { kind = "currency", id = 3100, amount = amount } end
local function need(name, standing) return { name = name, standing = standing } end
local function deed(name, category) return { name = name, category = category } end

-- achievements: two categories share a title, one name stands twice, another in two categories,
-- two names differ only in letter case; row 41 shows the series 40-41-42, 50 and 51 link in a loop.
-- Row 61 leads on to 62, filed under Midnight; 63, a row of its own, branches off 61 as well.
-- Set Sail stands only in Garrison, yet Battle for Azeroth is a title of the list too. Row 80 leads on
-- to 81, filed under a category the list does not hold; Land is a title of the list without rows.
local titles = { "General", "Housing", "Housing", "Garrison", "Battle for Azeroth", "Midnight", "War Within",
                 "Outland", "Draenor", "The War Within", "Land" }
local inCategory = { { 10, 11, 41, 50, 61 }, { 20, 21, 22, 23, 24 }, { 30, 31, 32 }, { 80 }, { 85, 86 }, { 63 }, { 90, 92 },
                     { 95, 97 }, { 96 }, { 91 }, {} }
local achievements = {
    [10] = { "Level 10", true }, [11] = { "Cook", false },
    [20] = { "Home Sweet Home", true }, [21] = { "Decorator", false }, [22] = { "Cook", true },
    [23] = { "Traque\194\160: la cime", true }, [24] = { "Anima della Festa", true },
    [30] = { "Twin", true }, [31] = { "Twin", false }, [32] = { "Anima della festa", false },
    [40] = { "Entering Battle", true }, [41] = { "Progressing in Battle", true }, [42] = { "Mastering Battle", false },
    [50] = { "Loop", true }, [51] = { "Loop Back", false },
    [61] = { "Buddy VI", true }, [62] = { "Buddy VII", false }, [63] = { "Buddy VII: Valeera", true },
    [70] = { "Drum Circle", true },
    [80] = { "Set Sail", true }, [81] = { "Shipwright", false }, [85] = { "Tidesage", false }, [86] = { "Shipwright", true },
    [90] = { "Delve In", true }, [91] = { "Delve In", false }, [92] = { "Deep Dive", true },
    [94] = { "Showdown", false, own = false },   -- own: no account achievement, true once this character has it
    [95] = { "Valley's End", false }, [96] = { "Valley\226\128\153s End", true }, [97] = { "Far Shore", true },
}
local categoryOf = { [40] = 1, [42] = 1, [51] = 1, [62] = 6, [70] = 1, [81] = 99 }
for category, ids in ipairs(inCategory) do
    for _, id in ipairs(ids) do categoryOf[id] = category end
end
local before = { [41] = 40, [42] = 41, [50] = 51, [51] = 50, [62] = 61, [63] = 61 }
local after = { [40] = 41, [41] = 42, [50] = 51, [51] = 50, [61] = 62, [80] = 81 }
-- a walk that never ends fails the case instead of hanging the run
local steps = 0
local function step(links, id)
    steps = steps + 1
    ok(steps < 1000, "the walk along a series never ends")
    return links[id]
end
GetPreviousAchievement = function(id) return step(before, id) end
GetNextAchievement = function(id) return step(after, id) end
GetAchievementCategory = function(id) return categoryOf[id] end
categoryLists = 0
GetCategoryList = function()
    categoryLists = categoryLists + 1
    local list = {}
    for id in ipairs(titles) do list[id] = id end
    return list
end
GetCategoryInfo = function(id) return titles[id], -1, 0 end
GetCategoryNumAchievements = function(id, all)
    ok(not all, "counts the rows the list shows, as Blizzard's window does")
    return #inCategory[id], 0, 0
end
GetAchievementInfo = function(a, b)
    local id = b and inCategory[a][b] or a
    local row = achievements[id]
    if not row then return end   -- an id it does not know: nothing, as the game
    return id, row[1], 10, row[2], nil, nil, nil, "", row.own == nil and 0x20000 + 1 or 1, nil, nil, false, row.own == true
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

test("a large amount reads as the game writes it", function()
    local v = vendor("V", { item("Chair", { tokens(1500) }) })
    R.Evaluate(v)
    eq(v.items[1].reason, "Not enough Tokens: 300 of 1,500", "the game's thousands separator")
end)

test("too few items block", function()
    local v = vendor("V", { item("Chair", { { kind = "item", id = 169610, amount = 5 } }) })
    R.Evaluate(v)
    eq(v.items[1].reason, "Not enough Spare Part: 4 of 5", "reason")
end)

test("exactly the price is enough", function()
    local v = vendor("V", { item("Chair", { crystals(900) }), item("Table", { { kind = "item", id = 169610, amount = 4 } }) })
    R.Evaluate(v)
    eq(v.buyable, 2, "buyable")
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
    eq((R.Faction(need("Council of Dornogal", "Renown 8"))), "low", "one level short")
    eq((R.Faction(need("Council of Dornogal", "名望7"))), "ok", "number in another language")
    local v = vendor("V", { item("Chair", nil, { need("Council of Dornogal", "Renown 10") }) })
    R.Evaluate(v)
    eq(v.items[1].reason, "Requires Council of Dornogal: Renown 10", "reason")
end)

test("a renown need of a faction the game gives no renown or friendship for cannot be checked", function()
    eq((R.Faction(need("Valdrakken Accord", "Renown 20"))), "unknown", "renown")
end)

test("a standing name is compared with the player's standing", function()
    eq((R.Faction(need("Valdrakken Accord", "Honored"))), "ok", "revered meets honored")
    eq((R.Faction(need("Council of Dornogal", "Honored"))), "low", "friendly misses honored")
end)

test("Exalted is compared like every other standing", function()
    factions[72] = { factionID = 72, name = "Stormwind", reaction = 8 }
    eq((R.Faction(need("Stormwind", "Exalted"))), "ok", "exalted reached")
    eq((R.Faction(need("Valdrakken Accord", "Exalted"))), "low", "revered misses exalted")
end)

test("a met reputation need leaves the decor buyable", function()
    local v = vendor("V", { item("Chair", nil, { need("Valdrakken Accord", "Honored") }) })
    R.Evaluate(v)
    eq(v.buyable, 1, "buyable")
    eq(v.reason, nil, "no reason")
end)

test("faction names compare in any letter case and with plain spaces", function()
    eq((R.Faction(need("valdrakken accord", "Honored"))), "ok", "letter case")
    eq((R.Faction(need("Op\195\169ration Bouclier", "Honored"))), "ok", "a no-break space in the game's name")
end)

test("a faction name with a leading article the list leaves out is found without it", function()
    factions[923] = { factionID = 923, name = "The Wanderers", reaction = 4 }
    factions[2713] = { factionID = 2713, name = "Wanderers", reaction = 8 }
    eq((R.Faction(need("The Valdrakken Accord", "Honored"))), "ok", "the article left out")
    eq((R.Faction(need("Old Valdrakken Accord", "Honored"))), "unknown", "another first word stays")
    eq((R.Faction(need("Thevaldrakken Accord", "Honored"))), "unknown", "only a whole word")
    eq((R.Faction(need("He Valdrakken Accord", "Honored"))), "unknown", "the end of an article is none")
    eq((R.Faction(need("Th Valdrakken Accord", "Honored"))), "unknown", "the start of an article is none")
    eq((R.Faction(need("The Wanderers", "Honored"))), "low", "a name the list holds with its article first")
end)

test("a name the game gives two factions counts only when both answer alike", function()
    eq((R.Faction(need("Bilgewater Cartel", "Honored"))), "ok", "both honored or more")
    eq((R.Faction(need("Bilgewater Cartel", "Revered"))), "unknown", "one revered, the other not")
    factions[1133].reaction = 5
    eq((R.Faction(need("Bilgewater Cartel", "Revered"))), "low", "neither revered")
end)

test("the other side's vendor is blocked, in the client's language too", function()
    eq((R.Faction(need("Alliance", "Friendly"))), "ok", "own side")
    eq((R.Faction(need("Horde", "Friendly"))), "low", "other side")
    eq(select(2, R.Faction(need("Horde", "Friendly"))), "Alliance", "the player's side, for the tooltip")
    FACTION_ALLIANCE = "Allianz"
    UnitFactionGroup = function(unit)   -- the tag first, then the name in the client's language
        if unit == "player" then return "Alliance", "Allianz" end
    end
    eq((R.Faction(need("Allianz", "Freundlich"))), "ok", "own side in German")
    eq((R.Faction(need("Horde", "Freundlich"))), "low", "other side in German")
end)

test("a need that cannot be checked blocks and says so", function()
    eq((R.Faction(need("Nobody Knows", "Honored"))), "unknown", "unknown faction")
    eq((R.Faction(need("Only A Header", "Honored"))), "unknown", "header without reputation")
    local v = vendor("V", { item("Chair", nil, { need("Nobody Knows", "Honored") }) })
    R.Evaluate(v)
    eq(v.buyable, 0, "buyable")
    eq(v.reason, "Requires Nobody Knows: Honored (cannot be checked)", "reason")
end)

test("friendship ranks: the same name passes, another is unknown", function()
    eq((R.Faction(need("Brann", "Buddy"))), "ok", "same rank")
    eq(select(2, R.Faction(need("Brann", "Buddy"))), "Buddy", "the player's rank, met by name")
    eq((R.Faction(need("Brann", "Best Friend"))), "unknown", "other rank")
    eq((R.Faction(need("Brann", "Rank 3"))), "ok", "rank number reached")
    eq(select(2, R.Faction(need("Brann", "Rank 3"))), "Rank 3", "the player's rank by its number, as the need names it")
    eq((R.Faction(need("Brann", "Rank 4"))), "low", "rank number missed")
end)

test("at the top friendship rank every rank need is met, and the tooltip names the player's own rank", function()
    C_GossipInfo.GetFriendshipReputationRanks = function(id)
        if id == 2640 then return { currentLevel = 8, maxLevel = 8 } end
        return { currentLevel = 0, maxLevel = 0 }
    end
    eq((R.Faction(need("Brann", "Best Friend"))), "ok", "named rank")
    eq((R.Faction(need("Brann", "Friendly"))), "ok", "standing name")
    C_GossipInfo.GetFriendshipReputation = function(id)   -- at the top rank the player holds its name
        if id == 2640 then return { friendshipFactionID = 2640, reaction = "Best Friend" } end
        return { friendshipFactionID = 0 }
    end
    eq(select(2, R.Faction(need("Brann", "Buddy"))), "Best Friend", "the player's rank, not the one the text names")
end)

test("one rank below the top proves no rank the player does not hold", function()
    C_GossipInfo.GetFriendshipReputationRanks = function(id)
        if id == 2640 then return { currentLevel = 7, maxLevel = 8 } end
        return { currentLevel = 0, maxLevel = 0 }
    end
    eq((R.Faction(need("Brann", "Friendly"))), "unknown", "a rank name the player does not hold")
    eq((R.Faction(need("Brann", "Buddy"))), "ok", "the rank the player holds")
end)

test("a friendship without ranks proves only the rank it names", function()
    C_GossipInfo.GetFriendshipReputationRanks = function() return { currentLevel = 0, maxLevel = 0 } end
    eq((R.Faction(need("Brann", "Best Friend"))), "unknown", "a rank not held")
    eq((R.Faction(need("Brann", "Buddy"))), "ok", "the rank held")
end)

test("each need keeps the player's own standing for the tooltip", function()
    local v = vendor("V", { item("Chair", nil, { need("Council of Dornogal", "Renown 10"),
                                              need("Valdrakken Accord", "Honored") }) })
    R.Evaluate(v)
    eq(v.items[1].factions[1].current, "Renown 7", "renown")
    eq(v.items[1].factions[2].current, "Revered", "standing")
end)

test("the player's standing is named as the reputation window names it, also in the female form", function()
    FACTION_STANDING_LABEL7_FEMALE = "R\195\169v\195\169r\195\169e"
    eq(select(2, R.Faction(need("Valdrakken Accord", "Honored"))), "Revered", "a male character")
    UnitSex = function(unit) return unit == "player" and 3 or nil end
    eq(select(2, R.Faction(need("Valdrakken Accord", "Honored"))), "R\195\169v\195\169r\195\169e", "a female character")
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
    local c = vendor("C", { item("A Blocked", { tokens(750) }), item("B Buyable") })
    local list = { a, c, b }
    R.EvaluateAll(list)
    eq(list[1].name, "B", "first")
    eq(list[2].name, "C", "second")
    eq(list[3].name, "A", "third")
    eq(c.items[1].name, "B Buyable", "buyable decor first, whatever its name")
end)

test("vendors with as much to buy go by name, then by zone; decor alike go by name", function()
    local list = { { name = "Zed", zone = "Dornogal", items = {} }, { name = "Ann", zone = "Valdrakken", items = {} } }
    R.EvaluateAll(list)
    eq(list[1].name, "Ann", "by name before zone")
    local v = vendor("V", { item("Zebra Rug"), item("Chair"), item("Lamp"), item("Bench") })
    R.EvaluateAll({ v })
    local names = {}
    for i, decor in ipairs(v.items) do names[i] = decor.name end
    eq(table.concat(names, ", "), "Bench, Chair, Lamp, Zebra Rug", "decor by name")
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
    eq(R.Achievement(deed("Shipwright", "Battlefor Azeroth")), "ok", "the category with a space left out")
end)

test("an achievement that cannot be found cannot be checked", function()
    eq(R.Achievement(deed("Nobody", "Housing")), "unknown", "no such name")
    eq(R.Achievement(deed("Nobody", nil)), "unknown", "no such name, no category")
end)

test("the category picks among names that stand in several categories", function()
    eq(R.Achievement(deed("Cook", "Housing")), "ok", "the one in its category")
    eq(R.Achievement(deed("Cook", "General")), "low", "the other one")
end)

test("the text's category picks first, then a title that holds it or that it holds", function()
    eq(R.Achievement(deed("Delve In", "War Within")), "ok", "its own category, though another title holds it")
    eq(R.Achievement(deed("Delve In", "The War Within")), "low", "the other one, in The War Within")
    eq(R.Achievement(deed("Deep Dive", "The War Within")), "ok", "a title the list knows, written longer in the text")
    eq(R.Achievement(deed("Deep Dive", "Within")), "ok", "a title that holds the text's")
    eq(R.Achievement(deed("Delve In", "The War")), "low", "a title that holds the text's, the namesake elsewhere left out")
end)

test("a category the list knows with no namesake near it lets no namesake elsewhere decide", function()
    eq(R.Achievement(deed("Set Sail", "Battle for Azeroth")), "unknown", "the other faction's, not in the window")
    eq(R.Achievement(deed("Set Sail", "Garrison")), "ok", "in its own category")
    eq(R.Achievement(deed("Decorator", "General")), "unknown", "only in another category of the list")
end)

test("a category the list does not know, or none, lets every namesake count", function()
    eq(R.Achievement(deed("Decorator", "Nowhere")), "low", "the text's own title, one achievement")
    eq(R.Achievement(deed("Cook", "Nowhere")), "unknown", "the text's own title, two achievements, one done")
    eq(R.Achievement(deed("Decorator", nil)), "low", "no category")
    eq(R.Achievement(deed("Cook", nil)), "unknown", "no category, two achievements, one done")
end)

test("a category the list holds without rows is known all the same", function()
    eq(R.Achievement(deed("Decorator", "Land")), "unknown", "listed, no namesake near it")
end)

test("a title holds another only as whole words, whatever stands between them", function()
    eq(R.Achievement(deed("Far Shore", "Land")), "unknown", "Outland does not hold Land")
    eq(R.Achievement(deed("Far Shore", "Outland")), "ok", "its own category")
    eq(R.Achievement(deed("Delve In", "The War.")), "low", "a full stop after the words")
    eq(R.Achievement(deed("Delve In", "The\194\160War")), "low", "a no-break space between them")
    eq(R.Achievement(deed("Delve In", "The\226\128\147War")), "low", "a dash between them")
    eq(R.Achievement(deed("Delve In", "The \226\128\147 War")), "low", "a dash with spaces around it")
end)

test("an empty category line names no category", function()
    eq(R.Achievement(deed("Shipwright", "")), "unknown", "both namesakes count, one done")
end)

test("a step filed under a category the list does not hold is found and counts", function()
    eq(R.Achievement(deed("Shipwright", "Nowhere")), "unknown", "both namesakes count, one done")
    eq(R.Achievement(deed("Shipwright", "Battle for Azeroth")), "ok", "the one in the text's category")
end)

test("the text's category comes before the exact spelling of the name", function()
    eq(R.Achievement(deed("Valley\226\128\153s End", "Outland")), "low", "Outland's, though Draenor's is spelled so")
    eq(R.Achievement(deed("Valley\226\128\153s End", "Draenor")), "ok", "Draenor's")
end)

test("a name that stands twice counts only when both agree", function()
    eq(R.Achievement(deed("Twin", "Housing")), "unknown", "one done, one not")
    achievements[31][2] = true
    eq(R.Achievement(deed("Twin", "Housing")), "ok", "both done")
    achievements[30][2], achievements[31][2] = false, false
    eq(R.Achievement(deed("Twin", "Housing")), "low", "neither done")
end)

test("letter case tells apart two achievements whose names differ only in it", function()
    eq(R.Achievement(deed("Anima della Festa", "Housing")), "ok", "the one written so, done")
    eq(R.Achievement(deed("Anima della festa", "Housing")), "low", "the other one, not done")
    eq(R.Achievement(deed("anima della FESTA", "Housing")), "unknown", "written as neither: both count, one done")
    achievements[32][2] = true
    eq(R.Achievement(deed("anima della FESTA", "Housing")), "ok", "written as neither: both count, both done")
end)

test("every step of a series is found, though the list shows it as one row", function()
    eq(R.Achievement(deed("Entering Battle", "General")), "ok", "an earlier step, done")
    eq(R.Achievement(deed("Progressing in Battle", "General")), "ok", "the row the list shows")
    eq(R.Achievement(deed("Mastering Battle", "General")), "low", "a later step, not done yet")
    eq(R.Achievement(deed("Loop Back", "General")), "low", "links that loop end the walk")
end)

test("a step a series branches off to is found from its own row, under its own category", function()
    eq(R.Achievement(deed("Buddy VII: Valeera", "Midnight")), "ok", "a row the walk from 61 never reaches")
    eq(R.Achievement(deed("Buddy VII", "Midnight")), "low", "the step after row 61, filed under Midnight")
end)

test("after an achievement is earned the window is read again, as hidden ones show only then", function()
    eq(R.Achievement(deed("Drum Circle", "General")), "unknown", "hidden, not in the window yet")
    table.insert(inCategory[1], 70)
    eq(R.Achievement(deed("Drum Circle", "General")), "unknown", "the window is read once")
    fire("ACHIEVEMENT_EARNED", 70)
    eq(R.Achievement(deed("Drum Circle", "General")), "ok", "read again")
    eq(categoryLists, 2, "category list read twice")
end)

test("a window that shows no achievement yet is read again at the next check", function()
    local info = GetAchievementInfo
    GetAchievementInfo = function(a, b) if not b then return info(a) end end
    eq(R.Achievement(deed("Decorator", "Housing")), "unknown", "nothing read yet")
    GetAchievementInfo = info
    eq(R.Achievement(deed("Decorator", "Housing")), "low", "read again")
    eq(categoryLists, 2, "category list read twice")
end)

test("the achievement list is read once, whether an achievement is done every time", function()
    eq(R.Achievement(deed("Decorator", "Housing")), "low", "not done")
    achievements[21][2] = true
    eq(R.Achievement(deed("Decorator", "Housing")), "ok", "done since")
    eq(R.Achievement(deed("Twin", "Housing")), "unknown", "another name, same list")
    eq(categoryLists, 1, "category list read once")
end)

test("an achievement earned that the list holds already leaves the list as read", function()
    eq(R.Achievement(deed("Decorator", "Housing")), "low", "not done")
    achievements[21][2] = true
    fire("ACHIEVEMENT_EARNED", 21)
    eq(R.Achievement(deed("Decorator", "Housing")), "ok", "done since")
    eq(categoryLists, 1, "category list read once: reading it costs a long frame")
end)

test("the window is read again once the account's achievement list has arrived, and only then", function()
    eq(R.Achievement(deed("Drum Circle", "General")), "unknown", "the list has not arrived yet")
    table.insert(inCategory[1], 70)
    fire("RECEIVED_ACHIEVEMENT_LIST")
    eq(R.Achievement(deed("Drum Circle", "General")), "ok", "read again")
    fire("RECEIVED_ACHIEVEMENT_LIST")
    eq(R.Achievement(deed("Drum Circle", "General")), "ok", "still found")
    eq(categoryLists, 2, "read again once, not at every answer")
    achievements[71] = { "Long Odds", true }   -- a Feat of Strength earned now: only now in the window
    categoryOf[71] = 1
    table.insert(inCategory[1], 71)
    fire("ACHIEVEMENT_EARNED", 71)
    eq(R.Achievement(deed("Long Odds", "General")), "ok", "an achievement earned later is still heard")
end)

test("an achievement earned, or the list arriving, before the first check does no harm", function()
    fire("ACHIEVEMENT_EARNED", 10)
    fire("RECEIVED_ACHIEVEMENT_LIST")
    fire("ACHIEVEMENT_EARNED", 21)
    eq(R.Achievement(deed("Decorator", "Housing")), "low", "checks as usual")
    eq(categoryLists, 1, "read once")
end)

test("the faction list is probed once a session", function()
    local probes, get = 0, C_Reputation.GetFactionDataByID
    C_Reputation.GetFactionDataByID = function(id) probes = probes + 1; return get(id) end
    R.Faction(need("Council of Dornogal", "Renown 7"))
    R.Faction(need("Council of Dornogal", "Renown 7"))
    eq(probes, 5000, "ids 1 to 5000, once")
end)

test("a missing achievement blocks and is named", function()
    local v = vendor("Jorid", { item("Chair", nil, nil, true, { deed("Decorator", "Housing") }) })
    R.Evaluate(v)
    eq(v.buyable, 0, "blocked")
    eq(v.reason, "Requires achievement: Decorator", "reason")
    eq(v.items[1].achievements[1].state, "low", "state")
end)

test("an achievement that cannot be found blocks as not checkable", function()
    local v = vendor("Jorid", { item("Chair", nil, nil, true, { deed("Nobody", "Housing") }) })
    R.Evaluate(v)
    eq(v.buyable, 0, "blocked")
    eq(v.reason, "Requires achievement: Nobody (cannot be checked)", "reason")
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
    calendarDay = { holiday(141, nil, at(10, 18, 10), at(12, 31, 23)) }
    eq(R.Holiday(winterVeil()), "ok", "began in an earlier month")
    C_DateAndTime.GetCurrentCalendarTime = function() return { year = 2026, month = 12, monthDay = 17, hour = 11, minute = 30 } end
    calendarDay = { holiday(141, nil, at(12, 17, 12)) }
    eq(R.Holiday(winterVeil()), "low", "starts at noon; now it is half past eleven")
end)

test("today is counted from the month the calendar shows", function()
    local asked
    C_Calendar.GetNumDayEvents = function(offset, day) asked = offset .. "/" .. day; return #calendarDay end
    C_Calendar.GetDayEvent = function(offset, day, index)   -- only the day it was asked about
        if offset .. "/" .. day == asked then return calendarDay[index] end
    end
    calendarDay = { holiday(141) }
    -- the months count from the one the calendar shows, as in the game
    C_Calendar.GetMonthInfo = function(offset) return { year = 2026, month = 10 + offset } end
    eq(R.Holiday(winterVeil()), "ok", "found")
    eq(asked, "2/17", "two months after the one shown")
    C_Calendar.GetMonthInfo = function(offset) return { year = 2027, month = 1 + offset } end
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

test("with the calendar's Holidays filter off, a holiday cannot be checked", function()
    calendarDay = { holiday(141) }   -- the filter hides the holiday; other events stay listed
    calendarDay[1].calendarType = "RAID_LOCKOUT"
    eq(R.Holiday(winterVeil()), "low", "filter on: the holiday does not run")
    cvars.calendarShowHolidays = false
    eq(R.Holiday(winterVeil()), "unknown", "filter off")
    cvars.calendarShowHolidays = nil   -- a setting the game does not know changes nothing
    eq(R.Holiday(winterVeil()), "low", "no such setting")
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

test("a currency the game has not named yet shows its number, and each price part its icon", function()
    local unnamed = { kind = "currency", id = 3008, amount = 750 }
    eq((R.CostInfo(unnamed)), "Currency 3008", "no answer from the game")
    currencies[3008] = { name = "", quantity = 0, iconFileID = 14 }
    eq((R.CostInfo(unnamed)), "Currency 3008", "an empty name")
    eq(select(2, R.CostInfo(crystals(1))), 11, "the currency's icon")
    eq(select(2, R.CostInfo({ kind = "item", id = 169610, amount = 1 })), 13, "the item's icon")
end)

test("a vendor where nothing can be bought names the reason its tooltip lists first", function()
    local v = vendor("V", { item("Zebra Rug", nil, { need("Council of Dornogal", "Renown 10") }),
                            item("Chair", { tokens(750) }) })
    R.EvaluateAll({ v })
    eq(v.items[1].name, "Chair", "the tooltip's first decor")
    eq(v.reason, "Not enough Tokens: 300 of 750", "its reason")
end)

-- What the vendor asks beyond the decor's text (classes/VendorNeeds.lua).
local function asks(...)
    local v = vendor("V", { item("Chair") })
    v.items[1].needs = { ... }
    R.Evaluate(v)
    return v.items[1]
end

test("a vendor's quest counts when this character has done it, and the reason says when only another has", function()
    quests[37322] = { name = "The Prophet's Final Message" }
    local emblem = asks({ "quest", 37322 })
    eq(emblem.reason, "Requires quest: The Prophet's Final Message", "nobody has done it")
    eq(emblem.needs[1].state, "low", "state, for the tooltip")
    eq(emblem.needs[1].text, emblem.reason, "text, for the tooltip")
    quests[37322].account = true
    eq(asks({ "quest", 37322 }).reason,
        "Requires quest: The Prophet's Final Message (done by another of your characters)", "another one has")
    quests[37322].here = true
    emblem = asks({ "quest", 37322 })
    eq(emblem.reason, nil, "this one has")
    eq(emblem.needs[1].text, "Requires quest: The Prophet's Final Message", "then without the note")
    eq(#questsAsked, 0, "a name the game has is not asked for")
end)

test("of several quests a vendor takes any", function()
    quests[47432] = { name = "The Bargain is Struck" }
    eq(asks({ "quest", 47432, 48897 }).reason, "Requires quest: The Bargain is Struck", "none done")
    quests[48897] = { account = true }
    eq(asks({ "quest", 47432, 48897 }).reason,
        "Requires quest: The Bargain is Struck (done by another of your characters)", "the second one by another character")
    quests[48897] = { here = true }
    eq(asks({ "quest", 47432, 48897 }).reason, nil, "the second one by this one")
    quests[48897], quests[47432].account = nil, true
    eq(asks({ "quest", 47432, 48897 }).reason,
        "Requires quest: The Bargain is Struck (done by another of your characters)", "the first one by another character")
    quests[47432].here = true
    eq(asks({ "quest", 47432, 48897 }).reason, nil, "the first one by this one")
end)

test("a quest that opens the vendor's place counts whichever character has done it", function()
    quests[76283] = { name = "Andu-falah-dor" }
    eq(asks({ "quest", 76283, account = true }).reason, "Requires quest: Andu-falah-dor", "nobody has done it")
    quests[76283].account = true
    local stool = asks({ "quest", 76283, account = true })
    eq(stool.reason, nil, "another one has")
    eq(stool.needs[1].text, "Requires quest: Andu-falah-dor", "then without the note")
    quests[76283] = { here = true }
    eq(asks({ "quest", 76283, account = true }).reason, nil, "this one has")
end)

test("a quest with a number for each side has the name of the player's own side", function()
    quests[54992], quests[55651] = { name = "The Start of Something Bigger" }, { name = "To Mechagon!" }
    eq(asks({ "quest", 54992, 55651 }).reason, "Requires quest: The Start of Something Bigger", "Alliance")
    UnitFactionGroup = function() return "Horde", "Horde" end
    eq(asks({ "quest", 54992, 55651 }).reason, "Requires quest: To Mechagon!", "Horde")
    eq(asks({ "quest", 54992 }).reason, "Requires quest: The Start of Something Bigger", "one number for both sides")
end)

test("a quest the game has not named yet is asked for once and shows its number, a hidden one the add-on's words", function()
    eq(asks({ "quest", 37322 }).reason, "Requires quest: 37322", "number")
    eq(questsAsked[1], 37322, "asked for")
    eq(asks({ "quest", 92710 }).reason, "Requires a Deed of Patronage", "hidden")
    asks({ "quest", 37322 })
    eq(#questsAsked, 1, "once, and never for a hidden one")
end)

test("a vendor only one class reaches names the class, before any price", function()
    local monk = asks({ "class", 10 })
    eq(monk.reason, nil, "a monk")
    eq(monk.needs[1].text, "Only for: Monk", "the tooltip says it to a monk too")
    UnitClass = function() return "Mage", "MAGE", 8 end
    local v = vendor("Caydori Brightstar", { item("Gong", { tokens(750) }) })
    v.items[1].needs = { { "class", 10 } }
    R.Evaluate(v)
    eq(v.reason, "Only for: Monk", "a mage")
    eq(asks({ "class", 99 }).reason, "Only for: 99", "a class the game does not know")
end)

test("a vendor who hides from one class names it and serves every other", function()
    eq(asks({ "notclass", 10 }).reason, "Not for: Monk", "a monk")
    local chair = asks({ "notclass", 8 })
    eq(chair.reason, nil, "a monk where mages find nobody")
    eq(chair.needs[1].text, "Not for: Mage", "the tooltip says it all the same")
end)

test("a vendor may sell to several races", function()
    eq(asks({ "race", 3, 7 }).reason, "Only for: Dwarf, Gnome", "a human")
    UnitRace = function() return "Gnome", "Gnome", 7 end
    eq(asks({ "race", 3, 7 }).reason, nil, "a gnome")
    eq(asks({ "race", 7, 3 }).reason, nil, "in any order")
    UnitClass = function() return "Gnome", "GNOME", 3 end   -- class 3 is no race 3
    eq(asks({ "race", 3 }).reason, "Only for: Dwarf", "the class does not count")
end)

test("a race with a number for each side is named once", function()
    eq(asks({ "race", 52, 70 }).reason, "Only for: Dracthyr", "a human")
    UnitRace = function() return "Dracthyr", "Dracthyr", 70 end
    eq(asks({ "race", 52, 70 }).reason, nil, "a Dracthyr of the Horde")
end)

test("a vendor of one race may serve those exalted with it as well, on each side with its own faction", function()
    local dracthyr = { "race", 52, 70, exalted = { 2590, 1133 } }
    eq(asks(dracthyr).reason, "Only for: Dracthyr", "Alliance: friendly with its faction")
    UnitFactionGroup = function() return "Horde", "Horde" end
    eq(asks(dracthyr).reason, nil, "Horde: exalted with its own")
    dracthyr.exalted[2] = 2673
    eq(asks(dracthyr).reason, "Only for: Dracthyr", "Horde: honored")
end)

test("a vendor's achievement is looked up by its number", function()
    eq(asks({ "achievement", 11 }).reason, "Requires achievement: Cook", "not earned")
    eq(asks({ "achievement", 10 }).reason, nil, "earned")
    eq(asks({ "achievement", 99999 }).reason, "Requires achievement: 99999 (cannot be checked)", "unknown to the game")
end)

test("an achievement each character earns alone counts when this one has it", function()
    eq(asks({ "achievement", 94 }).reason, "Requires achievement: Showdown", "nobody has it")
    achievements[94][2] = true
    eq(asks({ "achievement", 94 }).reason,
        "Requires achievement: Showdown (done by another of your characters)", "another one has it")
    achievements[94].own = true
    eq(asks({ "achievement", 94 }).reason, nil, "this one has it")
end)

test("a vendor's renown, rank and standing are looked up by the faction's number", function()
    eq(asks({ "renown", 2590, 10 }).reason, "Requires Council of Dornogal: Renown 10", "renown")
    eq(asks({ "renown", 2590, 7 }).reason, nil, "renown reached")
    local chair = asks({ "rank", 2640, 4 })
    eq(chair.reason, "Requires Brann: Rank 4", "rank")
    eq(chair.needs[1].current, "Rank 3", "the player's rank, for the tooltip")
    eq(asks({ "rank", 2640, 3 }).reason, nil, "rank reached")
    eq(asks({ "standing", 2590, 6 }).reason, "Requires Council of Dornogal: Honored", "standing")
    eq(asks({ "standing", 2510, 7 }).reason, nil, "standing reached")
    eq(asks({ "renown", 4999, 3 }).reason, "Requires 4999: Renown 3 (cannot be checked)", "a faction the game does not know")
    C_MajorFactions.GetMajorFactionData = function(id) return id == 2742 and { name = "Delver's Journey" } or nil end
    eq(asks({ "renown", 2742, 4 }).reason, "Requires Delver's Journey: Renown 4", "one that only the renown list knows")
end)

test("a faction with a number for each side is asked by the player's own", function()
    eq(asks({ "rank", 2640, 3, 4999 }).reason, nil, "Alliance")
    eq(asks({ "rank", 4999, 3, 2640 }).reason, "Requires 4999: Rank 3 (cannot be checked)", "Alliance, not the Horde's")
    UnitFactionGroup = function() return "Horde", "Horde" end
    eq(asks({ "rank", 4999, 3, 2640 }).reason, nil, "Horde")
    eq(asks({ "rank", 2640, 3 }).reason, nil, "one number for both sides")
end)

test("a faction the account has been exalted with meets every standing, whoever is logged in", function()
    ns.ExaltedAchievements[2590] = 11
    eq(asks({ "standing", 2590, 8 }).reason, "Requires Council of Dornogal: Exalted", "not earned")
    eq((R.Faction(need("Council of Dornogal", "Honored"))), "low", "not earned: a need from the text")
    ns.ExaltedAchievements[2590] = 10
    eq(asks({ "standing", 2590, 8 }).reason, nil, "earned")
    eq((R.Faction(need("Council of Dornogal", "Honored"))), "ok", "earned: a need from the text")
end)

test("what the add-on cannot check blocks and says so", function()
    eq(asks({ "other" }).reason, "The vendor asks for something more (cannot be checked)", "reason")
    eq(asks({ "event" }).reason, "Vendor only there during its event (cannot be checked)", "an event's vendor")
end)

test("a vendor inside a garrison building names the building, which the add-on cannot check", function()
    eq(asks({ "building", 111 }).reason, "Requires building: Trading Post (cannot be checked)", "the game's own name")
    eq(asks({ "building", 9 }).reason, "Requires building: 9 (cannot be checked)", "one the game does not name")
end)

test("a vendor of further copies sells nothing the player lacks", function()
    eq(asks({ "owner" }).reason, "Only for players who own one already", "reason")
end)

test("every need of every vendor passes, unless one of them does not", function()
    eq(asks({ "class", 10 }, { "achievement", 11 }).reason, "Requires achievement: Cook", "the second one")
    eq(asks({ "class", 8 }, { "achievement", 11 }).reason, "Only for: Mage", "the first one names the reason")
end)

test("the list holds the decor players reported", function()
    local emblem, rack, tome = ns.VendorNeeds[8240][1], ns.VendorNeeds[5112][1], ns.VendorNeeds[7610][1]
    eq(emblem[1] .. " " .. emblem[2], "quest 37322", "Emblem of the Naaru's Blessing, Trader Caerel")
    eq(rack[1] .. " " .. rack[2], "class 10", "Five Dawns Weapon Rack, Caydori Brightstar")
    eq(tome[1] .. " " .. tome[2], "notclass 4", "Tome of the Corrupt, Val'zuun: gone for rogues")
end)

test("each need in the shipped list is one the check knows", function()
    GetAchievementInfo = function(id) return id, "A" .. id, 10, false end
    local decor = 0
    for decorID, needs in pairs(ns.VendorNeeds) do
        decor = decor + 1
        for _, need in ipairs(needs) do
            local text, state = R.VendorNeed(need)
            ok(need[1] == "other" or text ~= ns.L.OTHER_NEED, decorID .. ": kind " .. need[1])
            ok(state ~= "ok" or need[1]:find("class"), decorID .. ": " .. text)   -- nothing done: only a class may fit
        end
    end
    ok(decor > 500, "decor in the list: " .. decor)
    for faction, achievement in pairs(ns.ExaltedAchievements) do
        ok(type(achievement) == "number", faction .. ": an achievement's number")
    end
end)
