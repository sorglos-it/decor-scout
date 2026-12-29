-- ============================================================
-- decor-scout / views/TrackerEntry.lua
-- The entry under the quests for a vendor the game does not lead to.
--
-- The game's own list there takes decor only with the vendor its
-- tracking names. For every other one this entry stands below that
-- list and looks like one of its sections. It is none: the game goes
-- through its sections together with the quests, and code of an add-on
-- among them can block the quests' item buttons in combat.
-- ============================================================
local _, ns = ...
local L = ns.L

local TrackerEntry = {}
ns.TrackerEntry = TrackerEntry

local WIDTH, INDENT = 260, 20   -- of a section in the game's list, and of the texts in it

local frame, title, line
local decorID   -- the decor the entry names, nil while there is none
local goal      -- the vendor it names

-- Below the last section of the game's list. While the game hides the list for being empty: where the list would
-- start, or where the player has moved it. Hidden while the player has the list collapsed.
-- shortcut: below a list that fills the screen's height the entry is out of sight; give it another place if
-- players report that.
local function place()
    local list = ObjectiveTrackerFrame
    local listed = list:IsShown()
    frame:ClearAllPoints()
    if listed then
        -- the list's background ends with its last section; it starts 30 left of the list
        frame:SetPoint("TOPLEFT", list.NineSlice, "BOTTOMLEFT", 30, 0)
    elseif list:IsInDefaultPosition() then
        -- the game places the list only when it fills: 15 below the start of its column on the right
        local point, to, toPoint, x, y = GetRightManagedFrameContainer():GetPoint()
        frame:SetPoint(point, to, toPoint, x, y - 15)
    else
        frame:SetPoint("TOPLEFT", list)
    end
    frame:SetShown(decorID ~= nil and not (listed and list:IsCollapsed()))
end

local function newText(above, x, y, style)
    local text = frame:CreateFontString(nil, "ARTWORK", "ObjectiveTrackerLineFont")
    text:SetPoint("TOPLEFT", above, "BOTTOMLEFT", x, y)
    text:SetWidth(WIDTH - INDENT)
    local color = OBJECTIVE_TRACKER_COLOR[style]
    text:SetTextColor(color.r, color.g, color.b)
    return text
end

-- The pin the game's list has left of a name: a click on it leads there. It lights up under the mouse.
local function addPin(button, layer, atlas)
    local pin = button:CreateTexture(nil, layer)
    pin:SetAtlas(atlas)
    pin:SetSize(32, 32)
    pin:SetPoint("CENTER", title, "TOPLEFT", -17, -5)
end

local function create()
    frame = CreateFrame("Frame", nil, UIParent)
    frame:SetFrameStrata("LOW")
    frame:SetSize(WIDTH, 26)   -- the heading; the texts hang below it
    if frame.SetRolesets then frame:SetRolesets("objectives") end   -- goes with the list, as in a pet battle
    local bar = frame:CreateTexture(nil, "BACKGROUND")
    bar:SetAtlas("UI-QuestTracker-Secondary-Objective-Header", true)
    bar:SetPoint("CENTER")
    local heading = frame:CreateFontString(nil, "ARTWORK", "ObjectiveTrackerHeaderFont")
    heading:SetPoint("LEFT", 7, 0)
    heading:SetText(L.TITLE)
    title = newText(frame, INDENT, -10, "Header")
    line = newText(title, 0, -4, "Normal")
    line:SetIndentedWordWrap(true)

    local button = CreateFrame("Button", nil, frame)
    button:SetPoint("TOPLEFT", title, -27, 5)   -- the pin is part of it
    button:SetPoint("BOTTOMRIGHT", line)
    addPin(button, "ARTWORK", "waypoint-mappin-minimap-untracked")
    addPin(button, "HIGHLIGHT", "waypoint-mappin-minimap-tracked")
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", function(self, mouse)
        if mouse == "LeftButton" then return ns.VendorList.OnClick(goal) end
        MenuUtil.CreateContextMenu(self, function(_, menu)
            menu:CreateButton(OBJECTIVES_STOP_TRACKING, ns.Waypoint.Stop)
        end)
    end)

    frame:RegisterEvent("HOUSE_DECOR_ADDED_TO_CHEST")
    frame:SetScript("OnEvent", function(_, _, _, added)
        if added == decorID then return ns.Waypoint.Stop() end   -- bought
        for i, item in ipairs(decorID and goal.items or {}) do
            if item.decorID == added then   -- bought as well: a click on the entry must not count it as buyable
                table.insert(goal.owned, table.remove(goal.items, i).name)
                return ns.Requirements.Evaluate(goal)   -- the vendor's row in the window has the same list
            end
        end
    end)
    ObjectiveTrackerFrame:HookScript("OnShow", place)
    ObjectiveTrackerFrame:HookScript("OnHide", place)
    hooksecurefunc(ObjectiveTrackerFrame, "SetCollapsed", place)
    hooksecurefunc(ObjectiveTrackerFrame, "UpdateSystem", place)   -- a layout of the edit mode moves the list
end

---Names a vendor and the first decor to buy there, in the words the game's list has for tracked decor.
function TrackerEntry.Show(vendor)
    if not frame then create() end
    local item = vendor.items[1]
    decorID, goal = item.decorID, vendor
    title:SetText(item.name or "")
    local seller = vendor.zone == "" and CONTENT_TRACKING_VENDOR_FORMAT:format(vendor.name)
        or CONTENT_TRACKING_VENDOR_ZONE_FORMAT:format(vendor.name, vendor.zone)
    line:SetText(CONTENT_TRACKING_OBJECTIVE_FORMAT:format(seller))
    place()
end

function TrackerEntry.Hide()
    decorID = nil
    if frame then frame:Hide() end
end
