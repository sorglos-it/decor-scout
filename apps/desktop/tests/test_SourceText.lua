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

test("lines before the vendor line are no need", function()
    local text = source(block(line("Achievement: ", "Home - Sweet Home"), line("Vendor: ", "Jorid"),
        line("Zone: ", "Dornogal"), line("Faction: ", "Valdrakken Accord - Honored"), line("Cost: ", "5" .. CRYSTAL)))
    local offer = ST.Offer(text, "Jorid", "Dornogal")
    eq(#offer.factions, 1, "needs")
    eq(offer.factions[1].name, "Valdrakken Accord", "faction")
    eq(offer.factions[1].standing, "Honored", "standing")
end)

test("a faction name may hold the separator itself", function()
    local text = source(block(line("Vendor: ", "Jorid"), line("Faction: ", "The Ones - Below - Revered"), line("Cost: ", "5" .. CRYSTAL)))
    local need = ST.Offer(text, "Jorid", "Dornogal").factions[1]
    eq(need.name, "The Ones - Below", "faction")
    eq(need.standing, "Revered", "standing")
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

test("the zone picks the block, and lines before the zone are no need", function()
    local text = source(block(line("Achievement: ", "Home - Sweet Home"), line("Vendor: ", "Jorid"),
        line("Zone: ", "Dornogal"), line("Cost: ", "5" .. CRYSTAL)),
        block(line("Vendor: ", "Other Vendor"), line("Cost: ", "500" .. GOLD)))
    local offer = ST.Offer(text, "Renamed Vendor", "Dornogal")
    ok(offer.found, "found")
    eq(offer.costs[1].amount, 5, "amount")
    eq(#offer.factions, 0, "the achievement is no reputation need")
end)
