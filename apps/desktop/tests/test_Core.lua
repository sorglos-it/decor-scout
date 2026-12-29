-- decor-scout / tests/test_Core.lua
-- When the add-on searches, when it searches again by itself, and the slash command.
local _, ns = ...

searches, toggled, finish, progress, empty, trackingOn, stopped = 0, 0, nil, nil, nil, true, 0
local statuses = {}
ns.Scanner.IsAvailable = function() return true end
ns.Scanner.Start = function(onProgress, onDone) searches = searches + 1; progress, finish = onProgress, onDone end
ns.Scanner.Stop = function() stopped = stopped + 1 end
ns.VendorList.SetStatus = function(text) statuses[#statuses + 1] = text end
ns.VendorList.SetVendors = function(list, text)
    empty = text
    handed = list[1] and { name = list[1].name, zone = list[1].zone, buyable = list[1].buyable,
                           reason = list[1].reason }   -- the first row as the window gets it
end
ns.VendorList.Toggle = function() toggled = toggled + 1 end
C_ContentTracking = { GetCollectableSourceTrackingEnabled = function() return trackingOn end }
GetCategoryList = function() return {} end   -- no achievements: every achievement need is unchecked

local function counts(loading)
    return { entries = 10, missing = 5, atVendor = 3, other = 1, loading = loading or 0, failed = 0, complete = 0,
             byTarget = 3, byDecor = 0, unconfirmed = 0 }
end
local PREFIX = "|cff1786c5Decor Scout:|r "

test("opening searches once and asks for the calendar", function()
    ns.OnShow()
    runTimers()
    eq(searches, 1, "searches")
    eq(calendarOpened, 1, "calendar asked for, for the holiday vendors")
end)

test("while vendor data still loads it searches again, three times at most", function()
    ns.OnShow()
    finish({}, counts(5))
    eq(timers[1].seconds, 2, "two seconds later")
    for _ = 1, 5 do
        runTimers()
        finish({}, counts(5))
    end
    eq(searches, 4, "first search and three more")
end)

test("when nothing loads it does not search again", function()
    ns.OnShow()
    finish({}, counts(0))
    runTimers()
    eq(searches, 1, "searches")
end)

test("a finished search is shown once more with the names that arrived since, without a new search", function()
    quests[5] = {}
    ns.OnShow()
    finish({ { name = "Jorid", zone = "", items = { { decorID = 1, name = "Chair", needs = { { "quest", 5 } }, costs = {},
        factions = {}, achievements = {}, unchecked = {}, found = true } } } }, counts(0))
    eq(handed.reason, "Requires quest: 5", "the game has no name yet")
    quests[5].name = "A Quest"
    eq(timers[1].seconds, 2, "two seconds later")
    eq(runTimers(), 1, "one more look")
    eq(handed.reason, "Requires quest: A Quest", "the name")
    eq(searches, 1, "searches")
end)

test("closing the window drops the second look", function()
    ns.OnShow()
    finish({}, counts(0))
    ns.OnHide()
    eq(runTimers(), 0, "nothing runs any more")
end)

test("closing drops the waiting search", function()
    ns.OnShow()
    finish({}, counts(5))
    ns.OnHide()
    runTimers()
    eq(searches, 1, "searches")
    eq(stopped, 1, "the catalog walk stops as well")
end)

test("Search again replaces the waiting search", function()
    ns.OnShow()
    finish({}, counts(5))
    ns.Rescan()
    runTimers()
    eq(searches, 2, "the waiting search did not run as well")
end)

test("Search again allows three more tries", function()
    ns.OnShow()
    for _ = 1, 4 do
        finish({}, counts(5))
        runTimers()
    end
    eq(searches, 4, "tries used up")
    ns.Rescan()
    finish({}, counts(5))
    runTimers()
    eq(searches, 6, "tries again")
end)

test("opening the window again allows three more tries", function()
    ns.OnShow()
    for _ = 1, 4 do
        finish({}, counts(5))
        runTimers()
    end
    eq(searches, 4, "tries used up")
    ns.OnHide()
    ns.OnShow()
    for _ = 1, 4 do
        finish({}, counts(5))
        runTimers()
    end
    eq(searches, 8, "the second opening: one search and three more")
end)

test("the status line counts vendors, decor and what still loads", function()
    ns.OnShow()
    finish({ { name = "Jorid", zone = "Dornogal", items = {} } }, counts(2))
    eq(statuses[#statuses], "Vendors: 1, missing decor: 3, still loading: 2.", "status")
end)

test("the status line shows the search's progress, and no loading part when nothing loads", function()
    ns.OnShow()
    progress(100, 250)
    eq(statuses[#statuses], "Searching the catalog... 40%", "progress")
    finish({ { name = "Jorid", zone = "Dornogal", items = {} } }, counts(0))
    eq(statuses[#statuses], "Vendors: 1, missing decor: 3.", "status")
end)

test("an empty list says what it is for", function()
    ns.OnShow()
    finish({}, counts(0))
    eq(empty, ns.L.EMPTY)
end)

test("no answer from the catalog is shown", function()
    ns.OnShow()
    finish(nil, nil)
    eq(statuses[#statuses], "The Decor Catalog did not answer. Try again in a moment.", "status")
end)

test("/decorscout opens, /decorscout debug reports, anything else explains", function()
    eq(SLASH_DECORSCOUT1, "/decorscout", "slash command")
    eq(SLASH_DECORSCOUT2, nil, "no second: with two add-ons on one command the game picks either")
    SlashCmdList.DECORSCOUT("")
    eq(toggled, 1, "toggled")
    SlashCmdList.DECORSCOUT("  DEBUG ")
    eq(#printed, 2, "two debug lines")
    ok(printed[1]:find("Tracking yes, TomTom no.", 1, true), "debug line")
    SlashCmdList.DECORSCOUT("what")
    ok(printed[3]:find("/decorscout opens the list.", 1, true), "help")
end)

-- What the game does with a typed command: it reads SlashCmdList into hash_SlashCmdList and looks there.
local function typed(command)
    for key, run in pairs(SlashCmdList) do
        local i = 1
        while _G["SLASH_" .. key .. i] do
            hash_SlashCmdList[_G["SLASH_" .. key .. i]:upper()] = run
            i = i + 1
        end
    end
    local run = hash_SlashCmdList[command:upper()]
    ok(run, command .. " is known")
    run("")
end

test("/hv opens the list as well, unless another add-on has that command", function()
    typed("/hv")
    eq(toggled, 1, "ours while nobody else has it")
    local theirs = 0
    SLASH_ANOTHER1, SlashCmdList.ANOTHER = "/hv", function() theirs = theirs + 1 end
    typed("/hv")
    eq(theirs, 1, "theirs")
    eq(toggled, 1, "ours stays shut")
    typed("/decorscout")
    eq(toggled, 2, "/decorscout is ours all the same")
end)

test("a search that answers twice leaves one waiting search, and closing drops it", function()
    ns.OnShow()
    local onDone = finish
    onDone({}, counts(5))
    onDone({}, counts(5))
    ns.OnHide()
    runTimers()
    eq(searches, 1, "nothing searched after closing")
end)

test("/decorscout debug counts every need it could not check", function()
    ns.OnShow()
    finish({ { name = "Jorid", zone = "", items = { { decorID = 1, name = "Chair", needs = { { "other" } }, costs = {},
        factions = {}, achievements = { { name = "Explorer" } }, unchecked = { "Quest: A Quest" },
        holiday = { ids = {}, icons = {} }, found = true } } } }, counts(0))
    SlashCmdList.DECORSCOUT("debug")
    ok(printed[1]:find("unchecked needs 4.", 1, true), printed[1])
end)

test("the add-on button next to the minimap opens the list", function()
    DecorScout_OnCompartmentClick("decor-scout", "LeftButton")
    eq(toggled, 1, "toggled")
end)

test("/decorscout debug prints every count in its place", function()
    ns.OnShow()
    finish({ { name = "Jorid", zone = "", items = { { decorID = 1, name = "Chair", needs = {}, costs = {}, factions = {},
        achievements = {}, unchecked = {}, found = false }, { decorID = 2, name = "Lamp", needs = {}, costs = {},
        factions = {}, achievements = {}, unchecked = {}, found = true } } } },
        { entries = 10, missing = 9, atVendor = 8, other = 7, loading = 6, failed = 5, complete = 4,
          byTarget = 3, byDecor = 2, unconfirmed = 1 })
    SlashCmdList.DECORSCOUT("debug")
    eq(printed[1], PREFIX .. "Catalog 10, missing 9, at vendors 8, elsewhere 7, loading 6, unreadable 5. "
        .. "Vendors 1, price unread 1, unchecked needs 0. Tracking yes, TomTom no.", "counts")
    eq(printed[2], PREFIX .. "Vendor lookup: 3 by target, 2 by decor, 1 unconfirmed.", "lookups")
end)

test("a single unreadable catalog entry shows in the status line", function()
    ns.OnShow()
    local c = counts(0)
    c.failed, c.complete = 1, 2   -- what could not be read may be missing at those vendors
    finish({}, c)
    eq(statuses[#statuses], "Vendors: 0, missing decor: 3. Unreadable catalog entries: 1.", "status")
end)

test("the status line counts the vendors where the player owns everything", function()
    ns.OnShow()
    local c = counts(2)
    c.complete = 1
    finish({}, c)
    eq(statuses[#statuses], "Vendors: 0, missing decor: 3, still loading: 2. "
        .. "Vendors where you own everything: 1.", "status")
end)

test("without housing in the game the status says so and nothing is searched", function()
    ns.Scanner.IsAvailable = function() return false end
    ns.OnShow()
    runTimers()
    eq(searches, 0, "searches")
    eq(statuses[#statuses], "Housing is not available in this game version.", "status")
end)

test("a search starts at 0%, and the window gets the list checked and in reading order", function()
    ns.OnShow()
    eq(statuses[1], "Searching the catalog... 0%", "status at the start")
    finish({ { name = "Ann", zone = "Valdrakken", items = {} }, { name = "Zed", zone = "Dornogal", items = {} },
             { name = "Ann", zone = "Dornogal", items = {} } }, counts(0))
    eq(handed.name, "Ann", "in reading order")
    eq(handed.zone, "Dornogal", "one name in two zones: by zone")
    eq(handed.buyable, 0, "checked before it is shown")
end)

test("/decorscout debug says when tracking is off and TomTom is loaded, and names the first error", function()
    TomTom, trackingOn = {}, false
    ns.OnShow()
    local c = counts(0)
    c.error = "Scanner.lua:54: broken entry"
    finish({}, c)
    SlashCmdList.DECORSCOUT("debug")
    ok(printed[1]:find("Tracking no, TomTom yes.", 1, true), printed[1])
    eq(printed[3], "|cff1786c5Decor Scout:|r First error: Scanner.lua:54: broken entry", "the first error")
end)

test("the chat prefix takes the colon as the client's language writes it", function()
    HEADER_COLON = "\194\160:"   -- French: a no-break space before the colon
    ns.Print("Hello")
    eq(printed[1], "|cff1786c5Decor Scout\194\160:|r Hello", "French")
end)

test("/decorscout debug before any search prints zeros", function()
    SlashCmdList.DECORSCOUT("debug")
    eq(printed[1], PREFIX .. "Catalog 0, missing 0, at vendors 0, elsewhere 0, loading 0, unreadable 0. "
        .. "Vendors 0, price unread 0, unchecked needs 0. Tracking yes, TomTom no.", "counts")
    eq(printed[2], PREFIX .. "Vendor lookup: 0 by target, 0 by decor, 0 unconfirmed.", "lookups")
end)

test("a single decor still loading shows in the status line and is searched for again", function()
    ns.OnShow()
    finish({ { name = "Jorid", zone = "Dornogal", items = {} } }, counts(1))
    eq(statuses[#statuses], "Vendors: 1, missing decor: 3, still loading: 1.", "status")
    runTimers()
    eq(searches, 2, "searched again")
end)

test("a search that answers twice uses up one try, not two", function()
    ns.OnShow()
    finish({}, counts(5))
    finish({}, counts(5))
    for _ = 1, 5 do
        runTimers()
        finish({}, counts(5))
    end
    eq(searches, 4, "first search and three more")
end)
