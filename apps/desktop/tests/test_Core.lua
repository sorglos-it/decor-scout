-- housing-vendors / tests/test_Core.lua
-- When the add-on searches again, when it only re-checks, and the slash command.
local _, ns = ...

local events
for _, frame in ipairs(frames) do
    if frame.scripts.OnEvent then events = frame end
end
local function fire(event, times)
    for _ = 1, times or 1 do events.scripts.OnEvent(events, event) end
end

searches, shown, toggled, finish = 0, 0, 0, nil
local statuses = {}
ns.Scanner.IsAvailable = function() return true end
ns.Scanner.Start = function(_, onDone) searches = searches + 1; finish = onDone end
ns.Scanner.Stop = function() end
ns.VendorList.SetStatus = function(text) statuses[#statuses + 1] = text end
ns.VendorList.SetVendors = function() shown = shown + 1 end
ns.VendorList.Toggle = function() toggled = toggled + 1 end
C_ContentTracking = { GetCollectableSourceTrackingEnabled = function() return true end }

local function counts(loading)
    return { entries = 10, missing = 5, atVendor = 3, other = 1, loading = loading or 0, failed = 0,
             byTarget = 3, byDecor = 0, unconfirmed = 0 }
end

test("opening searches once and listens", function()
    ns.OnShow()
    eq(searches, 1, "searches")
    ok(events.events.HOUSING_STORAGE_UPDATED, "listens to storage")
    ok(events.events.CURRENCY_DISPLAY_UPDATE, "listens to currencies")
end)

test("a burst of storage events searches once", function()
    ns.OnShow()
    fire("HOUSING_STORAGE_UPDATED", 5)
    runTimers()
    eq(searches, 2, "searches")
end)

test("currency and reputation events only check again", function()
    ns.OnShow()
    finish({}, counts())
    eq(shown, 1, "shown after the search")
    fire("CURRENCY_DISPLAY_UPDATE", 3)
    fire("UPDATE_FACTION")
    runTimers()
    eq(searches, 1, "searches")
    eq(shown, 2, "checked once")
end)

test("a waiting search covers a check, in either order", function()
    ns.OnShow()
    finish({}, counts())
    fire("CURRENCY_DISPLAY_UPDATE")
    fire("HOUSING_STORAGE_UPDATED")
    fire("BAG_UPDATE_DELAYED")
    runTimers()
    eq(searches, 2, "searches")
    eq(shown, 1, "no separate check")
end)

test("arriving vendor data searches again while some loads, three times at most", function()
    ns.OnShow()
    finish({}, counts(5))
    for _ = 1, 5 do
        fire("TRACKING_TARGET_INFO_UPDATE", 4)
        runTimers()
        finish({}, counts(5))
    end
    eq(searches, 4, "first search and three more")
end)

test("arriving vendor data is ignored when nothing loads", function()
    ns.OnShow()
    finish({}, counts(0))
    fire("TRACKING_TARGET_INFO_UPDATE")
    runTimers()
    eq(searches, 1, "searches")
end)

test("closing stops listening and drops a waiting action", function()
    ns.OnShow()
    fire("HOUSING_STORAGE_UPDATED")
    ns.OnHide()
    runTimers()
    eq(searches, 1, "searches")
    eq(next(events.events), nil, "listens to nothing")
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
