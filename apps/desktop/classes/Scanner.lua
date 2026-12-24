-- ============================================================
-- housing-vendors / classes/Scanner.lua
-- Collects the decor the player does not own yet and groups it by the
-- vendor that sells it.
--
-- The catalog searcher answers asynchronously; its result list is then
-- walked in slices across frames, so the walk does not stall the game.
-- Which vendor sells a decor comes from Blizzard's content tracking. It
-- may name one where only the other faction shops, or a test vendor: then
-- the vendor the decor's text names in the player's own place counts.
-- ============================================================
local _, ns = ...

local Scanner = {}
ns.Scanner = Scanner

local PER_FRAME = 100   -- catalog entries handled per frame
local WAIT = 10         -- seconds the catalog may take to answer

local searcher
local job = 0           -- every search and every result list bumps it; older work then stops
local listeners         -- callbacks of the scan in progress, nil while nobody waits

function Scanner.IsAvailable()
    return C_HousingCatalog ~= nil and C_HousingCatalog.CreateCatalogSearcher ~= nil
        and C_ContentTracking ~= nil and Enum.ContentTrackingType ~= nil
        and Enum.ContentTrackingType.Decor ~= nil
end

-- shortcut: the API names its argument only "collectableEntryID", so both IDs at hand are
-- tried and the answer whose vendor the decor's own source text names wins. When the text names
-- neither, only the target's answer stands: the decor's own number may be another collectable's.
-- Once /mdv debug shows in game which one answers, drop the other.
---@return table|nil seller  VendorTrackingInfo
---@return string|nil how    "byTarget", "byDecor" or "unconfirmed"
function Scanner.Seller(targetID, decorID, sourceText)
    local unconfirmed
    for _, try in ipairs({ { targetID, "byTarget" }, { decorID, "byDecor" } }) do
        local seller = try[1] and C_ContentTracking.GetVendorTrackingInfo(try[1])
        local name = seller and seller.creatureName
        if name and name ~= "" then
            if (sourceText or ""):find(name, 1, true) then return seller, try[2] end
            if try[2] == "byTarget" then unconfirmed = seller end
        end
    end
    if unconfirmed then return unconfirmed, "unconfirmed" end
end

-- Places where only one faction shops, by area id. The game marks the vendors of the two housing zones,
-- and a few in the other places, for both factions and may name any of them to either (12.1.7).
local SHOPPERS = {
    [15524] = "Horde",      -- Razorwind Shores
    [16105] = "Alliance",   -- Founder's Point
    [1637]  = "Horde",      -- Orgrimmar
    [1519]  = "Alliance",   -- Stormwind City
    [7333]  = "Horde",      -- Warspear
    [7332]  = "Alliance",   -- Stormshield
    [8499]  = "Horde",      -- Zuldazar
    [8717]  = "Alliance",   -- Boralus Harbor
    [8567]  = "Alliance",   -- Tiragarde Sound
    [809]   = "Alliance",   -- Gates of Ironforge
}

local places   -- [name in lower case] = { name = as the game writes it, side = who shops there }, made at first use

-- In any letter case: French texts write some places in lower case.
local function placeNamed(zone)
    if not places then
        places = {}
        for area, side in pairs(SHOPPERS) do
            local name = C_Map.GetAreaInfo(area)
            if name then places[name:lower()] = { name = name, side = side } end
        end
    end
    return places[zone:lower()]
end

---The vendor a decor's text names where the player's own faction shops.
---@return string|nil name
---@return string|nil zone
function Scanner.OwnSeller(sourceText)
    local side = UnitFactionGroup("player")
    return ns.SourceText.SellerAt(sourceText, function(zone)
        local place = placeNamed(zone)
        return place and place.side == side and place.name or nil
    end)
end

