-- decor-scout / tests/test_VendorList.lua
-- A click leads to the vendor, and says what blocks when nothing there can be bought.
local _, ns = ...

local have = 800
C_CurrencyInfo = { GetCurrencyInfo = function() return { name = "Crystals", quantity = have, iconFileID = 1 } end }
ns.Waypoint.Go = function(v, decorID) sentTo, sent = v, decorID end
ns.Waypoint.GoToSpot = function(v) spotted = v end
-- decor for which the game's tracking leads to another vendor who sells it too
local elsewhere = {}
ns.Scanner.LeadsTo = function(decorID, v)
    ok(v.items, "asked for the clicked vendor")
    return not elsewhere[decorID]
end
local tracking = {}
C_ContentTracking = {
    IsTracking = function(kind, id)
        eq(kind, Enum.ContentTrackingType.Decor, "kind")
        return tracking[id] == true
    end,
}

local function vendor()
    return { name = "Jorid", zone = "Dornogal", items = {
        { decorID = 7, name = "Chair", needs = {}, costs = { { kind = "currency", id = 3316, amount = 750 } },
          factions = {}, achievements = {}, unchecked = {}, found = true },
    } }
end

local function table8()
    return { decorID = 8, name = "Table", needs = {}, costs = {}, factions = {}, achievements = {}, unchecked = {}, found = true }
end

local PREFIX = "|cff1786c5Decor Scout:|r "

test("a click leads to a vendor where nothing can be bought too, and says what blocks", function()
    local v = vendor()
    ns.Requirements.Evaluate(v)
    eq(v.buyable, 1, "buyable at the search")
    have = 50
    ns.VendorList.OnClick(v)
    eq(sent, 7, "sent")
    eq(sentTo, v, "to the clicked vendor")
    eq(printed[1], PREFIX .. "Not enough Crystals: 50 of 750", "reason")
end)

test("a click leads to a vendor where something can be bought, and says nothing of its own", function()
    local v = vendor()
    ns.VendorList.OnClick(v)
    eq(sent, 7, "sent")
    eq(sentTo, v, "to the clicked vendor")
    eq(#printed, 0, "nothing blocks")
end)

test("a click goes through decor that can be bought before decor that cannot", function()
    have = 100
    local v = vendor()
    v.items[2] = table8()
    ns.Requirements.EvaluateAll({ v })
    ns.VendorList.OnClick(v)
    eq(sent, 8, "the decor that can be bought")
    eq(#printed, 0, "one of them can be bought")
end)

test("a click goes through decor the player tracks already, also when that cannot be bought", function()
    have = 100
    local v = vendor()
    v.items[2] = table8()
    ns.Requirements.EvaluateAll({ v })
    tracking[7] = true   -- the one that cannot be bought: the way is the same, and it takes no new tracking slot
    ns.VendorList.OnClick(v)
    eq(sent, 7, "the tracked one")
end)

test("a click sends once, to the first decor", function()
    local calls = 0
    ns.Waypoint.Go = function(v, decorID) calls = calls + 1; sentTo, sent = v, decorID end
    local v = vendor()
    v.items[2] = table8()
    ns.VendorList.OnClick(v)
    eq(calls, 1, "sent once")
    eq(sent, 7, "the first one")
end)

test("a click prefers decor of the vendor the player tracks already: it takes no new tracking slot", function()
    local v = vendor()
    v.items[2] = table8()
    tracking[8] = true
    ns.VendorList.OnClick(v)
    eq(sent, 8, "the tracked one")
end)

test("a click names in chat what its row names", function()
    have = 5
    local v = vendor()
    table.insert(v.items, 1, { decorID = 8, name = "Table", needs = {}, costs = { { kind = "currency", id = 3316, amount = 10 } },
                               factions = {}, achievements = {}, unchecked = {}, found = true })
    ns.Requirements.EvaluateAll({ v })
    local row = v.reason
    eq(row, "Not enough Crystals: 5 of 750", "the row names the tooltip's first decor")
    ns.VendorList.OnClick(v)
    eq(printed[1], PREFIX .. row, "the chat names what the row names")
end)

test("a click names the reason as it stands at the click, not at the search", function()
    have = 5
    local v = vendor()
    ns.Requirements.EvaluateAll({ v })
    eq(v.reason, "Not enough Crystals: 5 of 750", "the reason at the search")
    have = 600
    ns.VendorList.OnClick(v)
    eq(printed[1], PREFIX .. "Not enough Crystals: 600 of 750", "the reason at the click")
end)

local function moved(id)
    local item = table8()
    item.decorID, elsewhere[id] = id, true
    return item
end

test("a click goes through decor the game leads to this vendor for, not through decor it leads elsewhere for", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1), moved(2), table8() } }
    tracking[2] = true   -- tracked or not: the game would lead to the other vendor
    ns.VendorList.OnClick(v)
    eq(sent, 8, "sent")
    eq(spotted, nil, "the game knows the way")
end)

test("decor that cannot be bought shows the way too, where the rest would lead elsewhere", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1), moved(2), table8() } }
    v.items[3].found = false   -- the only decor the game leads here for cannot be bought
    ns.VendorList.OnClick(v)
    eq(sent, 8, "sent")
    eq(spotted, nil, "the game knows the way")
    eq(#printed, 0, "the other two can be bought")
end)

