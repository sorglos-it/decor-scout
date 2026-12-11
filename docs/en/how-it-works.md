# How it works

The add-on has no list of vendors of its own. Everything comes from the game while you play, so it is
always current and in your language. Not tested in the game yet: this page describes what the code does.

## 1. Find the decor you are missing

When the window opens, the add-on asks the game's housing catalog for every decor you have not collected,
with every catalog filter switched on. Decor that sits in your storage, is placed, or can still be redeemed
counts as owned and is skipped. The answer is read in portions of 100 entries per frame, so the game does
not stall. If the catalog does not answer within 10 seconds, the search ends with a message.

## 2. Find the vendor

For each missing decor the add-on asks the game's collection tracking (the same system that tracks a decor
when you shift-click it in the catalog) where you can get it. Only answers of the kind "vendor" are kept;
decor from quests, achievements, drops or professions is counted as "elsewhere". The game is expected to
pick the vendor of your own faction.

The tracking also gives the vendor's name and zone. Decor of the same vendor in the same zone forms one row.

## 3. Read the price and the needs

Each decor has a text in the catalog that says how to get it. The add-on reads the part of that text that
names the vendor; if no part names it, the part that names the zone; if neither, the only part that has a
price. Within that part:

- **price:** currencies and items with their amount. Gold is skipped.
  Thousands separators of every language are understood (`1.500`, `1,500`, `1 500`).
- **needs:** lines of the form `faction - standing`, for example `Council of Dornogal - Renown 10`.

If no part fits, the price stays unread, and the decor gets no waypoint.

## 4. Check whether you can buy it

| Need | Compared with |
| --- | --- |
| currency | the amount this character has |
| item | your bags, bank, reagent bank and warband bank |
| renown (`Renown 10`) | your renown with that faction |
| standing (`Honored`) | your standing with that faction |
| friendship rank | your rank with that person: by number, or by name when it is your current rank or you have the top rank |
| Alliance or Horde | your faction |

A decor can be bought when nothing above is missing. A need the add-on cannot compare (an unknown faction
name, a friendship rank given by name) or a price it cannot read counts as missing: the add-on sends you
nowhere it could not check. A vendor row is grey when no decor there can be bought. When you click a vendor,
the check runs again with your current currencies, items and reputation.

## 5. Set the waypoint

The collection tracking also knows where the vendor stands. The add-on asks for the vendor's map and the
spot on it, and gives both to TomTom. Without TomTom it sets the game's own map pin and tracks it; that is
not possible during combat. If the answer is still on its way, the add-on asks again up to 6 times, every
half second. Without a spot it opens the vendor's map, if known.

## Known gaps

- The game does not document which number its vendor lookup expects. The add-on tries two and keeps the
  answer whose vendor name appears in the decor's text. `/hv debug` shows which one worked.
- Vendors that also require an achievement: the achievement is not checked.
- Currencies: only what the current character holds counts, not what other characters could transfer.
- Items in the bank count as owned. You may have to fetch them before you buy.
- Whether the game gives the exact spot of a vendor for decor you do not track is untested. If every click
  says `The exact spot of ... is unknown`, this is the cause; please report it.
