-- ============================================================
-- housing-vendors / classes/Requirements.lua
-- Decides whether the player can buy a decor right now.
-- Gold is never checked. Currencies and items are counted; a reputation
-- need is compared with the player's standing, renown or friendship rank,
-- an achievement need with the account's achievements, a holiday vendor
-- with the game's calendar.
-- A need that cannot be checked, or a price that cannot be read, blocks
-- too: the add-on sends the player nowhere it could not check.
-- ============================================================
local _, ns = ...
local L = ns.L

local Requirements = {}
ns.Requirements = Requirements

-- Highest faction id probed when names are looked up. Ids past the
-- current maximum simply come back empty, so this only has to be high.
local LAST_FACTION_ID = 5000

local factionByName, reactionByLabel
local achievementsByName    -- [folded name] = { {id, category = folded title}, ... }, read once

-- The source text names a faction, the API wants its id.
local function factionIndex()
    if factionByName then return factionByName end
    factionByName = {}
    for id = 1, LAST_FACTION_ID do
        local data = C_Reputation.GetFactionDataByID(id)
        if data and data.name and data.name ~= "" and not factionByName[data.name]
            and (not data.isHeader or data.isHeaderWithRep) then
            factionByName[data.name] = id
        end
    end
    return factionByName
end

-- "Honored" -> 6, in the client language, both grammatical genders.
local function reactionIndex()
    if reactionByLabel then return reactionByLabel end
    reactionByLabel = {}
    for reaction = 1, 8 do
        for _, suffix in ipairs({ "", "_FEMALE" }) do
            local label = _G["FACTION_STANDING_LABEL" .. reaction .. suffix]
            if label then reactionByLabel[label] = reaction end
        end
    end
    return reactionByLabel
end

-- A name by its letters and digits only: some languages write the same name with other
-- dashes, colons and spaces in the source text than in the achievement list. The UTF-8
-- dashes, quotes and spaces go first: lower() may change their bytes in some locales.
local function fold(text)
    return (text:gsub("\226\128.", ""):gsub("\194.", ""):lower():gsub("[%s%p%c]", ""))
end

-- The source text names an achievement and its category; the API wants ids.
-- One name may stand twice, once for each faction or in two categories.
local function achievementIndex()
    if achievementsByName then return achievementsByName end
    local byName, found = {}, false
    for _, categoryID in ipairs(GetCategoryList() or {}) do
        local title = GetCategoryInfo(categoryID)
        for i = 1, (GetCategoryNumAchievements(categoryID, true) or 0) do
            local id, name = GetAchievementInfo(categoryID, i)
            if id and name then
                local key = fold(name)
                byName[key] = byName[key] or {}
                table.insert(byName[key], { id = id, category = title and fold(title) })
                found = true
            end
        end
    end
    if found then achievementsByName = byName end   -- an empty answer is asked again next time
    return byName
end

function Requirements.Number(n)
    return BreakUpLargeNumbers and BreakUpLargeNumbers(n) or tostring(n)
end

---How many of a price part the player owns.
function Requirements.Have(cost)
    if cost.kind == "currency" then
        local info = C_CurrencyInfo.GetCurrencyInfo(cost.id)
        return info and info.quantity or 0
    end
    -- bags and every bank count: they can be fetched before the trip
    return C_Item.GetItemCount(cost.id, true, false, true, true) or 0
end

---Display name and icon of a price part.
function Requirements.CostInfo(cost)
    if cost.kind == "currency" then
        local info = C_CurrencyInfo.GetCurrencyInfo(cost.id)
        if info and info.name and info.name ~= "" then return info.name, info.iconFileID end
        return L.UNKNOWN_CURRENCY:format(cost.id), nil
    end
    local name = C_Item.GetItemNameByID(cost.id)
    if not name then C_Item.RequestLoadItemDataByID(cost.id) end
    return name or L.UNKNOWN_ITEM:format(cost.id), C_Item.GetItemIconByID(cost.id)
end

---Compares one reputation need with the player.
---@param need table  { name = faction, standing = text as printed }
---@return string state  "ok", "low" or "unknown"
---@return string|nil current  the player's own standing as text
function Requirements.Faction(need)
    if need.name == FACTION_ALLIANCE or need.name == FACTION_HORDE then
        local _, side = UnitFactionGroup("player")
        return side == need.name and "ok" or "low", side
    end

    local id = factionIndex()[need.name]
    if not id then return "unknown" end

    local friend = C_GossipInfo.GetFriendshipReputation(id)
    local isFriend = friend and friend.friendshipFactionID and friend.friendshipFactionID > 0
    local level = tonumber(need.standing:match("%d+"))

    if level then
        if C_MajorFactions and C_MajorFactions.GetMajorFactionData(id) then
            local current = C_MajorFactions.GetCurrentRenownLevel(id) or 0
            return current >= level and "ok" or "low", L.RENOWN:format(current)
        end
        if isFriend then
            local ranks = C_GossipInfo.GetFriendshipReputationRanks(id)
            local current = ranks and ranks.currentLevel or 0
            return current >= level and "ok" or "low", friend.reaction
        end
        return "unknown"
    end

    local needed = reactionIndex()[need.standing]
    if needed and not isFriend then
        local data = C_Reputation.GetFactionDataByID(id)
        local current = data and data.reaction or 0
        return current >= needed and "ok" or "low", _G["FACTION_STANDING_LABEL" .. current]
    end
    -- friendship ranks have names only: provable are "this very rank" and "the top rank"
    if isFriend then
        local ranks = C_GossipInfo.GetFriendshipReputationRanks(id)
        local top = ranks and (ranks.maxLevel or 0) > 0 and (ranks.currentLevel or 0) >= ranks.maxLevel
        if top or friend.reaction == need.standing then return "ok", friend.reaction end
    end
    return "unknown", isFriend and friend.reaction or nil
