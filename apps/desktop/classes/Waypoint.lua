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
--
-- Where the list names another vendor than the game does, tracking would
-- lead to the game's; such a vendor's spot comes from SPOTS below.
-- ============================================================
local _, ns = ...
local L, fold = ns.L, ns.Requirements.Fold

local Waypoint = {}
ns.Waypoint = Waypoint

local TRIES, DELAY = 6, 0.5   -- a pending spot is asked for up to 3 seconds

-- One decor, then where the vendor stands who sells it to the Horde and to the Alliance: map, x and y in percent.
-- shortcut: the game's data of 12.1.7, see docs/en/development.md; add a line when such a vendor comes or moves.
local SPOTS = {
    { 80,    Horde = { 2351, 53.6, 58.5 }, Alliance = { 2352, 52.2, 37.8 } },   -- Jehzar Starfall / Balen Starfinder
    { 81,    Horde = { 2351, 54.1, 59.1 }, Alliance = { 2352, 62.4, 80.1 } },   -- Gronthul / "High Tides" Ren
    { 373,   Horde = { 2351, 39.8, 72.8 }, Alliance = { 2352, 52.0, 38.3 } },   -- "High Tides" Ren / Xiao Dan
    { 479,   Horde = { 2351, 39.8, 70.2 }, Alliance = { 2352, 52.0, 38.4 } },   -- "Len" Splinthoof / Faarden the Builder
    { 520,   Horde = { 2351, 40.8, 73.1 }, Alliance = { 2352, 53.5, 40.9 } },   -- "Yen" Malone / Trevor Grenner
    { 721,   Horde = { 2351, 68.3, 75.5 }, Alliance = { 2352, 58.3, 61.7 } },   -- Lonomia / Klasa
    { 986,   Horde = { 2351, 53.5, 58.5 }, Alliance = { 2352, 52.2, 37.8 } },   -- Lefton Farrer / Argan Hammerfist
    { 1430,  Horde = { 2351, 53.7, 57.4 }, Alliance = { 2352, 52.7, 37.5 } },   -- Cursed Keepsake, in the game The Last Architect
    { 1436,  Horde = { 2351, 54.1, 59.0 }, Alliance = { 2352, 61.6, 79.0 } },   -- Shon'ja / "Len" Splinthoof
    { 1693,  Horde = { 85, 52.9, 89.0 }, Alliance = { 84, 56.1, 77.0 } },   -- Second Chair Pawdo
    { 2453,  Horde = { 2351, 54.4, 56.1 }, Alliance = { 2352, 53.0, 38.0 } },   -- Brother Dovetail
    { 3913,  Horde = { 2351, 39.1, 74.1 }, Alliance = { 2352, 62.2, 82.2 } },   -- Throska
    { 4157,  Horde = { 2351, 52.4, 54.3 }, Alliance = { 2352, 54.4, 32.8 } },   -- Jolli Maxiboom / Holly Twinklebright
    { 4426,  Horde = { 2351, 55.1, 61.9 }, Alliance = { 2352, 55.1, 43.6 } },   -- Cousin Shortkaf
    { 4451,  Horde = { 2351, 53.6, 57.6 }, Alliance = { 2352, 62.2, 80.3 } },   -- Botanist Boh'an / "Yen" Malone
    { 10859, Horde = { 2351, 54.3, 56.0 }, Alliance = { 2352, 53.1, 38.1 } },   -- Griftah
    { 12203, Horde = { 624, 53.5, 59.7 }, Alliance = { 622, 44.5, 74.8 } },   -- Ravenspeaker Skeega / Shadow-Sage Brakoss
    { 17297, Horde = { 2351, 52.4, 54.4 }, Alliance = { 2352, 54.3, 32.7 } },   -- Roz Copperpinch / Burlee Jinglepocket
    { 19688, Horde = { 85, 48.4, 81.1 }, Alliance = { 84, 48.5, 68.8 } },   -- Gabbi / Tuuran
    { 23176, Horde = { 2351, 54.2, 56.0 }, Alliance = { 2352, 52.9, 37.5 } },   -- Roshai Lightstep
    { 23553, Horde = { 2351, 54.1, 58.9 }, Alliance = { 2352, 52.0, 38.5 } },   -- Merki / Devin Slatesmith
    { 25101, Horde = { 2351, 53.6, 54.4 }, Alliance = { 2352, 53.8, 41.7 } },   -- Agratha / Perry Winkles
    { 25666, Horde = { 2351, 52.4, 54.4 }, Alliance = { 2352, 54.3, 32.7 } },   -- Fizz Alechux / Kay Stouthammer
    { 26011, Horde = { 2351, 52.4, 54.4 }, Alliance = { 2352, 54.3, 32.7 } },   -- Spew Gutsout / Cordula Wolfgang
    { 26364, Horde = { 2351, 54.9, 57.3 }, Alliance = { 2352, 53.1, 38.3 } },   -- Taifa
    { 26613, Horde = { 2351, 54.9, 57.3 }, Alliance = { 2352, 53.1, 38.3 } },   -- Timicky
    { 31687, Horde = { 85, 53.0, 83.1 }, Alliance = { 84, 56.1, 19.0 } },   -- Bobadormu
    { 31693, Horde = { 85, 52.1, 41.6 }, Alliance = { 84, 76.2, 17.3 } },   -- Kiatke
    { 31700, Horde = { 1165, 46.1, 95.0 }, Alliance = { 1161, 70.9, 17.3 } },   -- Churbro
    { 766,   Alliance = { 84, 49.3, 80.1 } },   -- Solelo
    { 768,   Horde = { 85, 58.6, 50.3 } },   -- Lonalo
    { 3880,  Horde = { 85, 38.8, 71.9 } },   -- Joruh
    { 4402,  Alliance = { 84, 67.8, 73.1 } },   -- Captain Lancy Revshon
    { 9242,  Horde = { 85, 50.0, 58.4 } },   -- Stone Guard Nargol
    { 9419,  Alliance = { 2352, 53.0, 38.2 } },   -- Hesta Forlath
    { 10339, Alliance = { 2352, 52.8, 37.8 } },   -- Pascal-K1N6
    { 16227, Horde = { 2351, 54.2, 56.2 } },   -- Harlowe Marl
}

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

