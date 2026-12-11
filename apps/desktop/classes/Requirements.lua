-- ============================================================
-- housing-vendors / classes/Requirements.lua
-- Decides whether the player can buy a decor right now.
-- Gold is never checked. Currencies and items are counted; a reputation
-- need is compared with the player's standing, renown or friendship rank.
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

---Marks every decor of a vendor and the vendor itself.
---  cost.have      how many of that price part the player owns
---  need.state     "ok", "low" or "unknown"; need.current = the player's standing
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
