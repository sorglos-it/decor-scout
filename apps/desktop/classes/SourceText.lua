-- ============================================================
-- housing-vendors / classes/SourceText.lua
-- Reads the "how to get it" text the housing catalog shows for a decor.
--
-- Blizzard writes it as blocks separated by |n|n, one block per source.
-- A block holds lines separated by |n; each line is a coloured label,
-- |r, then the value. Add-ons cannot read the label words, so a line is
-- recognised by its value alone:
--   value with |Hcurrency: / |Hitem: links or a gold icon -> the price
--   value "<faction> - <standing>"                       -> a reputation need
-- ============================================================
local _, ns = ...

local SourceText = {}
ns.SourceText = SourceText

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

local function uncolor(text)
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:]*:", ""):gsub("|r", ""))
end

-- What a reader sees: no colours, icons or link wrappers, trimmed.
local function plain(text)
    text = uncolor(text):gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|H.-|h(.-)|h", "%1")
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Everything after the label; a line without a label is all value.
local function valueOf(line)
    if line:sub(1, 2) == "|c" then
        local _, labelEnd = line:find("|r", 3, true)
        if labelEnd then return line:sub(labelEnd + 1) end
    end
    return line
end

local function isPrice(value)
    if value:find("|Hcurrency:", 1, true) or value:find("|Hitem:", 1, true) then return true end
    return value:lower():find("moneyframe", 1, true) ~= nil
end

-- "<faction> - <standing>": the last " - " splits, so a faction name may hold one.
local function requirement(value)
    local name, standing = plain(value):match("^(.+) %- (.+)$")
    if name then return { name = name, standing = standing } end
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

---What one vendor asks for a decor, read from the catalog's source text.
---The vendor's block is found by its name; failing that by its zone, and
---failing that it must be the only block with a price.
---@param text string|nil     catalog sourceText
---@param vendorName string   name from the content tracking
---@param zoneName string|nil zone from the content tracking
---@return table offer  { found = bool, costs = {...}, factions = { {name, standing}, ... } }
function SourceText.Offer(text, vendorName, zoneName)
    local named, zoned, priced = nil, nil, {}
    for _, block in ipairs(split(text or "", "|n|n")) do
        local lines, hasPrice, vendorAt, zoneAt = split(block, "|n"), false, nil, nil
        for i, line in ipairs(lines) do
            local value = valueOf(line)
            if isPrice(value) then
                hasPrice = true
            else
                local readable = plain(value)
                if readable == vendorName and not vendorAt then vendorAt = i end
                if zoneName and zoneName ~= "" and readable == zoneName and not zoneAt then zoneAt = i end
            end
        end
        if hasPrice then
            priced[#priced + 1] = lines
            if vendorAt and not named then named = { lines = lines, from = vendorAt + 1 } end
            if zoneAt and not zoned then zoned = { lines = lines, from = zoneAt + 1 } end
        end
    end

    local pick = named or zoned or (#priced == 1 and { lines = priced[1], from = 1 }) or nil
    local offer = { found = pick ~= nil, costs = {}, factions = {} }
    if not pick then return offer end
    for i = pick.from, #pick.lines do
        local value = valueOf(pick.lines[i])
        if isPrice(value) then
            for _, cost in ipairs(SourceText.Costs(value)) do
                offer.costs[#offer.costs + 1] = cost
            end
        else
            local need = requirement(value)
            if need then offer.factions[#offer.factions + 1] = need end
        end
    end
    return offer
end