-- The spot of a vendor in SPOTS, found by the text of the decor, which names them in the client's language.
---@return number|nil mapID, number|nil x, number|nil y  as Waypoint.Position gives them
local function spotOf(vendor)
    local side = UnitFactionGroup("player")
    for _, line in ipairs(SPOTS) do
        local spot = line[side]
        local info = spot and C_HousingCatalog.GetCatalogEntryInfoByRecordID(Enum.HousingCatalogEntryType.Decor, line[1])
        if info then
            local name, zone = ns.Scanner.OwnSeller(info.sourceText)
            -- folded: French texts write some vendors in two ways, such as Capitaine and capitaine
            if zone == vendor.zone and fold(name) == fold(vendor.name) then
                return spot[1], spot[2] / 100, spot[3] / 100
            end
        end
    end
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
    local map, mapX, mapY = spotOf(vendor)
    if x and map and map ~= mapID then return Waypoint.GoToSpot(vendor) end   -- the game leads to another vendor now
    if not x then mapID, x, y = map, mapX, mapY end
    if not x then
        dropTomTom()
        ns.Print(L.GUIDE_SET:format(place(vendor)))   -- TomTom needs a spot; the game leads without one
        return
    end
    ns.Print(toTomTom(vendor, mapID, x, y))
end

---Points the player at a vendor the game names for none of the decor at hand, so without tracking any.
function Waypoint.GoToSpot(vendor)
    Waypoint.Stop()
    local mapID, x, y = spotOf(vendor)
    if not x then
        ns.Print(L.NOT_SENT:format(place(vendor)))
    elseif TomTom and TomTom.AddWaypoint then
        ns.Print(toTomTom(vendor, mapID, x, y))
    else
        ns.Print(("%s: %.1f, %.1f"):format(place(vendor), x * 100, y * 100))
    end
end

---Nothing of the previous click leads on, and its retry stops.
function Waypoint.Stop()
    clicks = clicks + 1
    letGo()
    dropTomTom()
end
