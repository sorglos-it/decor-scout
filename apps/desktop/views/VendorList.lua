-- ============================================================
-- decor-scout / views/VendorList.lua
-- The window: one row per vendor that sells decor the player is
-- missing. Hovering a row lists that decor with its price, and names
-- what the player has from there already; a click sets the waypoint,
-- and says what blocks when nothing can be bought.
-- ============================================================
local _, ns = ...
local L = ns.L

local VendorList = {}
ns.VendorList = VendorList

local WIDTH, HEIGHT = 380, 480
local ROW_HEIGHT = 40
local TIP_ITEMS = 12          -- decor named per tooltip, missing and owned each; the rest is only counted
local QUESTION_MARK = 134400  -- icon for decor that has none of its own

local frame, scrollBox, statusText, emptyText

local function paint(color, text)
    return color:WrapTextInColorCode(text)
end

-- "750 [icon]" per price part; "300/750 [icon]" in red when the player has too little.
local function priceText(item)
    if not item.found then return paint(GRAY_FONT_COLOR, L.TIP_PRICE_UNREAD) end
    local Requirements, parts = ns.Requirements, {}
    for _, cost in ipairs(item.costs) do
        local name, icon = Requirements.CostInfo(cost)
        local amount = Requirements.Number(cost.amount)
        local symbol = icon and ("|T" .. icon .. ":0|t") or name
        local have = cost.have or 0
        if have < cost.amount then
            parts[#parts + 1] = paint(RED_FONT_COLOR, Requirements.Number(have) .. "/" .. amount .. " " .. symbol)
        else
            parts[#parts + 1] = amount .. " " .. symbol
        end
    end
    return table.concat(parts, "  ")
end

-- One need under a decor: green when met, red when not, gray when it cannot be checked.
local function needText(text, need)
    if need.state == "unknown" then
        return paint(GRAY_FONT_COLOR, text .. " (" .. L.TIP_UNSURE .. ")")
    end
    if need.current then text = L.TIP_STANDING:format(text, need.current) end
    return paint(need.state == "ok" and GREEN_FONT_COLOR or RED_FONT_COLOR, text)
end

local function showTooltip(row)
    local vendor = row.vendor
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetText(vendor.name, HIGHLIGHT_FONT_COLOR:GetRGB())
    if vendor.zone ~= "" then GameTooltip:AddLine(vendor.zone, NORMAL_FONT_COLOR:GetRGB()) end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.TIP_MISSING, NORMAL_FONT_COLOR:GetRGB())
    for i, item in ipairs(vendor.items) do
        if i > TIP_ITEMS then
            GameTooltip:AddLine(L.TIP_MORE:format(#vendor.items - TIP_ITEMS), GRAY_FONT_COLOR:GetRGB())
            break
        end
        local r, g, b = (item.reason and DISABLED_FONT_COLOR or HIGHLIGHT_FONT_COLOR):GetRGB()
        GameTooltip:AddDoubleLine(item.name or "", priceText(item), r, g, b, 1, 1, 1)
        for _, need in ipairs(item.needs) do GameTooltip:AddLine("   " .. needText(need.text, need)) end
        for _, need in ipairs(item.factions) do
            GameTooltip:AddLine("   " .. needText(L.REASON_FACTION:format(need.name, need.standing), need))
        end
        for _, need in ipairs(item.achievements) do
            GameTooltip:AddLine("   " .. needText(L.REASON_ACHIEVEMENT:format(need.name), need))
        end
        if item.holiday then GameTooltip:AddLine("   " .. needText(L.EVENT_VENDOR, item.holiday)) end
        for _, text in ipairs(item.unchecked) do
            GameTooltip:AddLine("   " .. needText(text, { state = "unknown" }))
        end
    end
    local owned = vendor.owned
    if #owned > 0 then
        local names = table.concat(owned, " / ", 1, math.min(#owned, TIP_ITEMS))   -- some names hold a comma
        if #owned > TIP_ITEMS then names = names .. " " .. L.TIP_MORE:format(#owned - TIP_ITEMS) end
        local r, g, b = GRAY_FONT_COLOR:GetRGB()
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L.TIP_OWNED:format(names), r, g, b, true)   -- true: may wrap
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.TIP_CLICK, GREEN_FONT_COLOR:GetRGB())
    GameTooltip:Show()
end

-- Rows are recycled while scrolling: the parts are made once, the content on every call.
local function initRow(row, vendor)
    if not row.icon then
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(32, 32)
        row.icon:SetPoint("LEFT", 4, 0)
        row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        row.name:SetPoint("TOPLEFT", 44, -5)
        row.name:SetPoint("TOPRIGHT", -100, -5)
        row.name:SetJustifyH("LEFT")
        row.name:SetWordWrap(false)
        row.detail = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        row.detail:SetPoint("TOPLEFT", 44, -23)
        row.detail:SetPoint("TOPRIGHT", -8, -23)
        row.detail:SetJustifyH("LEFT")
        row.detail:SetWordWrap(false)
        row.count = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        row.count:SetPoint("TOPRIGHT", -8, -6)
        row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        row:SetScript("OnClick", function(self) VendorList.OnClick(self.vendor) end)
        row:SetScript("OnEnter", showTooltip)
        row:SetScript("OnLeave", GameTooltip_Hide)
    end
    row.vendor = vendor
    local blocked = vendor.buyable == 0
    local first = vendor.items[1]
    if first and first.atlas and not first.icon then
        row.icon:SetAtlas(first.atlas)
    else
        row.icon:SetTexture(first and first.icon or QUESTION_MARK)
        row.icon:SetTexCoord(0, 1, 0, 1)
    end
    row.icon:SetDesaturated(blocked)
    row.name:SetFontObject(blocked and GameFontDisable or GameFontNormal)
    row.name:SetText(vendor.name)
    row.detail:SetText(blocked and vendor.reason or vendor.zone)
    row.detail:SetTextColor((blocked and RED_FONT_COLOR or GRAY_FONT_COLOR):GetRGB())
    row.count:SetText(L.COUNT:format(vendor.buyable, #vendor.items))
    if GameTooltip:IsOwned(row) then showTooltip(row) end
end

local function create()
    frame = CreateFrame("Frame", "DecorScoutFrame", UIParent, "ButtonFrameTemplate")
    frame:Hide()
    ButtonFrameTemplate_HidePortrait(frame)
    frame:SetTitle(L.TITLE)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    -- not frame.StartMoving itself: the drag's mouse button would land in its first argument
    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        self:SetUserPlaced(false)   -- otherwise the game stores the place for the next login
    end)
    frame:HookScript("OnShow", ns.OnShow)
    frame:HookScript("OnHide", ns.OnHide)
    tinsert(UISpecialFrames, frame:GetName())   -- Escape closes it

    statusText = frame.Inset:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    statusText:SetPoint("TOPLEFT", 8, -6)
    statusText:SetPoint("TOPRIGHT", -8, -6)
    statusText:SetHeight(26)
    statusText:SetJustifyH("LEFT")
    statusText:SetJustifyV("TOP")

    scrollBox = CreateFrame("Frame", nil, frame.Inset, "WowScrollBoxList")
    scrollBox:SetPoint("TOPLEFT", 4, -34)
    scrollBox:SetPoint("BOTTOMRIGHT", -20, 4)
    local scrollBar = CreateFrame("EventFrame", nil, frame.Inset, "MinimalScrollBar")
    scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 6, 0)
    scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 6, 0)
    local view = CreateScrollBoxListLinearView()
    view:SetElementExtent(ROW_HEIGHT)
    view:SetElementInitializer("Button", initRow)
    ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)

    emptyText = frame.Inset:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    emptyText:SetPoint("TOPLEFT", scrollBox, "TOPLEFT", 16, -24)
    emptyText:SetPoint("TOPRIGHT", scrollBox, "TOPRIGHT", -16, -24)
    emptyText:Hide()

    local rescan = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    rescan:SetSize(140, 22)
    rescan:SetPoint("BOTTOMRIGHT", -6, 3)
    rescan:SetText(L.RESCAN)
    rescan:SetScript("OnClick", ns.Rescan)
end

function VendorList.Toggle()
    if not frame then create() end
    frame:SetShown(not frame:IsShown())
end

function VendorList.SetStatus(text)
    if statusText then statusText:SetText(text) end
end

---Fills the list; `empty` explains a list without vendors.
function VendorList.SetVendors(vendors, empty)
    if not scrollBox then return end
    scrollBox:SetDataProvider(CreateDataProvider(vendors), ScrollBoxConstants.RetainScrollPosition)
    emptyText:SetText(empty)
    emptyText:SetShown(#vendors == 0)
end

---A click on a row: waypoint to the vendor, and what blocks when nothing there can be bought.
function VendorList.OnClick(vendor)
    ns.Requirements.Evaluate(vendor)   -- check again: currencies, reputation, achievements or the holiday may have changed
    if vendor.buyable == 0 then ns.Print(vendor.reason) end
    -- decor the player tracks already takes no new tracking slot, and the game allows only 15
    local pick
    for _, item in ipairs(vendor.items) do
        if ns.Scanner.LeadsTo(item.decorID, vendor) then
            if C_ContentTracking.IsTracking(Enum.ContentTrackingType.Decor, item.decorID) then
                pick = item
                break
            end
            pick = pick or item
        end
    end
    if pick then ns.Waypoint.Go(vendor, pick.decorID) else ns.Waypoint.GoToSpot(vendor) end
end