test("a click on a vendor the game leads elsewhere for goes to the add-on's own spot", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1), moved(2) } }
    tracking[1] = true
    ns.VendorList.OnClick(v)
    eq(spotted, v, "to the clicked vendor")
    eq(sent, nil, "nothing tracked")
    eq(#printed, 0, "both can be bought")
end)

test("a click goes to the add-on's own spot of a vendor where nothing can be bought, too", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1) } }
    v.items[1].found = false
    ns.VendorList.OnClick(v)
    eq(spotted, v, "to the clicked vendor")
    eq(sent, nil, "nothing tracked")
    eq(printed[1], PREFIX .. "Price could not be read.", "reason")
end)

test("among several decor the game leads here for, the first one or a tracked one is taken", function()
    local v = { name = "Ren", zone = "Founder's Point", items = { moved(1), table8(), table8() } }
    v.items[3].decorID = 9
    ns.VendorList.OnClick(v)
    eq(sent, 8, "the first")
    tracking[9] = true
    ns.VendorList.OnClick(v)
    eq(sent, 9, "the tracked one")
end)

-- The window in outline: a part takes the calls below and hands out further parts. Kept are the function that
-- fills a row, a row's scripts and the tooltip, once it is shown. Calls by the names the game has: any other fails.
local CALLS = " CreateFontString CreateTexture EnableMouse GetName Hide HookScript IsShown RegisterForDrag SetAtlas "
    .. "SetClampedToScreen SetDesaturated SetElementExtent SetElementInitializer SetFontObject SetHeight "
    .. "SetHighlightTexture SetJustifyH SetJustifyV SetMovable SetPoint SetScript SetShown SetSize SetText SetTexCoord "
    .. "SetTextColor SetTexture SetTitle SetWordWrap "
local known, fillRow = CreateFrame, nil   -- the stub's: it fails on a frame type the game does not know
local function part()
    return setmetatable({}, { __index = function(_, name)
        if name == "Inset" then return part() end
        if not CALLS:find(" " .. name .. " ", 1, true) then return nil end   -- or a field of the add-on's own: row.icon
        return function(self, key, value)
            if name == "SetElementInitializer" then fillRow = value end
            if name == "SetScript" then rawset(self, key, value) end
            if name == "SetText" then eq(type(key), "string", "text") end
            return part()
        end
    end })
end
local function color(name)
    return { GetRGB = function() return name, name, name end, WrapTextInColorCode = function(_, text) return text end }
end
local function tooltip(v)
    local lines, shown
    CreateFrame, CreateScrollBoxListLinearView = function(kind) known(kind) return part() end, part
    ButtonFrameTemplate_HidePortrait, tinsert = function() end, table.insert
    ScrollUtil = { InitScrollBoxListWithScrollBar = function() end }
    GRAY_FONT_COLOR, RED_FONT_COLOR, GREEN_FONT_COLOR = color("gray"), color("red"), color("green")
    HIGHLIGHT_FONT_COLOR, NORMAL_FONT_COLOR, DISABLED_FONT_COLOR = color("white"), color("gold"), color("dim")
    GameTooltip = {
        SetOwner = function(_, owner, anchor)
            eq(type(owner) .. " " .. anchor, "table ANCHOR_RIGHT", "owner and anchor")
            lines = {}
        end,
        SetText = function(_, text) eq(text, v.name, "title") end,
        Show = function() shown = table.concat(lines, "\n") end,
        IsOwned = function() return false end,
        AddLine = function(_, text, r, g, b, wrap)
            ok(g == r and b == r and (wrap == nil or wrap == true), "AddLine: text, r, g, b, wrap")
            lines[#lines + 1] = text .. (r and " <" .. r .. ">" or "") .. (wrap and " <wrap>" or "")
        end,
        AddDoubleLine = function(_, left, right, r, g, b, r2, g2, b2)
            ok(g == r and b == r and r2 and g2 == r2 and b2 == r2, "AddDoubleLine: left, right, r, g, b, r, g, b")
            lines[#lines + 1] = left .. " = " .. right .. " <" .. r .. ">"
        end,
    }
    if not fillRow then ns.VendorList.Toggle() end
    ns.Requirements.Evaluate(v)
    local row = part()
    fillRow(row, v)
    row.OnEnter(row)
    return shown
end

test("a row's tooltip lists what is missing at the vendor, then names what the player has from there", function()
    local v = vendor()
    v.owned = { "Bench" }
    eq(tooltip(v), "Dornogal <gold>\n \nDecor you are missing: <gold>\nChair = 750 |T1:0|t <white>\n \n"
        .. "You already own: Bench <gray> <wrap>\n \nClick to set a waypoint. <green>", "with both")
    v.owned = {}
    eq(tooltip(v), "Dornogal <gold>\n \nDecor you are missing: <gold>\nChair = 750 |T1:0|t <white>\n \n"
        .. "Click to set a waypoint. <green>", "nothing owned, no line about it")
end)

test("the tooltip names twelve decor the player has, and counts the rest", function()
    local v = vendor()
    v.owned = {}
    for i = 1, 12 do v.owned[i] = "D" .. i end
    -- no commas between them: some names hold one
    local twelve = "You already own: D1 / D2 / D3 / D4 / D5 / D6 / D7 / D8 / D9 / D10 / D11 / D12"
    ok(tooltip(v):find(twelve .. " <gray>", 1, true), "twelve: " .. tooltip(v))
    v.owned[13] = "D13"
    ok(tooltip(v):find(twelve .. " and 1 more <gray>", 1, true), "thirteen: " .. tooltip(v))
end)
