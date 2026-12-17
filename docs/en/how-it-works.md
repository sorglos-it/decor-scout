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
- **reputation:** lines of the form `faction - standing` after the vendor line, for example
  `Council of Dornogal - Renown 10`.
- **achievement:** a line whose label holds the game's word for achievement; the line below it names the
  achievement's category.
- **cannot be checked:** a quest line, a renown rank line such as `Ritual Sites Rank 3`, and a coloured line
  without a value such as `Available to purchase just before Hallow's End`. The shop line is no need.
- **holiday vendor:** a price in Enchanted Snowflakes (Feast of Winter Veil), Brewfest Prize Tokens
  (Brewfest) or Tricky Treats (Hallow's End). Only holiday vendors take these, and they stand there only
  while their holiday runs.
- **Timewalking vendor:** a price in Timewarped Badges. These vendors stand there only while the
  Timewalking of their expansion runs, and the text does not say which expansion.

Quests and the other lines count from the vendor's part and from the parts without a price, which speak
for the decor as a whole. An achievement counts from every part: it belongs to the decor, and often only
the first of several vendors names it. Labels are recognised by the game's own words for achievement,
category, quest and renown, so they read alike in every language.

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
| achievement | your account's achievements: found by its name, compared by letters and digits only, in its category first and in every category when the category is named differently |
| holiday vendor | the game's calendar: today must list the holiday, and now must lie between its start and its end |
| quest, renown rank, holiday line, Timewalking vendor | cannot be checked |

A decor can be bought when nothing above is missing. A need the add-on cannot compare (an unknown faction
name, a friendship rank given by name, an achievement it cannot find, a quest, a holiday line, a Timewalking
vendor, or a calendar that has not loaded or is locked) or a price it cannot read counts as missing: the add-on sends you nowhere it could not check. A vendor row is grey when no decor there can be bought. When you click a vendor,
the check runs again with your current currencies, items and reputation.

## 5. Set the waypoint

Blizzard's own map pins and objective tracker ask for a vendor's spot only while the decor is tracked.
So a click tracks one decor you can buy there, as the catalog's own track button does; it then shows in the
game's objective tracker.
The click also turns the game's own navigation to it, which leads across continents and through portals.
With TomTom, the add-on asks for the vendor's map and the spot of that decor on it, and gives both to
TomTom. If the answer is still on its way, it asks again up to 6 times, every half second. A spot on the
way, such as a portal, is not given to TomTom. The next click lets go of the decor the add-on tracked for
the last one; decor you track yourself stays tracked.

## Known gaps

- The game does not document which number its vendor lookup expects. The add-on tries two and keeps the
  answer whose vendor name appears in the decor's text. `/hv debug` shows which one worked.
- Quests: the text names a quest but gives no number, so the add-on cannot see whether you did it. Decor
  with a quest line gets no waypoint, also when you did the quest or when the quest is only another way to
  get the decor. In the game's data this is about 340 decor; for about 135 of them no purchase condition
  names the quest.
- Timewalking vendors: the add-on cannot see which expansion's Timewalking runs, so their decor gets no
  waypoint.
- Holiday vendors are checked against the game's calendar. It loads when the window opens, so right after
  login they may show as `cannot be checked` until you click **Search again**. In dungeons and raids the
  calendar is locked, and they cannot be checked there. A line such as `Available to purchase just before
  Hallow's End` cannot be checked: the calendar does not say how long before. A new holiday currency is
  not known.
- Whether a vendor stands there right now (phases, quest lines, spawns) is known only to the game server.
- Class halls: some vendors stand in a hall that only one class can enter. The text does not say which
  class, so the add-on may send you to a hall your character cannot enter.
- An achievement the add-on cannot find by its name cannot be checked. In the game's data (12.1.7) this is
  1 of 254 vendor offers with an achievement in English, 8 in German, 3 in French, 2 in Spanish and 1 in
  Italian.
- A garrison building need and a Paragon need are not read.
- The decor the add-on tracked is forgotten at `/reload` and logout: it stays in the objective tracker
  until you stop tracking it. Buying it does not end the tracking either; the game ends it when the decor
  reaches your House Chest.
- Currencies: only what the current character holds counts, not what other characters could transfer.
- Items in the bank count as owned. You may have to fetch them before you buy.
- That the game gives the vendor's spot once the decor is tracked follows Blizzard's own code; it is not
  tested in the game yet. If TomTom never gets a waypoint and the chat always says
  `The game shows the way to ...`, please report it.
