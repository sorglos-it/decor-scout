-- ============================================================
-- housing-vendors / classes/SourceText.lua
-- Reads the "how to get it" text the housing catalog shows for a decor.
--
-- Blizzard writes it as blocks separated by |n|n, one block per source.
-- A block holds lines separated by |n; each line is a coloured label,
-- |r, then the value. A line is recognised by its value, or by a game
-- string its label contains, so it reads alike in every language:
--   value with |Hcurrency: / |Hitem: links or a gold icon -> the price
--   label with the game's word for achievement             -> an achievement need;
--                                                            the next line names its category
--   label with the game's word for quest or renown          -> a need that cannot be checked, unless
--                                                            VendorNeeds.lua lists what the vendor asks
--   label with the word for a garrison building (lang/)     -> a need that cannot be checked
--   coloured line without a value                          -> a notice such as a holiday or the shop,
--                                                            which cannot be checked unless a
--                                                            holiday price lets the calendar decide
--   value "<faction> - <standing>" after the vendor line   -> a reputation need
--   label with the game's word for faction, other value    -> a need that cannot be checked
-- Needs come from the vendor's own block and from the blocks without a
-- price, which speak for the decor as a whole. An achievement belongs to
-- the decor too: often only the first of several vendors names it.
-- ============================================================
local _, ns = ...
local L = ns.L

local SourceText = {}
ns.SourceText = SourceText

-- Only vendors who come and go take these: Timewalking vendors stand there while their expansion's
-- Timewalking runs, an endeavor's traders while it does. Which one that is, the text does not say.
local EVENT_CURRENCIES = { [1166] = true, [3363] = true }   -- Timewarped Badge, Community Coupons

-- Only holiday vendors take these, and they stand there only while their holiday runs.
-- The calendar knows a holiday by its id and by its icons, which regional copies share.
local HOLIDAY_PRICES = {
    [264162] = { ids = { [141] = true },                -- Enchanted Snowflake: Feast of Winter Veil
                 icons = { [235482] = true, [235484] = true, [235485] = true } },
    [37829]  = { ids = { [372] = true },                -- Brewfest Prize Token: Brewfest
                 icons = { [235440] = true, [235441] = true, [235442] = true } },
    [33226]  = { ids = { [324] = true, [1405] = true }, -- Tricky Treat: Hallow's End
                 icons = { [235460] = true, [235461] = true, [235462] = true } },
}

