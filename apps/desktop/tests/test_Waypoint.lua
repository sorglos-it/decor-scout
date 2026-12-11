-- housing-vendors / tests/test_Waypoint.lua
-- From a vendor to a TomTom waypoint, or to the game's own map pin.
local _, ns = ...
local W = ns.Waypoint
local RESULT = Enum.ContentTrackingResult

local answers = { map = { RESULT.Success, 2339 }, spot = { RESULT.Success, { x = 0.5, y = 0.25 } } }
mapAsked = 0
C_ContentTracking = {
    GetBestMapForTrackable = function(kind, id, ignoreWaypoint)
        ok(ignoreWaypoint, "asks for the vendor's own map")
        mapAsked = mapAsked + 1
        return answers.map[1], answers.map[2]
    end,
    GetNextWaypointForTrackable = function(kind, id, mapID)
        eq(mapID, 2339, "map")
        return answers.spot[1], answers.spot[2]
    end,
}
pin, superTracked, openedMap = nil, nil, nil
C_Map = {
    CanSetUserWaypointOnMap = function() return true end,
    SetUserWaypoint = function(point) if pinRefused then return false end; pin = point; return true end,
}
UiMapPoint = { CreateFromCoordinates = function(mapID, x, y) return { mapID = mapID, x = x, y = y } end }
C_SuperTrack = { SetSuperTrackedUserWaypoint = function(on) superTracked = on end }
OpenWorldMap = function(mapID) openedMap = mapID end

local vendor = { name = "Jorid", zone = "Dornogal" }

local function withTomTom()
    TomTom = { added = {}, removed = {} }
    function TomTom:AddWaypoint(mapID, x, y, options)
        self.added[#self.added + 1] = { mapID = mapID, x = x, y = y, options = options }
        return #self.added
    end
    function TomTom:RemoveWaypoint(uid) self.removed[#self.removed + 1] = uid end
end

test("a known spot becomes a TomTom waypoint that replaces the previous one", function()
    withTomTom()
    W.Go(vendor, 1)
    W.Go(vendor, 1)
    eq(#TomTom.added, 2, "added")
    local last = TomTom.added[2]
    eq(last.mapID, 2339, "map")
    eq(last.x, 0.5, "x")
    eq(last.y, 0.25, "y")
    eq(last.options.title, "Jorid", "title")
    eq(TomTom.removed[1], 1, "previous removed")
    eq(printed[2], "|cff1786c5Housing Vendors:|r Waypoint set: Jorid (Dornogal).", "message")
end)

test("without TomTom the game's own map pin is set", function()
    W.Go(vendor, 1)
    eq(pin.mapID, 2339, "map")
    eq(pin.x, 0.5, "x")
    ok(superTracked, "pin tracked")
    ok(printed[1]:find("Map pin set", 1, true), "message")
end)

test("during combat the game's pin is left alone", function()
    InCombatLockdown = function() return true end
    W.Go(vendor, 1)
    eq(pin, nil, "pin")
    ok(printed[1]:find("Not possible during combat.", 1, true), "message")
end)

test("a pending answer is asked again, then given up", function()
    answers.map = { RESULT.DataPending }
    W.Go(vendor, 1)
    runTimers()
    eq(mapAsked, 7, "first try and six more")
    eq(openedMap, nil, "no map to open")
    ok(printed[1]:find("The exact spot of Jorid is unknown", 1, true), "message")
end)

test("without a spot the vendor's map opens", function()
    answers.spot = { RESULT.Failure }
    W.Go(vendor, 1)
    eq(openedMap, 2339, "map opened")
    eq(pin, nil, "no pin")
end)

test("a pin the game refuses is reported, not tracked", function()
    pinRefused = true
    W.Go(vendor, 1)
    eq(superTracked, nil, "not tracked")
    ok(printed[1]:find("This map takes no pin.", 1, true), "message")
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
end)
