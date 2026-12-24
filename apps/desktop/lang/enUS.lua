-- housing-vendors / lang/enUS.lua - English, always loaded as the fallback
local _, ns = ...

ns.AddTexts({
    TITLE            = "Missing Decor Vendors",
    SEARCHING        = "Searching the catalog... %d%%",
    STATUS           = "Vendors: %d, missing decor: %d.",
    STATUS_LOADING   = "Vendors: %d, missing decor: %d, still loading: %d.",
    EMPTY            = "Vendors that sell decor you are missing appear here.",
    EMPTY_TRACKING   = "Collection tracking is unavailable right now, so no vendor can be found.",
    NOT_AVAILABLE    = "Housing is not available in this game version.",
    NO_ANSWER        = "The Decor Catalog did not answer. Try again in a moment.",
    READ_ERRORS      = "Unreadable catalog entries: %d.",
    RESCAN           = "Search again",
    COUNT            = "%d of %d buyable",
    TIP_MISSING      = "Decor you are missing:",
    TIP_MORE         = "and %d more",
    TIP_CLICK        = "Click to set a waypoint.",
    TIP_PRICE_UNREAD = "Price could not be read.",
    TIP_UNSURE       = "cannot be checked",
    TIP_STANDING     = "%s (you: %s)",
    REASON_COST      = "Not enough %s: %s of %s",
    REASON_FACTION   = "Requires %s: %s",
    REASON_ACHIEVEMENT = "Requires achievement: %s",
    REASON_QUEST     = "Requires quest: %s",
    REASON_ONLY      = "Only for: %s",   -- a class or races
    REASON_NOT       = "Not for: %s",   -- a class the vendor hides from
    OTHER_CHARACTER  = "done by another of your characters",   -- in brackets after a quest or an achievement
    OTHER_NEED       = "The vendor asks for something more",
    EVENT_VENDOR     = "Vendor only there during its event",
    OWNERS_ONLY      = "Only for players who own one already",   -- a vendor of further copies
    BUILDING_LABEL   = "Building",   -- the label of a garrison building line in the catalog's texts
    ARTICLES         = "the",   -- words a catalog text may put before a faction name the reputation list writes without
    RENOWN           = "Renown %d",
    RANK             = "Rank %d",
    UNKNOWN_ITEM     = "Item %d",
    UNKNOWN_CURRENCY = "Currency %d",
    WAYPOINT_SET     = "Waypoint set: %s.",
    GUIDE_SET        = "The game leads you to %s if it knows the way.",
    NOT_SENT         = "No waypoint. %s",
    HELP             = "/mdv opens the list. /mdv debug shows what the add-on found.",
    DEBUG            = "Catalog %d, missing %d, at vendors %d, elsewhere %d, loading %d, unreadable %d. Vendors %d, price unread %d, unchecked needs %d. Tracking %s, TomTom %s.",
    DEBUG_LOOKUP     = "Vendor lookup: %d by target, %d by decor, %d unconfirmed.",
    DEBUG_ERROR      = "First error: %s",
    YES              = "yes",
    NO               = "no",
    -- hidden quests, which have no name in the game, by what the vendor calls them (classes/VendorNeeds.lua)
    QUEST_92431      = "Requires treasure: Reliquary's Lost Paint Supplies",
    QUEST_92710      = "Requires a Deed of Patronage",
    QUEST_93061      = "Requires treasure: Stone Vat",
    QUEST_93456      = "Requires treasure: Triple-Locked Safebox",
    QUEST_93544      = "Requires treasure: Gift of the Phoenix",
    QUEST_94781      = "Requires treasure: Incomplete Book of Sonnets",
    QUEST_95558      = "Requires treasure: Crumbling Urn",
    QUEST_95571      = "Requires treasure: Forgotten Treasure",
    QUEST_95835      = "Requires treasure: Venomjade Necklace",
    QUEST_95841      = "Requires treasure: Stinking Vessel",
})
