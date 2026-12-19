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
-- read at first use, dropped by the event frame below: [folded name] = { {id, name, category = folded
-- title, words = its words}, ... }, [folded title] = true and [id] = true
local achievementsByName, categoryTitles, achievementIDs

-- A faction name in any letter case and with plain spaces: some texts write a name unlike the list.
local function factionKey(name)
    return (name:gsub("\194\160", " "):lower())
end

-- The key without a leading article: some texts write `The Golden Lotus` where the list has `Golden Lotus`.
local function withoutArticle(key)
    local first, rest = key:match("^(%S+) (.+)$")
    if first and (" " .. L.ARTICLES .. " "):find(" " .. first .. " ", 1, true) then return rest end
end

-- The source text names a faction, the API wants its id. The game gives a few names to two factions.
local function factionIndex()
    if factionByName then return factionByName end
    factionByName = {}
    for id = 1, LAST_FACTION_ID do
        local data = C_Reputation.GetFactionDataByID(id)
        if data and data.name and data.name ~= "" and (not data.isHeader or data.isHeaderWithRep) then
            local key = factionKey(data.name)
            factionByName[key] = factionByName[key] or {}
            table.insert(factionByName[key], id)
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
Requirements.Fold = fold

-- A title by its words, lower-cased, with punctuation as a word break, set between spaces
-- (" the war within "), so that one title holds another only as whole words: `Berufe` does not hold `Ruf`.
local function words(text)
    local plain = text:gsub("\226\128.", " "):gsub("\194.", " "):lower():gsub("[%s%p%c]+", " ")
    return " " .. plain:match("^ *(.-) *$") .. " "
end

-- The source text names an achievement and its category; the API wants ids. The index holds the
-- rows Blizzard's achievement window shows and every step of their series: the window shows a
-- series as one row, any step can be a need, and a series may branch. Each achievement keeps the
-- title of its own category. One name may stand twice, in two categories or for two achievements.
local function achievementIndex()
    if achievementsByName then return achievementsByName, categoryTitles end
    local byName, known, titles, seen, ids, found = {}, {}, {}, {}, {}, false
    local categories = GetCategoryList() or {}
    for _, categoryID in ipairs(categories) do
        local title = GetCategoryInfo(categoryID)
        if title then
            titles[categoryID] = { folded = fold(title), words = words(title) }
            known[titles[categoryID].folded] = true
        end
    end
    -- from id along step, up to an achievement already indexed: each is read once, so links that loop end
    local function walk(id, step)
        while id and not seen[id] do
            seen[id] = true
            local _, name = GetAchievementInfo(id)
            if name then
                local key = fold(name)
                byName[key] = byName[key] or {}
                local title = titles[GetAchievementCategory(id)] or {}
                table.insert(byName[key], { id = id, name = name, category = title.folded, words = title.words })
                ids[id] = true
                found = true
            end
            id = step(id)
        end
    end
    for _, categoryID in ipairs(categories) do
        for i = 1, (GetCategoryNumAchievements(categoryID) or 0) do
            local row = GetAchievementInfo(categoryID, i)
            if row and not seen[row] then
                walk(row, GetPreviousAchievement)                   -- the row and the steps before it
                walk(GetNextAchievement(row), GetNextAchievement)   -- the steps after it
            end
        end
    end
    if found then achievementsByName, categoryTitles, achievementIDs = byName, known, ids end   -- an empty answer is asked again
    return byName, known
end

-- An achievement earned now may only now show in the window (hidden ones, Feats of Strength), so the next
-- check reads the window again. One the index holds already changes nothing, and reading costs a long frame.
-- The account's achievement list may arrive after the first check: then it is read again, once.
local earned = CreateFrame("Frame")
earned:RegisterEvent("ACHIEVEMENT_EARNED")
earned:RegisterEvent("RECEIVED_ACHIEVEMENT_LIST")
earned:SetScript("OnEvent", function(self, event, id)
    if event == "RECEIVED_ACHIEVEMENT_LIST" then
        self:UnregisterEvent(event)
    elseif achievementIDs and achievementIDs[id] then
        return
    end
    achievementsByName = nil
end)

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

-- One faction against one reputation need: "ok", "low" or "unknown", and the player's standing.
local function standing(id, need)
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
        local label = "FACTION_STANDING_LABEL" .. current
        -- as the reputation window names it: a female character reads the female form
        return current >= needed and "ok" or "low", UnitSex("player") == 3 and _G[label .. "_FEMALE"] or _G[label]
    end
    -- friendship ranks have names only: provable are "this very rank" and "the top rank"
    if isFriend then
        local ranks = C_GossipInfo.GetFriendshipReputationRanks(id)
        local top = ranks and (ranks.maxLevel or 0) > 0 and (ranks.currentLevel or 0) >= ranks.maxLevel
        if top or friend.reaction == need.standing then return "ok", friend.reaction end
    end
    return "unknown", isFriend and friend.reaction or nil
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
    -- a name the game gives two factions counts only when both answer alike
    local index, key = factionIndex(), factionKey(need.name)
    local state, current
    for _, id in ipairs(index[key] or index[withoutArticle(key) or key] or {}) do
        local answer, now = standing(id, need)
        if state and answer ~= state then return "unknown" end
        state, current = answer, now
    end
    return state or "unknown", current
end

---Compares one achievement need with the account.
---@param need table  { name = achievement, category = its category, both as printed }
---@return string state  "ok", "low" or "unknown"
function Requirements.Achievement(need)
    local byName, titles = achievementIndex()
    local named = byName[fold(need.name)] or {}
    local category = need.category and fold(need.category)
    if category then
        -- The text's category picks; texts write some titles their own way, so next a title that
        -- holds its words or whose words it holds. A title the window knows, with no namesake near it,
        -- may stand for an achievement the window leaves out (the other faction's, hidden ones): then
        -- no namesake elsewhere decides. A title the window does not know is the text's own: every
        -- namesake counts.
        local said, same, near = words(need.category), {}, {}
        for _, found in ipairs(named) do
            if found.category == category then same[#same + 1] = found end
            local title = found.words
            if title and (title:find(said, 1, true) or said:find(title, 1, true)) then near[#near + 1] = found end
        end
        if same[1] then named = same
        elseif near[1] then named = near
        elseif titles[category] then named = {}
        end
    end
    local ids, exact = {}, {}
    for _, found in ipairs(named) do
        ids[#ids + 1] = found.id
        if found.name == need.name then exact[#exact + 1] = found.id end   -- letter case may tell two apart
    end
    if exact[1] then ids = exact end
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
        -- with the calendar's Holidays filter off, its list leaves every holiday out
        if C_CVar.GetCVarBool("calendarShowHolidays") == false then return "unknown" end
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
---  need.state     "ok", "low" or "unknown", for reputation and achievement needs (item.holiday.state
---                 likewise); unchecked lines always block. need.current = the player's standing (reputation)
---  item.reason    why it cannot be bought now; nil = it can
---  vendor.buyable how many decor can be bought now
---  vendor.reason  the first thing that blocks, in the decor's current order: a click prints it;
---                 EvaluateAll sorts the decor afterwards and names the first, for the row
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
        -- the row names the reason its tooltip lists first, as a click's chat line does
        for _, item in ipairs(vendor.items) do
            if item.reason then
                vendor.reason = item.reason
                break
            end
        end
    end
    table.sort(vendors, function(a, b)
        if a.buyable ~= b.buyable then return a.buyable > b.buyable end
        if a.name ~= b.name then return a.name < b.name end
        return a.zone < b.zone
    end)
end
