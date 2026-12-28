-- housing-vendors / tests/test_TrackerEntry.lua
-- The add-on's own entry below the game's list under the quests.
local _, ns = ...
local Entry = ns.TrackerEntry

CONTENT_TRACKING_OBJECTIVE_FORMAT = "- %s"
CONTENT_TRACKING_VENDOR_FORMAT, CONTENT_TRACKING_VENDOR_ZONE_FORMAT = "Vendor: %s", "Vendor: %s in %s"
OBJECTIVES_STOP_TRACKING = "Untrack"
UIParent = {}
OBJECTIVE_TRACKER_COLOR = { Header = { r = 0.75, g = 0.61, b = 0 }, Normal = { r = 0.8, g = 0.8, b = 0.8 } }

-- What the entry is drawn with, by the names the game has: any other name fails.
local DRAWS = { "SetSize", "SetWidth", "SetFrameStrata", "SetAtlas", "SetTextColor", "SetIndentedWordWrap" }
local texts = {}
local rolesets = true   -- older clients have none
local function drawable(region)
    region.shown, region.points = true, {}
    for _, name in ipairs(DRAWS) do region[name] = function() end end
    if rolesets then function region:SetRolesets(names) self.rolesets = names end end
    function region:RegisterForClicks(clicks) self.clicks = clicks end
    function region:SetText(text) self.text = text end
    function region:ClearAllPoints() self.points = {} end
    function region:SetPoint(...) self.points[#self.points + 1] = { ... } end
    function region:IsShown() return self.shown end
    function region:SetShown(shown)
        eq(type(shown), "boolean", "shown")
        self.shown = shown
    end
    function region:Hide() self.shown = false end
    function region:CreateTexture() return drawable({}) end
    function region:CreateFontString()
        texts[#texts + 1] = drawable({})
        return texts[#texts]
    end
    return region
end
local plain, made = CreateFrame, {}   -- the entry's own frames: the entry, then its button
function CreateFrame(kind, _, parent)
    made[#made + 1] = drawable(plain(kind))
    made[#made].parent = parent
    return made[#made]
end

-- The game's list: shown while it has something to show; hooks run after its own code.
local hooks = {}
ObjectiveTrackerFrame = drawable({ NineSlice = {}, collapsed = false })
local list = ObjectiveTrackerFrame
function list:HookScript(name, fn) hooks[name] = fn end
function list:IsCollapsed() return self.collapsed end
function list:SetCollapsed(collapsed) self.collapsed = collapsed end
function list:IsInDefaultPosition() return not self.moved end   -- by the player, in the edit mode
function list:UpdateSystem() end                                -- the game applies a layout
function GetRightManagedFrameContainer()   -- the game's column on the right, which holds the list
    return { GetPoint = function() return "TOPRIGHT", UIParent, "TOPRIGHT", -45, -260 end }
end
function hooksecurefunc(object, name, fn)
    local own = object[name]
    object[name] = function(...) own(...) fn(...) end
end
local function fill(shown)
    list.shown = shown
    hooks[shown and "OnShow" or "OnHide"](list)
end

local REN = { name = "Ren", zone = "Founder's Point", items = { { decorID = 7, name = "Chair" }, { decorID = 8, name = "Table" } } }

-- where the entry stands: below the list's last section, where the game starts the list, where the player has put
-- the list, or nowhere
local function where()
    local frame = made[1]
    if not frame.shown then return "hidden" end
    eq(#frame.points, 1, "points")
    local point, to, toPoint, x, y = unpack(frame.points[1])
    if to == UIParent then
        eq(point .. " " .. toPoint, "TOPRIGHT TOPRIGHT", "corners")
        eq(x .. " " .. y, "-45 -275", "15 below the start of the column, as the list")
        return "start"
    end
    eq(point, "TOPLEFT", "point")
    if to == list.NineSlice then
        eq(toPoint, "BOTTOMLEFT", "to its lower edge")
        eq(x, 30, "the list's background starts 30 left of the list")
        eq(y, 0, "y")
        return "below"
    end
    eq(to, list, "to the list")
    eq(toPoint, nil, "to its upper left corner")
    return "moved"
end

test("the entry stands below the game's list and names decor, vendor and place in the game's words", function()
    Entry.Show(REN)
    eq(where(), "below", "place")
    eq(texts[1].text, "Missing Decor Vendors", "heading")
    eq(texts[2].text, "Chair", "the first decor to buy there")
    eq(texts[3].text, "- Vendor: Ren in Founder's Point", "line")
end)

test("a vendor without a zone, and decor without a name, leave no hole in the texts", function()
    Entry.Show({ name = "Ren", zone = "", items = { { decorID = 7 } } })
    eq(texts[2].text, "", "decor")
    eq(texts[3].text, "- Vendor: Ren", "line")
end)

test("the next vendor takes over the entry of the last one", function()
    Entry.Show(REN)
    local before = #made
    Entry.Show({ name = "Jorid", zone = "Dornogal", items = { { decorID = 9, name = "Lamp" } } })
    eq(texts[2].text, "Lamp", "decor")
    eq(texts[3].text, "- Vendor: Jorid in Dornogal", "line")
    eq(#made, before, "no second entry")
end)

test("while the game's list is empty the entry stands where the list would start", function()
    list.shown = false
    Entry.Show(REN)
    eq(where(), "start", "empty")
    eq(made[1].parent, UIParent, "no part of the list, which the game hides")
    fill(true)
    eq(where(), "below", "filled")
    fill(false)
    eq(where(), "start", "empty again")
end)

test("the place of an empty list the player has moved is the entry's too, until the layout changes", function()
    list.shown, list.moved = false, true
    Entry.Show(REN)
    eq(where(), "moved", "moved")
    list.moved = false
    list:UpdateSystem()
    eq(where(), "start", "a layout with the list in the game's place")
end)

test("the entry goes and comes back with the list when the player collapses it", function()
    Entry.Show(REN)
    list:SetCollapsed(true)
    eq(where(), "hidden", "collapsed")
    Entry.Show(REN)
    eq(where(), "hidden", "also for the next click")
    list:SetCollapsed(false)
    eq(where(), "below", "expanded")
    list:SetCollapsed(true)
    fill(false)
    eq(where(), "start", "an empty list has no button to expand it")
end)

test("an entry that is gone stays gone when the list changes", function()
    Entry.Show(REN)
    Entry.Hide()
    eq(where(), "hidden", "gone")
    fill(false)
    fill(true)
    list:SetCollapsed(false)
    eq(where(), "hidden", "still gone")
end)

test("letting go before there was an entry does nothing", function()
    Entry.Hide()
    eq(#made, 0, "no entry is made for it")
end)

test("buying the decor ends the way to its vendor, buying other decor does not", function()
    local stops = 0
    ns.Waypoint.Stop = function() stops = stops + 1 end
    Entry.Show(REN)
    fire("HOUSE_DECOR_ADDED_TO_CHEST", "guid", 8)
    eq(stops, 0, "other decor")
    fire("HOUSE_DECOR_ADDED_TO_CHEST", "guid", 7)
    eq(stops, 1, "the decor it names")
end)

test("the entry goes where the game hides its list, as in a pet battle, in clients that can say so", function()
    Entry.Show(REN)
    eq(made[1].rolesets, "objectives", "the group of the game's list")
end)

test("a client without such groups shows the entry too", function()
    rolesets = false
    Entry.Show(REN)
    eq(where(), "below", "place")
end)

test("a right-click offers to stop, as in the game's list", function()
    local stops, menu = 0, {}
    ns.Waypoint.Stop = function() stops = stops + 1 end
    MenuUtil = { CreateContextMenu = function(owner, fill)
        fill(owner, { CreateButton = function(_, text, fn) menu[#menu + 1] = { text, fn } end })
    end }
    Entry.Show(REN)
    local button = made[2]
    eq(button.clicks, "RightButtonUp", "mouse button")
    eq(button.points[1][2], texts[2], "from the decor's name")
    eq(button.points[2][2], texts[3], "to the vendor's")
    button.scripts.OnClick(button)
    eq(#menu, 1, "one choice")
    eq(menu[1][1], "Untrack", "text")
    eq(stops, 0, "nothing before the choice")
    menu[1][2]()
    eq(stops, 1, "stopped")
end)