---Adds one catalog result to the vendor groups and counts what happened to it.
---@param entry any        a result of the catalog searcher
---@param groups table     [vendor key] = vendor
---@param vendors table    the same vendors as a list, in the order found
---@param stats table      counters, see walk()
function Scanner.Add(entry, groups, vendors, stats)
    local info = C_HousingCatalog.GetCatalogEntryInfo(entry)
    if not info or info.entryType ~= Enum.HousingCatalogEntryType.Decor then return end
    if (info.totalNumStored or 0) + (info.remainingRedeemable or 0) + (info.totalNumPlaced or 0) > 0 then return end
    stats.missing = stats.missing + 1

    local DECOR, decorID = Enum.ContentTrackingType.Decor, info.recordID
    if not C_ContentTracking.IsTrackable(DECOR, decorID) then
        stats.other = stats.other + 1
        return
    end
    local targetType, targetID = C_ContentTracking.GetCurrentTrackingTarget(DECOR, decorID)
    if targetType == nil then
        stats.loading = stats.loading + 1
        return
    end
    if targetType ~= Enum.ContentTrackingTargetType.Vendor then
        stats.other = stats.other + 1
        return
    end
    local seller, how = Scanner.Seller(targetID, decorID, info.sourceText)
    if not seller then
        stats.loading = stats.loading + 1
        return
    end
    local name, zone, moved = seller.creatureName, seller.zoneName or "", false
    local place = placeNamed(zone)
    local foreign = place ~= nil and place.side ~= UnitFactionGroup("player")
    local needs = ns.VendorNeeds[decorID]
    local zoneSaid = zone ~= "" and (info.sourceText or ""):lower():find(zone:lower(), 1, true) ~= nil
    if foreign or how == "unconfirmed" and not zoneSaid then
        local ownName, ownZone = Scanner.OwnSeller(info.sourceText)
        if ownName then
            name, zone, moved = ownName, ownZone, true
        elseif foreign or zone == "" or needs and needs[1] and needs[1][1] == "class" then
            -- An answer the text does not confirm and that has no zone has no place either: 12.1.7 gives some
            -- decor only a test vendor at 0,0 in no zone, and its waypoint would lead where nobody stands.
            -- Four decor of a class hall it gives a vendor in another class's hall as well.
            -- shortcut: this also drops a real vendor of no zone that the text does not name (2 decor in 12.1.7);
            -- test the answer's place instead once /mdv debug shows what the game gives such vendors.
            stats.other = stats.other + 1
            return
        end
    end
    stats[how] = stats[how] + 1

    -- before the row: an entry that cannot be read must not leave one without decor
    local offer = ns.SourceText.Offer(info.sourceText, name, zone, needs ~= nil)
    needs = needs or {}
    for _, need in ipairs(needs) do ns.Requirements.VendorNeed(need) end   -- asks the game for its quest's name in time

    -- folded: the game and the texts may write one name in two ways, such as Botaniste and botaniste
    local key = ns.Requirements.Fold(name) .. "\n" .. zone
    local vendor = groups[key]
    if not vendor then
        vendor = { name = name, zone = zone, items = {} }
        groups[key] = vendor
        vendors[#vendors + 1] = vendor
    end
    vendor.items[#vendor.items + 1] = {
        decorID  = decorID,
        name     = info.name,
        icon     = info.iconTexture,
        atlas    = info.iconAtlas,
        moved    = moved,   -- the game names another vendor for it, so its tracking would lead there
        needs        = needs,
        costs        = offer.costs,
        factions     = offer.factions,
        achievements = offer.achievements,
        unchecked    = offer.unchecked,
        holiday      = offer.holiday,
        found        = offer.found,
    }
    stats.atVendor = stats.atVendor + 1
end

local function walk(token, results, onProgress, onDone)
    local groups, vendors = {}, {}
    local stats = { entries = #results, missing = 0, atVendor = 0, other = 0, loading = 0, failed = 0,
                    byTarget = 0, byDecor = 0, unconfirmed = 0 }
    local done = 0
    local function slice()
        if token ~= job then return end
        local last = math.min(done + PER_FRAME, #results)
        for i = done + 1, last do
            -- one unreadable entry must not end the whole scan
            local ok, err = pcall(Scanner.Add, results[i], groups, vendors, stats)
            if not ok then
                stats.failed = stats.failed + 1
                stats.error = stats.error or tostring(err)
            end
        end
        done = last
        if done < #results then
            onProgress(done, #results)
            C_Timer.After(0, slice)
        else
            onDone(vendors, stats)
        end
    end
    slice()
end

local function onResults()
    if not listeners then return end
    job = job + 1
    walk(job, searcher:GetCatalogSearchResults() or {}, listeners.progress, listeners.done)
end

-- What the search asks the catalog for: every decor not collected yet, each once, wherever it may stand,
-- with no filter narrowing it. Auto-update goes first, so no later setting starts a search of its own.
local ASK = {
    { "SetAutoUpdateOnParamChanges", false },
    { "SetUncollected", true },
    { "SetCollected", false },
    { "SetBaseVariantOnly", true },
    { "SetStoredOnly", false },
    { "SetCustomizableOnly", false },
    { "SetFirstAcquisitionBonusOnly", false },
    { "SetAllowedIndoors", true },
    { "SetAllowedOutdoors", true },
}

local function newSearcher()
    local s = C_HousingCatalog.CreateCatalogSearcher()
    for _, setting in ipairs(ASK) do s[setting[1]](s, setting[2]) end
    if Enum.HouseEditorMode and Enum.HouseEditorMode.BasicDecor then
        s:SetEditorModeContext(Enum.HouseEditorMode.BasicDecor)
    end
    for _, group in ipairs(C_HousingCatalog.GetAllFilterTagGroups() or {}) do
        s:SetAllInFilterTagGroup(group.groupID, true)
    end
    s:SetResultsUpdatedCallback(onResults)
    return s
end

---Starts a fresh scan; a scan still running is dropped.
---@param onProgress fun(done: number, total: number)
---@param onDone fun(vendors: table|nil, stats: table|nil)  nil, nil = no answer in time
function Scanner.Start(onProgress, onDone)
    searcher = searcher or newSearcher()
    listeners = { progress = onProgress, done = onDone }
    job = job + 1
    local asked = job
    searcher:RunSearch()
    C_Timer.After(WAIT, function()
        if job == asked and listeners then onDone(nil, nil) end
    end)
end

---Drops any scan in progress, e.g. when the window closes.
function Scanner.Stop()
    listeners = nil
    job = job + 1
end
