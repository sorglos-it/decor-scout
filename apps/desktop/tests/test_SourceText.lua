-- housing-vendors / tests/test_SourceText.lua
-- Prices and reputation needs read from the catalog's source text.
local _, ns = ...
local ST = ns.SourceText

local GOLD = "|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t"
local CRYSTAL = "|Hcurrency:3316|h|T5931153:0|t|h"

local function line(label, value) return "|cFFFFD200" .. label .. "|r" .. value end
local function block(...) return table.concat({ ... }, "|n") end
local function source(...) return table.concat({ ... }, "|n|n") end

local TWO_VENDORS = source(
    block(line("Vendor: ", "Jorid"), line("Zone: ", "Dornogal"),
          line("Faction: ", "Council of Dornogal - Renown 10"), line("Cost: ", "750" .. CRYSTAL)),
    block(line("Vendor: ", "Other Vendor"), line("Zone: ", "Elsewhere"), line("Cost: ", "500" .. GOLD)))

test("a currency price is read with its amount", function()
    local costs = ST.Costs("750" .. CRYSTAL)
    eq(#costs, 1, "parts")
    eq(costs[1].kind, "currency", "kind")
    eq(costs[1].id, 3316, "id")
    eq(costs[1].amount, 750, "amount")
end)

test("several item parts are read one by one", function()
    local costs = ST.Costs("5|Hitem:168327|h|T1:0|t|h 5|Hitem:168832|h|T2:0|t|h 1|Hitem:169610|h|T3:0|t|h")
    eq(#costs, 3, "parts")
    eq(costs[1].kind, "item", "kind")
    eq(costs[1].id, 168327, "first id")
    eq(costs[2].amount, 5, "second amount")
    eq(costs[3].id, 169610, "third id")
    eq(costs[3].amount, 1, "third amount")
end)

test("gold is never a price part", function()
    eq(#ST.Costs("500" .. GOLD), 0, "gold only")
    local costs = ST.Costs("2|Hitem:169610|h|T3:0|t|h 200" .. GOLD)
    eq(#costs, 1, "item and gold")
    eq(costs[1].amount, 2, "item amount")
end)

test("thousands separators of every language are read", function()
    for _, amount in ipairs({ "1.500", "1,500", "1 500", "1\194\160500", "1500" }) do
        eq(ST.Costs(amount .. CRYSTAL)[1].amount, 1500, amount)
    end
end)

test("a coloured amount is read", function()
    eq(ST.Costs("|cFFFF2020750|r" .. CRYSTAL)[1].amount, 750)
end)

test("a part without an amount counts once", function()
    eq(ST.Costs(CRYSTAL)[1].amount, 1)
end)

test("the block of the named vendor gives price and need", function()
    local offer = ST.Offer(TWO_VENDORS, "Jorid", "Dornogal")
    ok(offer.found, "found")
    eq(#offer.costs, 1, "costs")
    eq(offer.costs[1].amount, 750, "amount")
    eq(#offer.factions, 1, "needs")
    eq(offer.factions[1].name, "Council of Dornogal", "faction")
    eq(offer.factions[1].standing, "Renown 10", "standing")
end)

test("a vendor that wants only gold has no price parts", function()
    local offer = ST.Offer(TWO_VENDORS, "Other Vendor", "Elsewhere")
    ok(offer.found, "found")
    eq(#offer.costs, 0, "costs")
    eq(#offer.factions, 0, "needs")
end)

test("without the vendor name the zone picks the block", function()
    local offer = ST.Offer(TWO_VENDORS, "Renamed Vendor", "Dornogal")
    ok(offer.found, "found")
    eq(offer.costs[1].id, 3316, "id")
end)

test("two priced blocks and no match leave the price unread", function()
    local offer = ST.Offer(TWO_VENDORS, "Renamed Vendor", "Nowhere")
    ok(not offer.found, "not found")
    eq(#offer.costs, 0, "costs")
    eq(#offer.factions, 0, "needs")
end)

test("a single priced block is used even without a match", function()
    local text = source(block(line("Quest: ", "A Quest")), block(line("Vendor: ", "Jorid"), line("Cost: ", "10" .. CRYSTAL)))
    local offer = ST.Offer(text, "Renamed Vendor", "Nowhere")
    ok(offer.found, "found")
    eq(offer.costs[1].amount, 10, "amount")
end)

test("a line before the vendor line is no reputation need", function()
    local text = source(block(line("Treasure: ", "Home - Sweet Home"), line("Vendor: ", "Jorid"),
        line("Zone: ", "Dornogal"), line("Faction: ", "Valdrakken Accord - Honored"), line("Cost: ", "5" .. CRYSTAL)))
    local offer = ST.Offer(text, "Jorid", "Dornogal")
    eq(#offer.factions, 1, "needs")
    eq(offer.factions[1].name, "Valdrakken Accord", "faction")
    eq(offer.factions[1].standing, "Honored", "standing")
    eq(#offer.achievements + #offer.unchecked, 0, "nothing else")
end)

test("a faction name may hold the separator itself", function()
    local text = source(block(line("Vendor: ", "Jorid"), line("Faction: ", "The Ones - Below - Revered"), line("Cost: ", "5" .. CRYSTAL)))
    local need = ST.Offer(text, "Jorid", "Dornogal").factions[1]
    eq(need.name, "The Ones - Below", "faction")
    eq(need.standing, "Revered", "standing")
end)

test("a French en dash, also after a no-break space, splits faction and standing", function()
    local text = source(block(line("Vendeur : ", "Silvrath"),
        line("Faction : ", "Concordat de Valdrakken \226\128\147 Renom 20"),
        line("Faction : ", "D\195\169fense sha'tari\194\160\226\128\147 Amical"), line("Co\195\187t : ", "5" .. CRYSTAL)))
    local factions = ST.Offer(text, "Silvrath", "").factions
    eq(#factions, 2, "both needs")
    eq(factions[1].name, "Concordat de Valdrakken", "faction")
    eq(factions[1].standing, "Renom 20", "standing")
    eq(factions[2].name, "D\195\169fense sha'tari", "faction before a no-break space")
    eq(factions[2].standing, "Amical", "its standing")
end)

test("a no-break space inside a faction name reads as a plain space", function()
    local text = source(block(line("Verk\195\164uferin: ", "Harti"), line("Fraktion: ", "Schwarzmeer\194\160AG - Respektvoll"),
        line("Kosten: ", "5" .. CRYSTAL)))
    local need = ST.Offer(text, "Harti", "").factions[1]
    eq(need.name, "Schwarzmeer AG", "faction")
    eq(need.standing, "Respektvoll", "standing")
end)

test("a hyphen right after the faction name splits as well", function()
    local text = source(block(line("Vendor: ", "Gina"), line("Faction: ", "Tina Mudclaw- Friendly"),
        line("Cost: ", "5" .. CRYSTAL)))
    local need = ST.Offer(text, "Gina", "").factions[1]
    eq(need.name, "Tina Mudclaw", "faction")
    eq(need.standing, "Friendly", "standing")
end)

test("a reputation line it cannot split, such as a Paragon need, cannot be checked", function()
    local text = source(block(line("Vendor: ", "Jorid"), line("Zone: ", "Dornogal"),
        line("Faction: ", "Highmountain Tauren (Paragon)"), line("Cost: ", "5" .. CRYSTAL)))
    local offer = ST.Offer(text, "Jorid", "Dornogal")
    eq(#offer.factions, 0, "no reputation need read")
    eq(#offer.unchecked, 1, "only the faction line")
    eq(offer.unchecked[1], "Faction: Highmountain Tauren (Paragon)", "as written")
end)

test("a faction line before the vendor line or in a part without a price is not read", function()
    local paragon = line("Faction: ", "Highmountain Tauren (Paragon)")
    local own = { line("Vendor: ", "Jorid"), line("Zone: ", "Dornogal"), line("Cost: ", "5" .. CRYSTAL) }
    local before = ST.Offer(source(block(paragon, unpack(own))), "Jorid", "Dornogal")
    eq(#before.unchecked, 0, "before the vendor line")
    local apart = ST.Offer(source(block(paragon), block(unpack(own))), "Jorid", "Dornogal")
    eq(#apart.unchecked, 0, "in a part without a price")
end)

test("no source text reads as not found", function()
    local offer = ST.Offer(nil, "Jorid", "Dornogal")
    ok(not offer.found, "not found")
    eq(#offer.costs, 0, "costs")
end)

test("without a zone a line that is only an icon does not pick another vendor's block", function()
    local text = source(block(line("Vendor: ", "Jorid"), line("Cost: ", "750" .. CRYSTAL)),
        block(line("Vendor: ", "Other Vendor"), "|T5931153:0|t", line("Cost: ", "500" .. GOLD)))
    local offer = ST.Offer(text, "Renamed Vendor", "")
    ok(not offer.found, "no block picked")
end)

test("the zone picks the block, and lines before the zone are no reputation need", function()
    local text = source(block(line("Achievement: ", "Home - Sweet Home"), line("Treasure: ", "Old - Chest"), line("Vendor: ", "Jorid"),
        line("Zone: ", "Dornogal"), line("Cost: ", "5" .. CRYSTAL)),
        block(line("Vendor: ", "Other Vendor"), line("Cost: ", "500" .. GOLD)))
    local offer = ST.Offer(text, "Renamed Vendor", "Dornogal")
    ok(offer.found, "found")
    eq(offer.costs[1].amount, 5, "amount")
    eq(#offer.factions, 0, "the achievement is no reputation need")
    eq(offer.achievements[1].name, "Home - Sweet Home", "but an achievement need")
    eq(offer.achievements[1].category, nil, "without a category line")
end)

test("an achievement and the category below it make one need", function()
    local text = source(block(line("Achievement: ", "Home Sweet Home"), line("Category: ", "Housing"),
        line("Vendor: ", "Jorid"), line("Zone: ", "Dornogal"), line("Cost: ", "5" .. CRYSTAL)))
    local offer = ST.Offer(text, "Jorid", "Dornogal")
    eq(#offer.achievements, 1, "needs")
    eq(offer.achievements[1].name, "Home Sweet Home", "name")
    eq(offer.achievements[1].category, "Housing", "category")
    eq(#offer.unchecked + #offer.factions, 0, "the category line is no need of its own")
end)

test("after the vendor line, an achievement and its category with a dash are no reputation", function()
    local text = source(block(line("Vendor: ", "Jorid"), line("Achievement: ", "Home - Sweet Home"),
        line("Category: ", "Legion - Class Hall"), line("Cost: ", "5" .. CRYSTAL)),
        block(line("Treasure: ", "Old - Chest")))
    local offer = ST.Offer(text, "Jorid", "")
    eq(#offer.factions, 0, "no reputation need")
    eq(offer.achievements[1].name, "Home - Sweet Home", "achievement")
    eq(offer.achievements[1].category, "Legion - Class Hall", "category")
end)

test("an achievement counts from every block, another vendor's other lines do not", function()
    local text = source(block(line("Required Achievement: ", "Explorer"), line("Category: ", "Exploration")),
        block(line("Vendor: ", "Jorid"), line("Cost: ", "5" .. CRYSTAL)),
        block(line("Achievement: ", "Deephaul"), line("Category: ", "Khaz Algar"), line("Vendor: ", "Other Vendor"),
              line("Renown: ", "Ritual Sites Rank 3"), line("Faction: ", "Brann - Friendly"), line("Cost: ", "500" .. GOLD)))
    local offer = ST.Offer(text, "Jorid", "")
    eq(#offer.achievements, 2, "needs")
    eq(offer.achievements[1].name, "Explorer", "from the block without a price")
    eq(offer.achievements[1].category, "Exploration", "its category")
    eq(offer.achievements[2].name, "Deephaul", "from the other vendor's block: it belongs to the decor")
    eq(offer.achievements[2].category, "Khaz Algar", "its category")
    eq(#offer.unchecked + #offer.factions, 0, "the other vendor's renown and reputation are not this vendor's")
end)

test("trimming keeps a name that ends in an accented letter whole", function()
    local text = source(block(line("Achievement: ", "Voil\195\160 "), line("Vendor: ", "Jorid"), line("Cost: ", "5" .. CRYSTAL)))
    eq(ST.Offer(text, "Jorid", "").achievements[1].name, "Voil\195\160", "both bytes of the last letter stay")
end)

test("quest and renown lines are needs that cannot be checked, kept as written", function()
    local text = source(block(line("Quest: ", "Decor Treasure Hunt")),
        block(line("Vendor: ", "Jorid"), line("Renown: ", "Ritual Sites Rank 3"), line("Cost: ", "5" .. CRYSTAL)))
    local offer = ST.Offer(text, "Jorid", "")
    eq(#offer.unchecked, 2, "notices")
    eq(offer.unchecked[1], "Renown: Ritual Sites Rank 3", "vendor block first")
    eq(offer.unchecked[2], "Quest: Decor Treasure Hunt", "then the blocks without a price")
end)

test("with the vendor's own needs known, only the text's quest and renown lines no longer count", function()
    local text = source(block(line("Quest: ", "Decor Treasure Hunt")), block("|cFFFFD200Only at night|r"),
        block(line("Vendor: ", "Jorid"), line("Renown: ", "Ritual Sites Rank 3"), line("Building: ", "Enchanter's Study"),
            line("Faction: ", "Stormwind - Honored"), line("Cost: ", "5" .. CRYSTAL)))
    eq(#ST.Offer(text, "Jorid", "").unchecked, 4, "not known: every line counts")
    local offer = ST.Offer(text, "Jorid", "", true)
    eq(#offer.unchecked, 2, "known")
    eq(offer.unchecked[1], "Building: Enchanter's Study", "the building stays")
    eq(offer.unchecked[2], "Only at night", "a notice stays")
    eq(#offer.factions, 1, "the reputation stays")
    eq(#offer.costs, 1, "the price stays")
end)

test("a holiday line and the shop line cannot be checked", function()
    local text = source(block("|cFF20FF20Available to purchase just before Hallow's End|r"),
        block(line("Vendor: ", "Jorid"), line("Cost: ", "5" .. GOLD)), block("|cFFFFD200Shop|r"), "")
    local offer = ST.Offer(text, "Jorid", "")
    eq(#offer.unchecked, 2, "notices")
    eq(offer.unchecked[1], "Available to purchase just before Hallow's End", "as written")
    eq(offer.unchecked[2], "Shop", "decor that must be bought in the shop first")
end)

test("with a holiday price the calendar decides, so the holiday's own line is no need", function()
    local token = "20|Hitem:37829|h|T4:0|t|h"
    local text = source(block("|cFFFFD200Can only be acquired during Brewfest|r"),
        block(line("Vendor: ", "Fizz Alechux"), line("Zone: ", "Razorwind Shores"), line("Cost: ", token)),
        block(line("Vendor: ", "Kay Stouthammer"), line("Zone: ", "Founder's Point"), line("Cost: ", token)))
    local offer = ST.Offer(text, "Fizz Alechux", "Razorwind Shores")
    ok(offer.holiday and offer.holiday.ids[372], "Brewfest")
    eq(#offer.unchecked, 0, "the line says what the calendar checks")
end)

test("labels are recognised by the game's own words, in any language", function()
    LOOT_JOURNAL_LEGENDARIES_SOURCE_ACHIEVEMENT, CATEGORY = "Erfolg", "Kategorie"
    LOOT_JOURNAL_LEGENDARIES_SOURCE_QUEST = "Quest"
    local text = source(block(line("Benötigter Erfolg: ", "Entdecker"), line("Kategorie: ", "Erkundung")),
        block(line("Weltquest: ", "Ein Auftrag")),
        block(line("Händler: ", "Jorid"), line("Kosten: ", "5" .. CRYSTAL)))
    local offer = ST.Offer(text, "Jorid", "")
    eq(offer.achievements[1].name, "Entdecker", "achievement")
    eq(offer.achievements[1].category, "Erkundung", "category")
    eq(offer.unchecked[1], "Weltquest: Ein Auftrag", "quest")
end)

test("blocks joined with |n |n stay two blocks", function()
    local text = block(line("Vendor: ", "Jorid"), line("Cost: ", "5" .. CRYSTAL)) .. "|n |n"
        .. block(line("Vendor: ", "Other Vendor"), line("Cost: ", "7" .. CRYSTAL))
    local offer = ST.Offer(text, "Jorid", "")
    eq(#offer.costs, 1, "only this vendor's price")
    eq(offer.costs[1].amount, 5, "amount")
end)

local function sold(price) return ST.Offer(source(block(line("Vendor: ", "Jorid"), line("Cost: ", price))), "Jorid", "") end

test("a price in Timewarped Badges means a Timewalking vendor, which cannot be checked", function()
    local offer = sold("500|Hcurrency:1166|h|T1:0|t|h")
    eq(offer.unchecked[1], "Vendor only there during its event", "unchecked")
    eq(#offer.costs, 1, "the price is still read")
    eq(offer.holiday, nil, "no holiday to look up")
    eq(#sold("5|Hitem:1166|h|T1:0|t|h").unchecked, 0, "item 1166 is no badge")
    eq(#ST.Offer(TWO_VENDORS, "Jorid", "Dornogal").unchecked, 0, "other prices are no event")
end)

test("a price in Community Coupons means an endeavour's vendor, which cannot be checked", function()
    local offer = sold("30|Hcurrency:3363|h|T1:0|t|h")
    eq(offer.unchecked[1], "Vendor only there during its event", "unchecked")
    eq(#offer.costs, 1, "the price is still read")
    eq(#sold("5|Hitem:3363|h|T1:0|t|h").unchecked, 0, "item 3363 is no coupon")
end)

test("a price only a holiday vendor takes names its holiday for the calendar", function()
    -- each holiday by every id it has and by every icon of its regional copies
    for price, holiday in pairs({
        ["5|Hitem:264162|h|T3:0|t|h"] = { ids = { 141 }, icons = { 235482, 235484, 235485 } },
        ["20|Hitem:37829|h|T4:0|t|h"] = { ids = { 372 }, icons = { 235440, 235441, 235442 } },
        ["40|Hitem:33226|h|T2:0|t|h"] = { ids = { 324, 1405 }, icons = { 235460, 235461, 235462 } } }) do
        local offer = sold(price)
        ok(offer.holiday, price)
        for _, id in ipairs(holiday.ids) do ok(offer.holiday.ids[id], price .. ": holiday " .. id) end
        for _, icon in ipairs(holiday.icons) do ok(offer.holiday.icons[icon], price .. ": icon " .. icon) end
        eq(#offer.unchecked, 0, "no line that cannot be checked")
        eq(#offer.costs, 1, "the price is still read")
    end
    local tricky = "40|Hitem:33226|h|T2:0|t|h"
    ok(sold(tricky).holiday ~= sold(tricky).holiday, "each offer has a holiday need of its own")
    eq(sold("40|Hcurrency:33226|h|T2:0|t|h").holiday, nil, "currency 33226 is no Tricky Treat")
    eq(ST.Offer(TWO_VENDORS, "Jorid", "Dornogal").holiday, nil, "other prices name no holiday")
end)

test("a garrison building line cannot be checked", function()
    local offer = ST.Offer(block(line("Vendor: ", "Ayada the White"), line("Zone: ", "Lunarfall"),
        line("Building: ", "Enchanter's Study"), line("Cost: ", "3|Hitem:119293|h|T1:0|t|h")), "Ayada the White", "Lunarfall")
    eq(#offer.unchecked, 1, "the building line")
    eq(offer.unchecked[1], "Building: Enchanter's Study", "as written")
    eq(#offer.costs, 1, "the price")
end)

-- as the live text of Hearthlight Armillary (item 262453): one vendor in four parts, tickets first, then gold
local TICKET = "|Hcurrency:3363|h|T1:0|t|h"
local ARMILLARY = source(
    block(line("Vendor: ", "The Last Architect"), line("Zone: ", "Razorwind Shores"), line("Cost: ", "30" .. TICKET)),
    block(line("Vendor: ", "The Last Architect"), line("Zone: ", "Founder's Point"), line("Cost: ", "30" .. TICKET)),
    block(line("Vendor: ", "The Last Architect"), line("Zone: ", "Razorwind Shores"), line("Cost: ", "500" .. GOLD)),
    block(line("Vendor: ", "The Last Architect"), line("Zone: ", "Founder's Point"), line("Cost: ", "500" .. GOLD)))

test("of several parts that name the vendor, or else the zone, the first one counts", function()
    local byName = ST.Offer(ARMILLARY, "The Last Architect", "Founder's Point")
    eq(#byName.costs, 1, "the ticket price, by the vendor's name")
    eq(byName.costs[1].id, 3363, "tickets")
    local byZone = ST.Offer(ARMILLARY, "Another Name", "Razorwind Shores")
    eq(#byZone.costs, 1, "the ticket price, by the zone")
    eq(byZone.costs[1].amount, 30, "amount")
end)

-- as the live text of Filigree Moon Lamp (decor 1861): the vendor's own part names no price
local PAWDO = source(
    block(line("Vendor: ", "Ellandrieth"), line("Zone: ", "Amirdrassil"), line("Cost: ", "10" .. CRYSTAL)),
    block(line("Vendor: ", "Second Chair Pawdo"), line("Zone: ", "Orgrimmar"), line("Zone: ", "Dornogal")))

test("a part without a price is not the vendor's, though it names the vendor: the only priced part counts", function()
    local offer = ST.Offer(PAWDO, "Second Chair Pawdo", "Orgrimmar")
    ok(offer.found, "found")
    eq(#offer.costs, 1, "the only price")
    eq(offer.costs[1].amount, 10, "amount")
end)

-- as the live French text of the Ceremonial Kyrian Standard (item 284548, 12.1.7): the second vendor's
-- zone line is coloured but has no |r
local KYRIAN = "|cFFFFD200Vendeuse\194\160: |radjudante Nikos|n|cFFFFD200R\195\169gion\194\160: |rBastion|n"
    .. "|cFFFFD200Co\195\187t\194\160: |r200|Hcurrency:1813|h|TInterface\\ICONS\\Spell_AnimaBastion_Orb.BLP:0|t|h|n|n"
    .. "|cFFFFD200Vendeur\194\160: |rconservateur Ilaros|n|cFFFFD200R\195\169gion\194\160: le Bastion|n"
    .. "|cFFFFD200Co\195\187t\194\160: |r200|Hcurrency:1813|h|TInterface\\ICONS\\Spell_AnimaBastion_Orb.BLP:0|t|h"

test("a coloured line without |r is read as a value, as one live French text writes it", function()
    for _, name in ipairs({ "adjudante Nikos", "conservateur Ilaros" }) do
        local offer = ST.Offer(KYRIAN, name, "Bastion")
        ok(offer.found, name .. ": found")
        eq(#offer.costs, 1, name .. ": one price part")
        eq(offer.costs[1].id, 1813, name .. ": currency")
        eq(offer.costs[1].amount, 200, name .. ": amount")
        eq(#offer.factions + #offer.achievements + #offer.unchecked, 0, name .. ": no needs")
    end
end)

-- The vendors a text names, as one line: "name@place, name@place".
local function named(text)
    local said = {}
    for _, vendor in ipairs(ST.Vendors(text)) do said[#said + 1] = vendor[1] .. "@" .. vendor[2] end
    return table.concat(said, ", ")
end

test("every vendor of a text is named with each of their places, in the text's order", function()
    eq(named(TWO_VENDORS), "Jorid@Dornogal, Other Vendor@Elsewhere", "one part each")
    local churbro = block(line("Vendor: ", "Churbro"), line("Zone: ", "Boralus Harbor"), line("Zone: ", "Zuldazar"),
                          line("Cost: ", "300" .. GOLD))
    eq(named(churbro), "Churbro@Boralus Harbor, Churbro@Zuldazar", "one vendor in two places")
    local three = block(line("Vendor: ", "Tuuran"), line("Zone: ", "Stormwind City"), line("Vendor: ", "Gabbi"),
                        line("Zone: ", "Orgrimmar"), line("Cost: ", "300" .. GOLD))
    eq(named(three), "Tuuran@Stormwind City, Gabbi@Orgrimmar", "two vendors in one part")
    local riica = block(line("Achievement: ", "Persistent Defender"), line("Category: ", "Warsong Gulch"),
                        line("Vendor: ", "Riica"), line("Zone: ", "Stormwind City"), line("Cost: ", "800" .. GOLD))
    eq(named(riica), "Riica@Stormwind City", "below an achievement and its category")
end)

test("a part without a price names no vendor: it may be a quest, a treasure or a drop", function()
    local text = source(block(line("Weekly Quest: ", "Treasure Hunt"), line("Item: ", "Map"), line("Zone: ", "Elsewhere")),
                        block(line("Drop: ", "Rare Beast"), line("Zone: ", "Dornogal")),
                        block(line("Vendor: ", "Jorid"), line("Zone: ", "Elsewhere"), line("Cost: ", "5" .. GOLD)))
    eq(named(text), "Jorid@Elsewhere", "only the vendor")
    eq(named(block(line("Vendor: ", "Sluggs"), line("Zone: ", "Dornogal"))), "", "a vendor without a price")
end)

test("a place is known by a label that begins with the game's word for zone, or with zon as in other languages", function()
    LFG_TYPE_ZONE = "R\195\169gion"   -- the French client
    for _, label in ipairs({ "R\195\169gion\194\160: ", "r\195\169gion: ", "Zone\194\160: ", "ZONE: ", "Zon: " }) do
        eq(named(block(line("Vendeur : ", "Jorid"), line(label, "Dornogal"), line("Co\195\187t : ", "5" .. GOLD))),
           "Jorid@Dornogal", label)
    end
    for _, label in ipairs({ "Vendor/Zone: ", "Vendeur et r\195\169gion : ", "Initial Collection Zones: " }) do
        eq(named(block(line("Item: ", "Map"), line(label, "Jorid, Dornogal"), line("Cost: ", "5" .. GOLD))), "", label)
    end
    LFG_TYPE_ZONE = nil   -- a client without the word
    eq(named(TWO_VENDORS), "Jorid@Dornogal, Other Vendor@Elsewhere", "zon alone")
end)

test("an icon in front of a label hides neither the label nor the price, as 8 Spanish texts write it", function()
    local text = block(GOLD .. line("Vendedor: ", "Devin"), line("Zona: ", "Elsewhere"), line("Coste: ", "100"))
    eq(named(text), "Devin@Elsewhere", "the gold icon stands before the vendor's label")
end)

test("colour and spaces around a vendor or a place belong to neither", function()
    local text = block(line("Vendor: ", "|cFFFFFFFFJorid|r "), line("Zone: ", " |cFFFFFFFFElsewhere|r"), line("Cost: ", "5" .. GOLD))
    eq(named(text), "Jorid@Elsewhere")
end)

test("no text, no place, or nobody above the places names no vendor", function()
    eq(named(nil), "", "no text")
    eq(named(block(line("Vendor: ", "Jorid"), line("Cost: ", "5" .. GOLD))), "", "no place")
    eq(named(block(line("Zone: ", "Elsewhere"), line("Zone: ", "Dornogal"), line("Cost: ", "5" .. GOLD))), "", "nobody above")
end)

test("a vendor the text does not name asks what all its priced parts ask", function()
    local function twice(second)
        return source(block(line("Vendor: ", "Burlee"), line("Zone: ", "Founder's Point"), line("Cost: ", "750" .. CRYSTAL)),
                      block(line("Vendor: ", "Roz"), line("Zone: ", "Razorwind Shores"), line("Cost: ", second)))
    end
    local offer = ST.Offer(twice("750" .. CRYSTAL), "Max", "Orgrimmar")
    ok(offer.found, "both ask the same")
    eq(#offer.costs, 1, "one price")
    eq(offer.costs[1].amount, 750, "amount")
    ok(ST.Offer(twice("750" .. CRYSTAL .. " "), "Max", "Orgrimmar").found, "a blank behind the last price is no other price")
    ok(not ST.Offer(twice("500" .. CRYSTAL), "Max", "Orgrimmar").found, "one asks less")
    ok(not ST.Offer(source(twice("750" .. CRYSTAL), block(line("Cost: ", "5" .. GOLD))), "Max", "Orgrimmar").found, "a third asks gold")
    ok(not ST.Offer(source(twice("500" .. CRYSTAL), block(line("Cost: ", "750" .. CRYSTAL))), "Max", "Orgrimmar").found,
       "the one between two alike asks less")
    ok(not ST.Offer(source(block(line("Cost: ", "750" .. CRYSTAL), line("Cost: ", "5" .. GOLD)),
                           block(line("Cost: ", "500" .. CRYSTAL), line("Cost: ", "5" .. GOLD))), "Max", "Orgrimmar").found,
       "alike in the last line of the price only")
    ok(not ST.Offer(block(line("Vendor: ", "Burlee")), "Max", "Orgrimmar").found, "no price at all")
end)