end

---Compares one achievement need with the account.
---@param need table  { name = achievement, category = its category, both as printed }
---@return string state  "ok", "low" or "unknown"
function Requirements.Achievement(need)
    local named = achievementIndex()[fold(need.name)] or {}
    local category, ids = need.category and fold(need.category), {}
    for _, found in ipairs(named) do
        if found.category == category then ids[#ids + 1] = found.id end
    end
    if #ids == 0 then   -- some texts name the category differently than the achievement list
        for _, found in ipairs(named) do ids[#ids + 1] = found.id end
    end
    if #ids == 0 then return "unknown" end
    local done = 0
    for _, id in ipairs(ids) do
        if select(4, GetAchievementInfo(id)) then done = done + 1 end
    end
    if done == #ids then return "ok" end
    return done == 0 and "low" or "unknown"
end

-- A calendar time as one number that sorts like the time.
local function stamp(t)
    return ((t.year * 100 + t.month) * 100 + t.monthDay) * 10000 + t.hour * 100 + t.minute
end

---Whether a holiday vendor's holiday runs now, by the game's calendar.
---@param need table  { ids = {[holiday id] = true}, icons = {[fileID] = true} }
---@return string state  "ok", "low" or "unknown"
function Requirements.Holiday(need)
    -- the calendar's answers are secret while chat is locked down, e.g. in dungeons and raids
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then
        return "unknown"
    end
    -- any surprise in the calendar's answer means "cannot be checked", which blocks
    local ok, state = pcall(function()
        local now = C_DateAndTime.GetCurrentCalendarTime()
        local shown = C_Calendar.GetMonthInfo(0)   -- months count from the one the calendar shows
        local offset = (now.year - shown.year) * 12 + now.month - shown.month
        local count = C_Calendar.GetNumDayEvents(offset, now.monthDay)
        if count == 0 then return "unknown" end   -- the calendar has not loaded yet
        for i = 1, count do
            local event = C_Calendar.GetDayEvent(offset, now.monthDay, i)
            if event and event.calendarType == "HOLIDAY" and (need.ids[event.eventID] or need.icons[event.iconTexture])
                and stamp(event.startTime) <= stamp(now) and stamp(now) < stamp(event.endTime) then
                return "ok"
            end
        end
        return "low"
    end)
    return ok and state or "unknown"
end

---Marks every decor of a vendor and the vendor itself.
---  cost.have      how many of that price part the player owns
---  need.state     "ok", "low" or "unknown"; need.current = the player's standing
---                 (reputation, achievement and holiday needs; unchecked lines always block)
---  item.reason    why it cannot be bought now; nil = it can
---  vendor.buyable how many decor can be bought now
---  vendor.reason  the first thing that blocks, for the list row
function Requirements.Evaluate(vendor)
    vendor.buyable, vendor.reason = 0, nil
    for _, item in ipairs(vendor.items) do
        item.reason = not item.found and L.TIP_PRICE_UNREAD or nil
        for _, cost in ipairs(item.costs) do
            cost.have = Requirements.Have(cost)
            if cost.have < cost.amount and not item.reason then
                item.reason = L.REASON_COST:format(Requirements.CostInfo(cost),
                    Requirements.Number(cost.have), Requirements.Number(cost.amount))
            end
        end
        for _, need in ipairs(item.factions) do
            need.state, need.current = Requirements.Faction(need)
            if need.state ~= "ok" and not item.reason then
                item.reason = L.REASON_FACTION:format(need.name, need.standing)
                if need.state == "unknown" then item.reason = item.reason .. " (" .. L.TIP_UNSURE .. ")" end
            end
        end
        for _, need in ipairs(item.achievements) do
            need.state = Requirements.Achievement(need)
            if need.state ~= "ok" and not item.reason then
                item.reason = L.REASON_ACHIEVEMENT:format(need.name)
                if need.state == "unknown" then item.reason = item.reason .. " (" .. L.TIP_UNSURE .. ")" end
            end
        end
        if item.holiday then
            item.holiday.state = Requirements.Holiday(item.holiday)
            if item.holiday.state ~= "ok" and not item.reason then
                item.reason = L.EVENT_VENDOR
                if item.holiday.state == "unknown" then item.reason = item.reason .. " (" .. L.TIP_UNSURE .. ")" end
            end
        end
        if item.unchecked[1] and not item.reason then
            item.reason = item.unchecked[1] .. " (" .. L.TIP_UNSURE .. ")"
        end
        if item.reason then
            vendor.reason = vendor.reason or item.reason
        else
            vendor.buyable = vendor.buyable + 1
        end
    end
end

---Evaluates every vendor and puts the list in reading order: vendors
---with the most decor to buy first, and inside a vendor what can be
---bought before what cannot.
function Requirements.EvaluateAll(vendors)
    for _, vendor in ipairs(vendors) do
        Requirements.Evaluate(vendor)
        table.sort(vendor.items, function(a, b)
            if (a.reason == nil) ~= (b.reason == nil) then return a.reason == nil end
            return (a.name or "") < (b.name or "")
        end)
    end
    table.sort(vendors, function(a, b)
        if a.buyable ~= b.buyable then return a.buyable > b.buyable end
        if a.name ~= b.name then return a.name < b.name end
        return a.zone < b.zone
    end)
end
