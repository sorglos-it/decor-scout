-- housing-vendors / tests/test_Waypoint.lua
-- From a vendor to a TomTom waypoint, or to the game's own navigation.
local _, ns = ...
local W = ns.Waypoint
local RESULT = Enum.ContentTrackingResult

Enum.ContentTrackingError = { Untrackable = 0, MaxTracked = 1, AlreadyTracked = 2 }
Enum.ContentTrackingStopType = { Invalidated = 0, Collected = 1, Manual = 2 }
CONTENT_TRACKING_MAXTRACKED_ERROR_TEXT = "The tracking limit has been reached"
CONTENT_TRACKING_UNTRACKABLE_ERROR_TEXT = "This item can't be tracked"

local SPOTS = { [1] = { x = 0.5, y = 0.25 }, [2] = { x = 0.4, y = 0.6 } }
local answers = { map = { RESULT.Success, 2339 }, listed = RESULT.Success }
tracked, started, stopped, guided, mapAsked = {}, {}, {}, nil, 0
C_ContentTracking = {
    IsTracking = function(kind, id)
        eq(kind, Enum.ContentTrackingType.Decor, "kind")
        return tracked[id] == true
    end,
    StartTracking = function(kind, id)
        eq(kind, Enum.ContentTrackingType.Decor, "kind")
        if answers.refuse then return answers.refuse end
        tracked[id] = true
        started[#started + 1] = id
    end,
    StopTracking = function(kind, id, how)
        eq(kind, Enum.ContentTrackingType.Decor, "kind")
        eq(how, Enum.ContentTrackingStopType.Manual, "how")
        tracked[id] = nil
        stopped[#stopped + 1] = id
    end,
    GetBestMapForTrackable = function(kind, id, ignoreWaypoint)
        eq(kind, Enum.ContentTrackingType.Decor, "kind")
        ok(ignoreWaypoint, "asks for the vendor's own map")
        mapAsked = mapAsked + 1
        if not tracked[id] then return RESULT.Failure end   -- only the decor the test tracks has a map
        return answers.map[1], answers.map[2]
    end,
    -- as in the game, only tracked decor is on the map; a spot that is no stop on the way has waypointText ""
    GetTrackablesOnMap = function(kind, mapID)
        eq(kind, Enum.ContentTrackingType.Decor, "kind")
        eq(mapID, answers.map[2], "map")
        local list = {}
        for id, spot in pairs(SPOTS) do
            if tracked[id] then list[#list + 1] = { trackableID = id, x = spot.x, y = spot.y, waypointText = spot.via or "" } end
        end
        return answers.listed, list
    end,
}
-- the game's navigation leads to guided, of the kind guidedKind (decor when not set)
C_SuperTrack = {
    SetSuperTrackedContent = function(kind, id) guidedKind, guided = kind, id end,
    GetSuperTrackedContent = function()
        if guided then return guidedKind or Enum.ContentTrackingType.Decor, guided end
    end,
    ClearSuperTrackedContent = function() guidedKind, guided = nil, nil end,
}

local vendor = { name = "Jorid", zone = "Dornogal" }
local PREFIX = "|cff1786c5Missing Decor Vendors:|r "

local function withTomTom()
    TomTom = { added = {}, removed = {} }
    function TomTom:AddWaypoint(mapID, x, y, options)
        self.added[#self.added + 1] = { mapID = mapID, x = x, y = y, options = options }
        return #self.added
    end
    function TomTom:RemoveWaypoint(uid) self.removed[#self.removed + 1] = uid end
end

test("a click tracks the decor and gives its vendor's spot to TomTom", function()
    withTomTom()
    W.Go(vendor, 1)
    eq(started[1], 1, "tracked")
    local waypoint = TomTom.added[1]
    eq(waypoint.mapID, 2339, "map")
    eq(waypoint.x, 0.5, "x")
    eq(waypoint.y, 0.25, "y")
    eq(waypoint.options.title, "Jorid", "title")
    eq(waypoint.options.from, "Missing Decor Vendors", "from")
    eq(waypoint.options.crazy, true, "TomTom's arrow")
    eq(waypoint.options.minimap, true, "on the minimap")
    eq(waypoint.options.world, true, "on the world map")
    eq(waypoint.options.persistent, false, "not kept past logout: after /reload the add-on could not take it away")
    eq(guided, 1, "the game's navigation leads too, also where TomTom's arrow cannot")
    eq(printed[1], PREFIX .. "Waypoint set: Jorid (Dornogal).", "message")
end)

test("the next waypoint replaces the previous one", function()
    withTomTom()
    W.Go(vendor, 1)
    W.Go(vendor, 1)
    eq(#TomTom.added, 2, "added")
    eq(TomTom.removed[1], 1, "previous removed")
    eq(#started, 1, "tracked once")
end)

test("without TomTom the game's own navigation leads the way", function()
    W.Go(vendor, 1)
    eq(guided, 1, "guided")
    eq(tracked[1], true, "tracked")
    eq(mapAsked, 0, "no spot needed")
    eq(printed[1], PREFIX .. "The game leads you to Jorid (Dornogal) if it knows the way.", "message")
end)

test("a pending map is asked again, then the game's navigation takes over", function()
    withTomTom()
    answers.map = { RESULT.DataPending }
    W.Go(vendor, 1)
    eq(timers[1].seconds, 0.5, "asked again after half a second")
    runTimers()
    eq(mapAsked, 7, "first try and six more")
    eq(#TomTom.added, 0, "no TomTom waypoint")
    eq(guided, 1, "guided")
end)

test("a pending list is asked again until the spot arrives", function()
    withTomTom()
    answers.listed = RESULT.DataPending
    local spot = SPOTS[1]
    SPOTS[1] = nil
    W.Go(vendor, 1)
    eq(#TomTom.added, 0, "not yet")
    SPOTS[1] = spot
    runTimers()
    eq(#TomTom.added, 1, "placed once the spot arrived")
end)

test("no spot on the vendor's map hands over to the game's navigation", function()
    withTomTom()
    answers.listed = RESULT.Failure
    SPOTS[1] = nil
    W.Go(vendor, 1)
    eq(mapAsked, 1, "not asked again")
    eq(#TomTom.added, 0, "no TomTom waypoint")
    eq(guided, 1, "guided")
end)

test("the spot is the clicked decor's, not that of other tracked decor", function()
    withTomTom()
    tracked[1] = true
    W.Go(vendor, 2)
    eq(TomTom.added[1].x, 0.4, "x of the clicked decor")
    eq(TomTom.added[1].y, 0.6, "y of the clicked decor")
end)

test("the next click lets go of the decor tracked for the last one, never of the player's own", function()
    tracked[5] = true
    W.Go(vendor, 5)
    eq(#started, 0, "already tracked")
    W.Go(vendor, 1)
    eq(#stopped, 0, "the player's decor stays")
    W.Go(vendor, 2)
    eq(stopped[1], 1, "the add-on's decor is let go")
    eq(tracked[5], true, "still the player's")
    eq(guided, 2, "guided to the newest")
end)

test("a decor the player stopped tracking is not stopped again", function()
    W.Go(vendor, 1)
    tracked[1] = nil
    W.Go(vendor, 2)
    eq(#stopped, 0, "nothing to let go")
end)

test("letting go also ends the game's guidance to it", function()
    W.Go(vendor, 1)
    eq(guided, 1, "guided")
    answers.refuse = Enum.ContentTrackingError.MaxTracked
    W.Go(vendor, 2)
    eq(stopped[1], 1, "let go")
    eq(guided, nil, "no guidance to a decor that is no longer tracked")
end)

test("clicking the same vendor twice keeps its decor ours, so the next vendor lets go of it", function()
    W.Go(vendor, 1)
    guided = nil   -- the player turned the game's guidance elsewhere
    W.Go(vendor, 1)
    eq(#started, 1, "tracked once")
    eq(guided, 1, "the second click guides again")
    W.Go(vendor, 2)
    eq(stopped[1], 1, "the add-on's decor is let go")
end)

test("a stop on the way, such as a portal, is no spot for TomTom", function()
    withTomTom()
    SPOTS[1].via = "Portal to Dornogal"
    W.Go(vendor, 1)
    eq(#TomTom.added, 0, "no TomTom waypoint at the portal")
    eq(guided, 1, "guided")
    eq(printed[1], PREFIX .. "The game leads you to Jorid (Dornogal) if it knows the way.", "message")
end)

test("a decor the game will not track sends nowhere and says why", function()
    withTomTom()
    answers.refuse = Enum.ContentTrackingError.MaxTracked
    W.Go(vendor, 1)
    answers.refuse = Enum.ContentTrackingError.Untrackable
    W.Go(vendor, 2)
    eq(#TomTom.added, 0, "no waypoint")
    eq(guided, nil, "no guidance")
    eq(printed[1], PREFIX .. "No waypoint. The tracking limit has been reached", "limit")
    eq(printed[2], PREFIX .. "No waypoint. This item can't be tracked", "untrackable")
end)

test("a decor the game reports as already tracked still gets the way and stays tracked", function()
    answers.refuse = Enum.ContentTrackingError.AlreadyTracked
    W.Go(vendor, 1)
    eq(guided, 1, "guided")
    answers.refuse = nil
    W.Go(vendor, 2)
    eq(#stopped, 0, "not the add-on's to let go")
end)

test("the retry of an older click does not move the waypoint of a newer one", function()
    withTomTom()
    answers.map = { RESULT.DataPending }
    W.Go({ name = "Old", zone = "Dornogal" }, 1)
    answers.map = { RESULT.Success, 2339 }
    W.Go(vendor, 2)
    runTimers()
    eq(#TomTom.added, 1, "only the newer click placed one")
    eq(TomTom.added[1].options.title, "Jorid", "newer vendor")
    eq(guided, 2, "the game leads to the newer vendor")
    eq(#printed, 1, "one message")
end)

test("a click that sends nowhere takes the waypoint, decor and guidance of the last one away", function()
    withTomTom()
    W.Go(vendor, 1)
    W.Stop()
    eq(TomTom.removed[1], 1, "TomTom's waypoint is gone")
    eq(stopped[1], 1, "the add-on's decor is let go")
    eq(guided, nil, "no guidance left")
end)

test("a click that sends nowhere stops the retry of an earlier click", function()
    withTomTom()
    answers.map = { RESULT.DataPending }
    W.Go(vendor, 1)
    W.Stop()
    answers.map = { RESULT.Success, 2339 }
    runTimers()
    eq(#TomTom.added, 0, "no waypoint arrives late")
    eq(#printed, 0, "nothing said")
end)

test("a click that sends nowhere leaves decor the player tracks alone", function()
    tracked[2], guided = true, 2
    W.Stop()
    eq(#stopped, 0, "not the add-on's to let go")
    eq(guided, 2, "the player's guidance stays")
end)

test("a click that sends nowhere ends the guidance the add-on set to decor the player tracks", function()
    withTomTom()
    tracked[1] = true   -- as a Shift-click in the catalog leaves it
    W.Go(vendor, 1)
    eq(guided, 1, "guided")
    W.Stop()
    eq(guided, nil, "the add-on's guidance is gone")
    eq(tracked[1], true, "the player's decor stays tracked")
    eq(#stopped, 0, "not the add-on's to let go")
    eq(TomTom.removed[1], 1, "TomTom's waypoint is gone")
end)

test("a refused click ends the guidance the add-on set to decor the player tracks", function()
    tracked[1] = true
    W.Go(vendor, 1)
    answers.refuse = Enum.ContentTrackingError.MaxTracked
    W.Go(vendor, 2)
    eq(guided, nil, "no guidance left")
    eq(tracked[1], true, "the player's decor stays tracked")
end)

test("a click that sends nowhere ends the guidance to decor the player stopped tracking", function()
    W.Go(vendor, 1)
    tracked[1] = nil   -- the game may keep guiding there
    W.Stop()
    eq(guided, nil, "no guidance left")
    eq(#stopped, 0, "nothing to let go")
end)

test("guidance the player sets stays theirs, before a click or after the add-on let go", function()
    tracked[2], guided = true, 2
    W.Go(vendor, 2)
    W.Stop()
    eq(guided, 2, "set before the click")
    W.Go(vendor, 1)
    W.Stop()
    eq(guided, nil, "the add-on's guidance to decor 1 ends, though the player followed decor 2 before")
    guided = 1   -- the player follows decor 1 now
    W.Stop()
    eq(guided, 1, "set after the add-on let go")
end)

test("a later click whose spot is a stop on the way takes TomTom off the previous vendor", function()
    withTomTom()
    W.Go({ name = "Old", zone = "Dornogal" }, 1)
    SPOTS[2].via = "Portal to Dornogal"
    W.Go(vendor, 2)
    eq(guided, 2, "the game leads to the new vendor")
    eq(printed[2], PREFIX .. "The game leads you to Jorid (Dornogal) if it knows the way.", "message")
    eq(TomTom.removed[1], 1, "TomTom's waypoint to Old is gone")
end)

test("a later click whose spot never arrives takes TomTom off the previous vendor", function()
    withTomTom()
    W.Go({ name = "Old", zone = "Dornogal" }, 1)
    answers.map = { RESULT.DataPending }
    W.Go(vendor, 2)
    runTimers()
    eq(guided, 2, "the game leads to the new vendor")
    eq(TomTom.removed[1], 1, "TomTom's waypoint to Old is gone")
end)

test("a refused click takes TomTom off the previous vendor too, and only once", function()
    withTomTom()
    W.Go({ name = "Old", zone = "Dornogal" }, 1)
    answers.refuse = Enum.ContentTrackingError.Untrackable
    W.Go(vendor, 2)
    eq(guided, nil, "the old guidance ended")
    eq(printed[2], PREFIX .. "No waypoint. This item can't be tracked", "message")
    eq(TomTom.removed[1], 1, "TomTom's waypoint to Old is gone")
    answers.refuse = nil
    W.Go(vendor, 1)
    eq(#TomTom.removed, 1, "nothing is removed twice")
    eq(#TomTom.added, 2, "the next click sets a new one")
end)

test("guidance the player moves to other decor after a click stays theirs", function()
    tracked[2] = true
    W.Go(vendor, 1)
    guided = 2   -- the player follows decor 2 now
    W.Stop()
    eq(guided, 2, "the player's guidance stays")
end)

test("a second click on the same decor keeps the guidance the add-on's", function()
    W.Go(vendor, 1)
    W.Go(vendor, 1)
    W.Stop()
    eq(guided, nil, "the add-on's decor: no arrow after no")
    tracked[2] = true
    W.Go(vendor, 2)
    W.Go(vendor, 2)
    W.Stop()
    eq(guided, nil, "decor the player tracks: no arrow after no")
end)

test("guidance to other content of the same number is no decor's", function()
    local kinds = Enum.ContentTrackingType
    guidedKind, guided = kinds.Appearance, 1   -- the player follows an appearance
    W.Go(vendor, 1)
    W.Stop()
    eq(guided, nil, "the add-on's guidance to decor 1 ends")
    W.Go(vendor, 1)
    guidedKind, guided = kinds.Achievement, 1   -- the player follows an achievement now
    W.Stop()
    eq(guided, 1, "the player's achievement stays")
end)

test("decor the player tracks again after the add-on let go of it stays tracked", function()
    W.Go(vendor, 1)
    W.Stop()
    tracked[1] = true   -- the player tracks decor 1 with a Shift-click in the catalog
    W.Go(vendor, 2)
    eq(tracked[1], true, "the player's decor stays tracked")
    eq(#stopped, 1, "only the add-on's own decor was let go")
end)

test("a refused click leaves guidance the player set alone", function()
    W.Go(vendor, 1)
    tracked[2], guided = true, 2   -- the player tracks and follows decor 2 now
    answers.refuse = Enum.ContentTrackingError.MaxTracked
    W.Go(vendor, 3)
    eq(guided, 2, "the player's guidance stays")
end)

test("a vendor whose zone the game did not give is named without brackets", function()
    local nowhere = { name = "Jorid", zone = "" }
    W.Go(nowhere, 1)
    eq(printed[1], PREFIX .. "The game leads you to Jorid if it knows the way.", "the game's navigation")
    withTomTom()
    W.Go(nowhere, 2)
    eq(printed[2], PREFIX .. "Waypoint set: Jorid.", "TomTom")
end)

test("no map for the decor, a failure with one, or a success without one, gives TomTom nothing", function()
    for _, answer in ipairs({ { RESULT.Failure }, { RESULT.Failure, 2339 }, { RESULT.Success, nil } }) do
        withTomTom()
        answers.map = answer
        W.Go(vendor, 1)
        eq(#TomTom.added, 0, "no TomTom waypoint")
        eq(printed[#printed], PREFIX .. "The game leads you to Jorid (Dornogal) if it knows the way.", "message")
    end
end)

test("a TomTom stand-in without RemoveWaypoint gets its waypoints, and nothing fails", function()
    TomTom = { added = 0 }   -- other add-ons may make a TomTom table that has only AddWaypoint
    function TomTom:AddWaypoint() self.added = self.added + 1; return {} end
    W.Go(vendor, 1)
    W.Go(vendor, 1)
    W.Stop()
    eq(TomTom.added, 2, "added")
    eq(printed[2], PREFIX .. "Waypoint set: Jorid (Dornogal).", "message")
end)

test("a TomTom stand-in without AddWaypoint leaves the way to the game", function()
    TomTom = {}
    W.Go(vendor, 1)
    eq(guided, 1, "guided")
    eq(mapAsked, 0, "no spot needed")
    eq(printed[1], PREFIX .. "The game leads you to Jorid (Dornogal) if it knows the way.", "message")
end)

test("after a click that sends nowhere, the retry of the click before it stays stopped", function()
    withTomTom()
    answers.map = { RESULT.DataPending }
    W.Go({ name = "Old", zone = "Dornogal" }, 1)
    W.Stop()
    answers.map = { RESULT.Success, 2339 }
    W.Go(vendor, 2)
    runTimers()
    eq(#TomTom.added, 1, "only the newest click placed one")
    eq(#TomTom.removed, 0, "the newest waypoint stays")
    eq(#printed, 1, "one message")
end)

test("a click tracks its decor again when the player stopped tracking it", function()
    W.Go(vendor, 1)
    tracked[1] = nil   -- the player stopped tracking it
    W.Go(vendor, 1)
    eq(tracked[1], true, "tracked again")
end)

test("a click to decor the player tracks lets go of the decor the add-on tracked", function()
    W.Go(vendor, 1)
    tracked[5] = true   -- the player tracks decor 5
    W.Go(vendor, 5)
    eq(tracked[1], nil, "the add-on's decor is let go")
    eq(tracked[5], true, "the player's stays")
end)

-- Vendors the list names in place of the game's pick. The add-on finds them by the texts of decor they sell.
local function part(vendorName, zones)
    local lines = "|cFFFFD200Vendor: |r" .. vendorName
    for _, zone in ipairs(zones) do lines = lines .. "|n|cFFFFD200Zone: |r" .. zone end
    return lines .. "|n|cFFFFD200Cost: |r5|Hcurrency:3363|h|T1:0|t|h"
end
local TEXTS = {
    [81] = part("Gronthul", { "Razorwind Shores" }) .. "|n|n" .. part("\"High Tides\" Ren", { "Founder's Point" }),
    [1693] = part("Second Chair Pawdo", { "Dornogal", "Stormwind City", "Orgrimmar" }),
    [9419] = part("Hesta Forlath", { "Founder's Point" }),
}
C_HousingCatalog = { GetCatalogEntryInfoByRecordID = function(kind, id)
    eq(kind, Enum.HousingCatalogEntryType.Decor, "kind")
    return TEXTS[id] and { sourceText = TEXTS[id] } or nil   -- the catalog may not know a decor
end }
local REN = { name = "\"High Tides\" Ren", zone = "Founder's Point" }
local GRONTHUL = { name = "Gronthul", zone = "Razorwind Shores" }

local function spotOf(waypoint) return ("%d %.3f %.3f"):format(waypoint.mapID, waypoint.x, waypoint.y) end

test("a vendor the game does not name gets its spot from the add-on, on either side", function()
    withTomTom()
    W.GoToSpot(REN)
    eq(spotOf(TomTom.added[1]), "2352 0.624 0.801", "Alliance")
    eq(TomTom.added[1].options.title, "\"High Tides\" Ren", "title")
    eq(printed[1], PREFIX .. "Waypoint set: \"High Tides\" Ren (Founder's Point).", "message")
    UnitFactionGroup = function() return "Horde", "Horde" end
    W.GoToSpot(GRONTHUL)
    eq(spotOf(TomTom.added[2]), "2351 0.541 0.591", "Horde")
    eq(TomTom.removed[1], 1, "in place of the last waypoint")
    eq(#started, 0, "nothing is tracked: that would lead to the vendor the game names")
    eq(guided, nil, "nor guided to")
end)

test("a spot without TomTom, or with a stand-in that takes no waypoints, is said in chat", function()
    W.GoToSpot(REN)
    TomTom = {}
    W.GoToSpot(REN)
    for i = 1, 2 do eq(printed[i], PREFIX .. "\"High Tides\" Ren (Founder's Point): 62.4, 80.1", "message") end
end)

test("a vendor whose spot the add-on does not know either gets no waypoint, and the last one is gone", function()
    withTomTom()
    W.Go(vendor, 1)
    W.GoToSpot({ name = "Somebody", zone = "Founder's Point" })
    eq(#TomTom.added, 1, "no new waypoint")
    eq(TomTom.removed[1], 1, "the last one is gone")
    eq(printed[2], PREFIX .. "No waypoint. Somebody (Founder's Point)", "message")
end)

test("a vendor with a spot in the text's zones but for one side only is none for the other", function()
    TEXTS[9419] = part("Hesta Forlath", { "Razorwind Shores" })
    UnitFactionGroup = function() return "Horde", "Horde" end
    W.GoToSpot({ name = "Hesta Forlath", zone = "Razorwind Shores" })
    eq(printed[1], PREFIX .. "No waypoint. Hesta Forlath (Razorwind Shores)", "message")
end)

test("the way to such a vendor ends what the last click started", function()
    withTomTom()
    W.Go(vendor, 1)
    W.GoToSpot(REN)
    eq(stopped[1], 1, "the decor is let go")
    eq(guided, nil, "no guidance to the last vendor")
    eq(TomTom.removed[1], 1, "nor its waypoint")
    eq(#TomTom.added, 2, "the new one is set")
end)

test("the retry of an older click does not move the waypoint to such a vendor", function()
    withTomTom()
    answers.map = { RESULT.DataPending }
    W.Go(vendor, 1)
    answers.map = { RESULT.Success, 2339 }
    W.GoToSpot(REN)
    runTimers()
    eq(#TomTom.added, 1, "one waypoint")
    eq(TomTom.added[1].options.title, "\"High Tides\" Ren", "to the newer vendor")
    eq(#TomTom.removed, 0, "and it stays")
    eq(#printed, 1, "one message")
end)

test("the click after such a vendor takes its waypoint away", function()
    withTomTom()
    W.GoToSpot(REN)
    W.Go(vendor, 1)
    eq(TomTom.removed[1], 1, "removed")
end)

test("a vendor the game gives no spot for gets the add-on's, when it has one", function()
    withTomTom()
    answers.map = { RESULT.Failure }
    W.Go(REN, 1)
    eq(spotOf(TomTom.added[1]), "2352 0.624 0.801", "spot")
    eq(guided, 1, "the game's navigation leads too")
    eq(printed[1], PREFIX .. "Waypoint set: \"High Tides\" Ren (Founder's Point).", "message")
    W.Go({ name = "Second Chair Pawdo", zone = "Stormwind City" }, 1)
    eq(spotOf(TomTom.added[2]), "84 0.561 0.770", "of several places, the one asked for")
    W.Go({ name = "Second Chair Pawdo", zone = "Dornogal" }, 1)
    eq(#TomTom.added, 2, "the same vendor in another zone stands elsewhere")
    eq(printed[3], PREFIX .. "The game leads you to Second Chair Pawdo (Dornogal) if it knows the way.", "message")
end)

test("a spot on another map than the vendor's is another vendor's: the add-on's own counts, and the game's way ends", function()
    withTomTom()
    W.Go(REN, 1)   -- the game gives a spot on map 2339
    eq(#TomTom.added, 1, "one waypoint")
    eq(spotOf(TomTom.added[1]), "2352 0.624 0.801", "where the clicked vendor stands")
    eq(stopped[1], 1, "the decor is let go")
    eq(guided, nil, "no guidance to the other vendor")
    eq(#printed, 1, "one message")
end)

test("the game's spot on the vendor's own map comes before the add-on's", function()
    withTomTom()
    answers.map = { RESULT.Success, 2352 }
    W.Go(REN, 1)
    eq(spotOf(TomTom.added[1]), "2352 0.500 0.250", "the game's")
    eq(guided, 1, "guided")
end)

test("a vendor whose name the texts write in two ways is the same one", function()
    withTomTom()   -- as French texts do: Shon'ja with either apostrophe, Capitaine and capitaine
    W.GoToSpot({ name = "\226\128\156High tides\226\128\157 Ren", zone = "Founder's Point" })
    eq(spotOf(TomTom.added[1]), "2352 0.624 0.801", "spot")
end)
