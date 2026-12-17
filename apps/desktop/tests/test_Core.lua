-- housing-vendors / tests/test_Core.lua
-- When the add-on searches, when it searches again by itself, and the slash command.
local _, ns = ...

searches, toggled, finish = 0, 0, nil
local statuses = {}
ns.Scanner.IsAvailable = function() return true end
ns.Scanner.Start = function(_, onDone) searches = searches + 1; finish = onDone end
ns.Scanner.Stop = function() end
ns.VendorList.SetStatus = function(text) statuses[#statuses + 1] = text end
ns.VendorList.SetVendors = function() end
ns.VendorList.Toggle = function() toggled = toggled + 1 end
C_ContentTracking = { GetCollectableSourceTrackingEnabled = function() return true end }
GetCategoryList = function() return {} end   -- no achievements: every achievement need is unchecked

local function counts(loading)
    return { entries = 10, missing = 5, atVendor = 3, other = 1, loading = loading or 0, failed = 0,
             byTarget = 3, byDecor = 0, unconfirmed = 0 }
end

test("opening searches once and asks for the calendar", function()
    ns.OnShow()
    runTimers()
    eq(searches, 1, "searches")
    eq(calendarOpened, 1, "calendar asked for, for the holiday vendors")
end)

test("while vendor data still loads it searches again, three times at most", function()
    ns.OnShow()
    finish({}, counts(5))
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

test("closing drops the waiting search", function()
    ns.OnShow()
    finish({}, counts(5))
    ns.OnHide()
    runTimers()
    eq(searches, 1, "searches")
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

test("the status line counts vendors, decor and what still loads", function()
    ns.OnShow()
    finish({ { name = "Jorid", zone = "Dornogal", items = {} } }, counts(2))
    eq(statuses[#statuses], "Vendors: 1, missing decor: 3, still loading: 2.", "status")
end)

test("no answer from the catalog is shown", function()
    ns.OnShow()
    finish(nil, nil)
    eq(statuses[#statuses], "The housing catalog did not answer. Try again in a moment.", "status")
end)

test("/hv opens, /hv debug reports, anything else explains", function()
    SlashCmdList.HOUSINGVENDORS("")
    eq(toggled, 1, "toggled")
    SlashCmdList.HOUSINGVENDORS("  DEBUG ")
    eq(#printed, 2, "two debug lines")
    ok(printed[1]:find("Tracking yes, TomTom no.", 1, true), "debug line")
    SlashCmdList.HOUSINGVENDORS("what")
    ok(printed[3]:find("/hv opens the list.", 1, true), "help")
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

test("/hv debug counts every need it could not check", function()
    ns.OnShow()
    finish({ { name = "Jorid", zone = "", items = { { decorID = 1, name = "Chair", costs = {}, factions = {},
        achievements = { { name = "Explorer" } }, unchecked = { "Quest: A Quest" },
        holiday = { ids = {}, icons = {} }, found = true } } } }, counts(0))
    SlashCmdList.HOUSINGVENDORS("debug")
    ok(printed[1]:find("unchecked needs 3.", 1, true), printed[1])
end)