-- Keeps empty parts, so a line keeps its position.
local function split(text, separator)
    local parts, from = {}, 1
    while true do
        local first, last = text:find(separator, from, true)
        if not first then
            parts[#parts + 1] = text:sub(from)
            return parts
        end
        parts[#parts + 1] = text:sub(from, first - 1)
        from = last + 1
    end
end

-- The blocks of a text, each as its lines; one text joins two blocks with "|n |n".
local function blocksOf(text)
    local blocks = split(((text or ""):gsub("|n[ \t]+|n", "|n|n")), "|n|n")
    for i, block in ipairs(blocks) do blocks[i] = split(block, "|n") end
    return blocks
end

local function uncolor(text)
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:]*:", ""):gsub("|r", ""))
end

-- What a reader sees: no colours, icons or link wrappers, trimmed.
local function plain(text)
    text = uncolor(text):gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|H.-|h(.-)|h", "%1")
    -- plain spaces only: in some locales %s also takes the last byte of a letter such as "à"
    return (text:gsub("^[ \t\r\n]+", ""):gsub("[ \t\r\n]+$", ""))
end

-- The label as a reader sees it, and the raw value after it; a line without a label is all value.
local function parts(line)
    if line:sub(1, 2) == "|c" then
        local first, last = line:find("|r", 3, true)
        if first then return plain(line:sub(1, first - 1)), line:sub(last + 1) end
    end
    return nil, line
end

local function isPrice(value)
    if value:find("|Hcurrency:", 1, true) or value:find("|Hitem:", 1, true) then return true end
    return value:lower():find("moneyframe", 1, true) ~= nil
end

-- "<faction> - <standing>": the last " - " splits, so a faction name may hold one. French texts
-- may write an en dash, some texts a no-break space, one Spanish text no space before the dash.
local function requirement(value)
    local readable = plain(value):gsub("\194\160", " "):gsub(" \226\128\147 ", " - ")
    local name, standing = readable:match("^(.*%S) ?%- (.+)$")
    if name then return { name = name, standing = standing } end
end

-- In any case, so compounds such as the German "Weltquest" count as well.
local function has(label, word)
    return word ~= nil and word ~= "" and label:lower():find(word:lower(), 1, true) ~= nil
end

-- An achievement line names the achievement; the line after it, its category.
local function achievement(lines, i)
    local label, value = parts(lines[i])
    if not (label and has(label, LOOT_JOURNAL_LEGENDARIES_SOURCE_ACHIEVEMENT)) then return end
    local nextLabel, nextValue = parts(lines[i + 1] or "")
    return { name = plain(value), category = nextLabel and has(nextLabel, CATEGORY) and plain(nextValue) or nil }
end

-- Adds what line i asks of the player to the offer. Reputation counts only where
-- `factions` is set: before the vendor's own line "a - b" may be anything.
local function readNeed(lines, i, offer, factions)
    local need = achievement(lines, i)
    if need then
        offer.achievements[#offer.achievements + 1] = need
        return
    end
    local label, value = parts(lines[i])
    if label then
        if has(label, CATEGORY) then return end   -- belongs to the achievement above it
        local listed = has(label, LOOT_JOURNAL_LEGENDARIES_SOURCE_QUEST) or has(label, LANDING_PAGE_RENOWN_LABEL)
        if listed or has(label, L.BUILDING_LABEL) then   -- no game string is this word in every language
            if not (listed and offer.known) then offer.unchecked[#offer.unchecked + 1] = plain(lines[i]) end
            return
        end
        if plain(value) == "" and label ~= "" then
            offer.notices[#offer.notices + 1] = plain(lines[i])
            return
        end
    end
    if factions then
        local need = requirement(value)
        if need then
            offer.factions[#offer.factions + 1] = need
        elseif label and has(label, FACTION) then   -- such as a Paragon need: one it cannot read blocks
            offer.unchecked[#offer.unchecked + 1] = plain(lines[i])
        end
    end
end

---Every currency and item of a price with the amount written in front of it.
---Gold is left out on purpose: it is never checked.
---@param value string
---@return table costs  { {kind = "currency"|"item", id = number, amount = number}, ... }
function SourceText.Costs(value)
    local costs, from = {}, 1
    while true do
        local first, last, kind, id = value:find("|H(%a+):(%d+)", from)
        if not first then return costs end
        if kind == "currency" or kind == "item" then
            -- thousands separators differ by language: dot, comma, space, no-break space
            local digits = uncolor(value:sub(from, first - 1)):match("(%d[%d%.,%s\194\160]*)$")
            local amount = digits and tonumber((digits:gsub("%D", ""))) or 1
            costs[#costs + 1] = { kind = kind, id = tonumber(id), amount = amount }
        end
        from = last + 1
    end
end

-- The label of a place: the game's word for zone, or that of another language, as some texts have it.
local function isZone(label)
    local said = label:lower()
    return said:find("^zon") ~= nil or LFG_TYPE_ZONE ~= nil and said:find(LFG_TYPE_ZONE:lower(), 1, true) == 1
end

---Every vendor the text names with a price, once for each of their places. A block names its vendor in
---the line above its places; a block without a price is no vendor's: a quest or a treasure has places too.
---@param text string|nil  catalog sourceText
---@return table vendors  { { name, zone }, ... } in the text's order
function SourceText.Vendors(text)
    local vendors = {}
    for _, lines in ipairs(blocksOf(text)) do
        local above, priced, found = nil, false, {}
        for _, line in ipairs(lines) do
            priced = priced or isPrice(line)
            -- 8 Spanish texts put the price's icon in front of the vendor line's label
            local label, value = parts((line:gsub("^|T.-|t", "")))
            if not (label and isZone(label)) then
                above = plain(value)
            elseif above then
                found[#found + 1] = { above, plain(value) }
            end
        end
        for _, vendor in ipairs(priced and found or {}) do vendors[#vendors + 1] = vendor end
    end
    return vendors
end

---What one vendor asks for a decor, read from the catalog's source text.
---The vendor's block is a block with a price: the first one that names the
---vendor, failing that the first one that names its zone, failing that the
---first of all when every one asks the same price.
---@param text string|nil     catalog sourceText
---@param vendorName string
---@param zoneName string|nil
---@param known boolean|nil   VendorNeeds.lua lists what the vendor asks: the text's quests and renown do not count
---@return table offer  { found = bool, costs = {...}, factions = { {name, standing}, ... },
---                       achievements = { {name, category}, ... }, unchecked = { text, ... },
---                       holiday = { ids = {[id] = true}, icons = {[fileID] = true} } or nil }
function SourceText.Offer(text, vendorName, zoneName, known)
    local named, zoned, priced, general = nil, nil, {}, {}
    local first, alike = nil, true   -- the first block's price, and whether every block asks the same
    for _, lines in ipairs(blocksOf(text)) do
        local price, vendorAt, zoneAt = "", nil, nil
        for i, line in ipairs(lines) do
            local _, value = parts(line)
            if isPrice(value) then
                price = price .. strtrim(value)   -- one text has a blank behind its last price
            else
                local readable = plain(value)
                if readable == vendorName and not vendorAt then vendorAt = i end
                if zoneName and zoneName ~= "" and readable == zoneName and not zoneAt then zoneAt = i end
            end
        end
        if price ~= "" then
            priced[#priced + 1] = lines
            first = first or price
            alike = alike and price == first
            if vendorAt and not named then named = { lines = lines, from = vendorAt + 1 } end
            if zoneAt and not zoned then zoned = { lines = lines, from = zoneAt + 1 } end
        else
            general[#general + 1] = lines
        end
    end

    local pick = named or zoned or (first and alike and { lines = priced[1], from = 1 }) or nil
    local offer = { found = pick ~= nil, costs = {}, factions = {}, achievements = {}, unchecked = {} }
    if not pick then return offer end
    offer.notices, offer.known = {}, known
    for i, line in ipairs(pick.lines) do
        local _, value = parts(line)
        if i >= pick.from and isPrice(value) then
            for _, cost in ipairs(SourceText.Costs(value)) do
                offer.costs[#offer.costs + 1] = cost
            end
        else
            readNeed(pick.lines, i, offer, i >= pick.from)
        end
    end
    for _, lines in ipairs(general) do
        for i in ipairs(lines) do readNeed(lines, i, offer, false) end
    end
    for _, lines in ipairs(priced) do
        if lines ~= pick.lines then
            for i in ipairs(lines) do
                local need = achievement(lines, i)
                if need then offer.achievements[#offer.achievements + 1] = need end
            end
        end
    end
    for _, cost in ipairs(offer.costs) do
        if cost.kind == "currency" and EVENT_CURRENCIES[cost.id] then
            offer.unchecked[#offer.unchecked + 1] = L.EVENT_VENDOR
        elseif cost.kind == "item" and HOLIDAY_PRICES[cost.id] then
            local holiday = HOLIDAY_PRICES[cost.id]
            offer.holiday = { ids = holiday.ids, icons = holiday.icons }   -- a table of its own: it gets a state
        end
    end
    -- A notice such as "Can only be acquired during Brewfest" cannot be checked, unless a holiday
    -- price lets the calendar decide. shortcut: every notice of such a decor is dropped, as all live
    -- ones name its holiday; read the holiday from the notice if one ever says something else.
    if not offer.holiday then
        for _, notice in ipairs(offer.notices) do offer.unchecked[#offer.unchecked + 1] = notice end
    end
    offer.notices, offer.known = nil, nil
    return offer
end
