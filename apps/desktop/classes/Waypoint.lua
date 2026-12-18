-- ============================================================
-- housing-vendors / classes/Waypoint.lua
-- Points the player at a vendor.
--
-- Blizzard's own map pins and tracker ask for a vendor's spot only for
-- tracked decor, so a click tracks one decor the vendor sells, as a
-- Shift-click in the Decor Catalog does, and turns the game's own
-- navigation to it. TomTom
-- then gets the vendor's spot from the tracked content on the vendor's
-- map; its arrow cannot lead across continents, the game's can.
-- ============================================================
local _, ns = ...
local L = ns.L

local Waypoint = {}
ns.Waypoint = Waypoint

local TRIES, DELAY = 6, 0.5   -- a pending spot is asked for up to 3 seconds

local lastTomTom   -- our previous TomTom waypoint, replaced by the next one
-- shortcut: both forgotten at /reload and logout, so that decor stays tracked, and the game may keep
-- leading to it, until the player lets go of it; keep them per character if players find leftovers.
local ourTrack     -- the decor tracked for the last click; let go on the next one
local ourGuide     -- the decor the game's navigation leads to for the last click; ended on the next one
local clicks = 0   -- counts clicks, so the retry of an older click cannot move a newer waypoint

---@return string state  "ok", "pending" or "none"
---@return number|nil mapID  the vendor's own map
---@return number|nil x  0..1 on mapID
---@return number|nil y
function Waypoint.Position(decorID)
    local DECOR, result = Enum.ContentTrackingType.Decor, Enum.ContentTrackingResult
    local ignoreWaypoint = true   -- the vendor's own map, not the next portal on the way
    local found, mapID = C_ContentTracking.GetBestMapForTrackable(DECOR, decorID, ignoreWaypoint)
    if found == result.DataPending then return "pending" end
    if found ~= result.Success or not mapID then return "none" end
    local listed, spots = C_ContentTracking.GetTrackablesOnMap(DECOR, mapID)
    for _, spot in ipairs(spots or {}) do
        -- a spot with a waypoint text is a stop on the way, such as a portal
        if spot.trackableID == decorID and (spot.waypointText or "") == "" then
            return "ok", mapID, spot.x, spot.y
        end
    end
    if listed == result.DataPending then return "pending", mapID end
    return "none", mapID
end

-- Lets go of the decor tracked for the previous click, and of the game's guidance the add-on set.
local function letGo()
    local DECOR = Enum.ContentTrackingType.Decor
    if ourTrack and C_ContentTracking.IsTracking(DECOR, ourTrack) then
        C_ContentTracking.StopTracking(DECOR, ourTrack, Enum.ContentTrackingStopType.Manual)
    end
    -- also to decor the player tracks or stopped tracking: the game may keep guiding to it
    local kind, id = C_SuperTrack.GetSuperTrackedContent()
    if ourGuide and kind == DECOR and id == ourGuide then C_SuperTrack.ClearSuperTrackedContent() end
    ourTrack, ourGuide = nil, nil
end

---Tracks the decor and lets go of the one tracked for the previous click.
---A decor the player already tracks stays as it is.
---@return string|nil refused  the game's reason when it will not track it
local function track(decorID)
    local DECOR, refusal = Enum.ContentTrackingType.Decor, Enum.ContentTrackingError
    if ourTrack == decorID and C_ContentTracking.IsTracking(DECOR, decorID) then return end
    letGo()
    if C_ContentTracking.IsTracking(DECOR, decorID) then return end
    local refused = C_ContentTracking.StartTracking(DECOR, decorID)
    if not refused then
        ourTrack = decorID
    elseif refused == refusal.MaxTracked then
        return CONTENT_TRACKING_MAXTRACKED_ERROR_TEXT
    elseif refused ~= refusal.AlreadyTracked then
        return CONTENT_TRACKING_UNTRACKABLE_ERROR_TEXT
    end
end

-- TomTom's arrow stays on its last waypoint: a click that sets none must take that one away.
local function dropTomTom()
    if lastTomTom and TomTom and TomTom.RemoveWaypoint then TomTom:RemoveWaypoint(lastTomTom) end
    lastTomTom = nil
end

-- the vendor's name, and its zone when the game gave one
local function place(vendor)
    if vendor.zone == "" then return vendor.name end
    return vendor.name .. " (" .. vendor.zone .. ")"
end

local function toTomTom(vendor, mapID, x, y)
    dropTomTom()
    lastTomTom = TomTom:AddWaypoint(mapID, x, y, {
        title = vendor.name, from = L.TITLE,
        persistent = false, minimap = true, world = true, crazy = true,
    })
    return L.WAYPOINT_SET:format(place(vendor))
end

---Points the player at a vendor, through one decor it sells.
function Waypoint.Go(vendor, decorID, tries, click)
    if not tries then
        clicks = clicks + 1
        click = clicks
        local refused = track(decorID)
        if refused then
            dropTomTom()
            ns.Print(L.NOT_SENT:format(refused))
            return
        end
        -- the game's own navigation: a pin on the map and an arrow on screen, also through portals
        local DECOR = Enum.ContentTrackingType.Decor
        local kind, id = C_SuperTrack.GetSuperTrackedContent()
        if kind ~= DECOR or id ~= decorID then ourGuide = decorID end   -- guidance the player set stays theirs
        C_SuperTrack.SetSuperTrackedContent(DECOR, decorID)
        if not (TomTom and TomTom.AddWaypoint) then
            ns.Print(L.GUIDE_SET:format(place(vendor)))
            return
        end
    end
    if click ~= clicks then return end   -- a newer click took over
    tries = tries or 0
    local state, mapID, x, y = Waypoint.Position(decorID)
    if state == "pending" and tries < TRIES then
        C_Timer.After(DELAY, function() Waypoint.Go(vendor, decorID, tries + 1, click) end)
        return
    end
    if state ~= "ok" then
        dropTomTom()
        ns.Print(L.GUIDE_SET:format(place(vendor)))   -- TomTom needs a spot; the game leads without one
        return
    end
    ns.Print(toTomTom(vendor, mapID, x, y))
end

---A click that sends nowhere: nothing of the previous click leads on, and its retry stops.
function Waypoint.Stop()
    clicks = clicks + 1
    letGo()
    dropTomTom()
end
