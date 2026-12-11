-- ============================================================
-- housing-vendors / classes/Waypoint.lua
-- Turns a vendor into a TomTom waypoint.
--
-- The position comes from Blizzard's content tracking for one decor the
-- vendor sells: first the map the vendor stands on, then the spot on that
-- map. The server may still be sending it, so a pending answer is asked
-- again a few times. Without TomTom the game's own map pin is used.
-- ============================================================
local _, ns = ...
local L = ns.L

local Waypoint = {}
ns.Waypoint = Waypoint

local TRIES, DELAY = 6, 0.5   -- a pending position is asked for up to 3 seconds

local lastTomTom   -- our previous TomTom waypoint, replaced by the next one
local clicks = 0   -- counts clicks, so the retry of an older click cannot move a newer waypoint

---@return string state  "ok", "pending" or "none"
---@return number|nil mapID
---@return number|nil x  0..1 on mapID
---@return number|nil y
function Waypoint.Position(decorID)
    local DECOR, result = Enum.ContentTrackingType.Decor, Enum.ContentTrackingResult
    local ignoreWaypoint = true   -- the vendor's own map, not the next portal on the way
    local found, mapID = C_ContentTracking.GetBestMapForTrackable(DECOR, decorID, ignoreWaypoint)
    if found == result.DataPending then return "pending" end
    if found ~= result.Success or not mapID then return "none" end
    local placed, spot = C_ContentTracking.GetNextWaypointForTrackable(DECOR, decorID, mapID)
    if placed == result.DataPending then return "pending", mapID end
    if placed ~= result.Success or not spot then return "none", mapID end
    return "ok", mapID, spot.x, spot.y
end

local function place(vendor, mapID, x, y)
    if TomTom and TomTom.AddWaypoint then
        if lastTomTom and TomTom.RemoveWaypoint then TomTom:RemoveWaypoint(lastTomTom) end
        lastTomTom = TomTom:AddWaypoint(mapID, x, y, {
            title = vendor.name, from = L.TITLE,
            persistent = false, minimap = true, world = true, crazy = true,
        })
        return L.WAYPOINT_SET:format(vendor.name, vendor.zone)
    end
    if InCombatLockdown() then return L.IN_COMBAT end
    if not C_Map.CanSetUserWaypointOnMap(mapID)
        or not C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(mapID, x, y)) then
        return L.NO_PIN_HERE:format(vendor.name, vendor.zone)
    end
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    return L.PIN_SET:format(vendor.name, vendor.zone)
end

---Points the player at a vendor, using one decor it sells.
function Waypoint.Go(vendor, decorID, tries, click)
    if not tries then clicks = clicks + 1; click = clicks end
    if click ~= clicks then return end   -- a newer click took over
    tries = tries or 0
    local state, mapID, x, y = Waypoint.Position(decorID)
    if state == "pending" and tries < TRIES then
        C_Timer.After(DELAY, function() Waypoint.Go(vendor, decorID, tries + 1, click) end)
        return
    end
    if state ~= "ok" then
        -- no exact spot: show at least the vendor's map
        if mapID and not InCombatLockdown() then OpenWorldMap(mapID) end
        ns.Print(L.NO_POSITION:format(vendor.name, vendor.zone))
        return
    end
    ns.Print(place(vendor, mapID, x, y))
end
