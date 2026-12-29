-- ============================================================
-- decor-scout / classes/Scanner.lua
-- Collects the decor the player does not own yet and groups it by the
-- vendors that sell it. Of the decor the player has, a vendor's row keeps
-- the names; without them it looks as if the list had missed that decor.
--
-- The catalog searcher answers asynchronously; its result list is then
-- walked in slices across frames, so the walk does not stall the game.
-- Who sells a decor is said by its own text and by VendorSpots. The game's
-- content tracking names one vendor at most, and none for some decor: it
-- counts only where the text names nobody.
-- ============================================================
local _, ns = ...
local L, fold = ns.L, ns.Requirements.Fold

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
-- Once /decorscout debug shows in game which one answers, drop the other.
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

-- Places where only one faction shops, by area id. A vendor elsewhere who serves one faction alone has
-- its side in VendorSpots.
local SHOPPERS = {
    [15524] = "Horde",      -- Razorwind Shores
    [16105] = "Alliance",   -- Founder's Point
    [1637]  = "Horde",      -- Orgrimmar
    [1519]  = "Alliance",   -- Stormwind City
    [7333]  = "Horde",      -- Warspear
    [7332]  = "Alliance",   -- Stormshield
    [8499]  = "Horde",      -- Zuldazar
    [8717]  = "Alliance",   -- Boralus Harbor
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

local function serves(zone, spot)
    local place = placeNamed(zone)
    local side = spot and spot.side or place and place.side
    return side == nil or side == UnitFactionGroup("player")
end

-- folded: the texts and the game may write one name in two ways, such as Botaniste and botaniste
local function keyOf(name, zone) return fold(name) .. "\n" .. fold(zone) end

-- VendorSpots in the client's language, as { name, zone, spot }; read anew by each search, because the
-- catalog may not know every decor at the first one.
local spots   -- [keyOf(name, zone)] = the line of VendorSpots
local more    -- [decorID] = the vendors VendorSpots gives a decor whose text does not name them

local function readSpots()
    spots, more = {}, {}
    for _, spot in ipairs(ns.VendorSpots) do
        local vendor = spot.npc and { L["VENDOR_" .. spot.npc], C_Map.GetAreaInfo(spot[4]) or "", spot }
        for i = 5, #spot, 2 do
            local info = C_HousingCatalog.GetCatalogEntryInfoByRecordID(Enum.HousingCatalogEntryType.Decor, spot[i])
            local named = info and ns.SourceText.Vendors(info.sourceText)[spot[i + 1]]
            if named then
                -- where a text names another vendor to each faction, the other faction's line reads as ours
                local key = keyOf(named[1], named[2])
                if not spots[key] or serves(named[2], spot) then spots[key] = spot end
                vendor = vendor or { named[1], named[2], spot }
            end
        end
        for _, decorID in ipairs(vendor and spot.more or {}) do
            more[decorID] = more[decorID] or {}
            table.insert(more[decorID], vendor)
        end
    end
end

-- The vendor the game's own tracking names for a decor.
---@return table|nil seller  VendorTrackingInfo
---@return string how        as Scanner.Seller says; without a seller "loading", or "other" when there is none
local function tracked(decorID, sourceText)
    local DECOR = Enum.ContentTrackingType.Decor
    if not C_ContentTracking.IsTrackable(DECOR, decorID) then return nil, "other" end
    local targetType, targetID = C_ContentTracking.GetCurrentTrackingTarget(DECOR, decorID)
    if targetType == nil then return nil, "loading" end
    if targetType ~= Enum.ContentTrackingTargetType.Vendor then return nil, "other" end
    local seller, how = Scanner.Seller(targetID, decorID, sourceText)
    return seller, how or "loading"
end

---Whether the game's own way for a decor ends at this vendor: it may lead to another one who sells it too.
---@param vendor table  a row of the list
function Scanner.LeadsTo(decorID, vendor)
    if vendor.spot and vendor.spot[4] == 0 then return false end   -- the list says it does not
    local seller = tracked(decorID, vendor.name)
    -- the game's name for the place, which the texts may call otherwise: The Vindicaar and Krokuun
    local zone = vendor.spot and (C_Map.GetAreaInfo(vendor.spot[4]) or "") or vendor.zone
    return seller ~= nil and keyOf(seller.creatureName, seller.zoneName or "") == keyOf(vendor.name, zone)
end

---Every vendor who sells a decor to the player's faction, each once.
---@return table sellers  { { name, zone, spot }, ... }
---@return string how     what the game's tracking had to say, see walk()
local function sellersOf(decorID, sourceText)
    local sellers, listed = {}, {}
    local function add(name, zone, spot)
        if listed[fold(name)] or not serves(zone, spot) then return end
        listed[fold(name)] = true
        sellers[#sellers + 1] = { name, zone, spot }
    end
    local named = ns.SourceText.Vendors(sourceText)
    for _, vendor in ipairs(named) do add(vendor[1], vendor[2], spots[keyOf(vendor[1], vendor[2])]) end
    for _, vendor in ipairs(more[decorID] or {}) do add(vendor[1], vendor[2], vendor[3]) end

    -- asked for every decor: the answer is then there when a click asks where the game leads
    local seller, how = tracked(decorID, sourceText)
    if seller and #named == 0 then
        local name, zone = seller.creatureName, seller.zoneName or ""
        -- A vendor the text does not confirm and that has no zone has no place either: 12.1.7 gives some
        -- decor only a test vendor at 0,0 in no zone, and its waypoint would lead where nobody stands.
        if zone ~= "" or how ~= "unconfirmed" then add(name, zone, spots[keyOf(name, zone)]) end
    end
    if #sellers == 0 and (seller or #named > 0) then how = "other" end   -- nobody sells it to this player
    return sellers, how
end

-- The row of a vendor, made at the first decor: what the player is missing there, and the names of what the player has.
local function rowOf(groups, vendors, seller)
    local name, zone, spot = seller[1], seller[2], seller[3]
    local key = spot or keyOf(name, zone)
    local vendor = groups[key]
    if not vendor then
        local place = placeNamed(zone)
        vendor = { name = name, zone = place and place.name or zone, spot = spot, items = {}, owned = {} }
        groups[key] = vendor
        vendors[#vendors + 1] = vendor
    end
    return vendor
end

---Adds one catalog result to the vendor groups and counts what happened to it.
---@param entry any        a result of the catalog searcher
---@param groups table     [line of VendorSpots or name and zone] = vendor
---@param vendors table    the same vendors as a list, in the order found
---@param stats table      counters, see walk()
function Scanner.Add(entry, groups, vendors, stats)
    local info = C_HousingCatalog.GetCatalogEntryInfo(entry)
    if not info or info.entryType ~= Enum.HousingCatalogEntryType.Decor then return end
    -- to redeem: a piece the game has given by itself and that was never placed
    local owned = (info.totalNumStored or 0) + (info.remainingRedeemable or 0) + (info.totalNumPlaced or 0) > 0
    if not owned then stats.missing = stats.missing + 1 end
    if not spots then readSpots() end

    local decorID = info.recordID
    local sellers, how = sellersOf(decorID, info.sourceText)
    if owned then
        for _, seller in ipairs(sellers) do table.insert(rowOf(groups, vendors, seller).owned, info.name) end
        return
    end
    local answered = how ~= "other" and how ~= "loading"
    if answered or #sellers == 0 then stats[how] = stats[how] + 1 end
    if #sellers == 0 then return end
    stats.atVendor = stats.atVendor + 1

    for _, seller in ipairs(sellers) do
        local name, zone, spot = seller[1], seller[2], seller[3]
        local needs = spot and spot.free and spot.free[decorID] and {} or ns.VendorNeeds[decorID]
        local offer = ns.SourceText.Offer(info.sourceText, name, zone, needs ~= nil)
        needs = needs or {}
        for _, need in ipairs(needs) do ns.Requirements.VendorNeed(need) end   -- asks the game for its quest's name in time

        table.insert(rowOf(groups, vendors, seller).items, {
            decorID  = decorID,
            name     = info.name,
            icon     = info.iconTexture,
            atlas    = info.iconAtlas,
            needs        = needs,
            costs        = offer.costs,
            factions     = offer.factions,
            achievements = offer.achievements,
            unchecked    = offer.unchecked,
            holiday      = offer.holiday,
            found        = offer.found,
        })
    end
end

local function walk(token, results, onProgress, onDone)
    local groups, vendors = {}, {}
    spots = nil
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
            local open = {}   -- a vendor where nothing is missing is only counted
            for _, vendor in ipairs(vendors) do
                table.sort(vendor.owned)
                if #vendor.items > 0 then open[#open + 1] = vendor end
            end
            stats.complete = #vendors - #open
            onDone(open, stats)
        end
    end
    slice()
end

local function onResults()
    if not listeners then return end
    job = job + 1
    walk(job, searcher:GetCatalogSearchResults() or {}, listeners.progress, listeners.done)
end

-- What the search asks the catalog for: every decor, collected or not, each once, wherever it may stand,
-- with no filter narrowing it. Auto-update goes first, so no later setting starts a search of its own.
local ASK = {
    { "SetAutoUpdateOnParamChanges", false },
    { "SetUncollected", true },
    { "SetCollected", true },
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
