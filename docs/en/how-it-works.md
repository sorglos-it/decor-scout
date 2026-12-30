# How it works

What you are missing, who sells it and at what price comes from the game while you play, in your language.
What the game does not tell an add-on comes from three lists the add-on brings, made from the data of 12.1.7:
the places where one faction shops alone (see 2.), where the vendors stand and what else they sell (see 2. and
5.), and what they ask beyond the decor's text (see 4.). In the game, a player has seen the list, what blocks
and the way to a vendor at work, but not every vendor and every case, and none of the vendors 0.1.1.0 added;
this page describes what the code does.

## 1. Find the decor you are missing

When the window opens, the add-on asks the game's Decor Catalog for every decor, collected or not, with
every catalog filter switched on. Decor that sits in your storage, is placed, or can still be redeemed counts
as owned, as in the game's own catalog: its vendor's tooltip only names it, and a vendor where nothing is
missing gets no row but is counted. You may own decor you never bought: for many quests and achievements the
game puts a piece into your storage by itself, also for those of long ago. In 12.1.7 that holds for 262
decor, and vendors sell 260 of them. A decor item still in your bags counts as missing until you use it and it
reaches your House Chest.

The answer is read in portions of 100 entries per frame, so the game keeps running. The first search of a
session ends with one longer frame, as the add-on reads the achievement list then; so does the first check
after you earn an achievement the list did not show, and the first after the game sends your account's
achievement list. If the catalog does not answer within 10 seconds, the search ends with a message.

## 2. Find the vendors

Each decor has a text in the catalog that says how to get it. A part of that text with a price belongs to a
vendor: the line above the zone names the vendor. The decor is listed at every vendor its text names in this
way, so decor that two vendors sell stands in two rows.

The add-on's own list of vendors (`VendorSpots.lua`) adds what the texts leave out: 16 vendors no text names,
for example those of the Feast of Winter Veil in Orgrimmar and Ironforge, and about 200 decor that a vendor
sells although its text does not name that vendor. It also leaves out places a text names although the vendor
stands elsewhere.

For every decor the add-on asks the game's collection tracking as well, the same system that tracks a decor
when you Shift-click it in the catalog. It names one vendor at most, and none for 227 decor whose text names
one. So its answer counts only where the text names no vendor; in 12.1.7 these are 69 decor. An answer without
a zone counts only when the vendor's name stands in the text, as the game's data gives some decor a test
vendor who stands nowhere. Missing decor without any vendor counts as "elsewhere", for example from quests,
achievements, drops or professions, or as "still loading" as long as the game has not answered.

Only vendors who serve your faction are listed; decor that only the other faction's vendors sell counts as
elsewhere. In nine places only one faction shops:

- **Horde:** Razorwind Shores, Orgrimmar, Warspear, Zuldazar
- **Alliance:** Founder's Point, Stormwind City, Stormshield, Boralus Harbor, Gates of Ironforge

For vendors elsewhere who serve one faction alone, such as Provisioner Fray in Tiragarde Sound, the add-on's
own list says so. All others count as open to both.

Decor of the same vendor in the same place forms one row.

## 3. Read the price and the needs

Only a part of the decor's text with a price can be the vendor's part: the add-on takes the first such part
that names the vendor; if none names it, the first that names the zone; if neither, the first of all, provided
they all ask the same price. Within that part:

- **price:** currencies and items with their amount. Gold is skipped.
  Thousands separators of every language are understood (`1.500`, `1,500`, `1 500`).
- **reputation:** lines of the form `faction - standing` after the vendor line, for example
  `Council of Dornogal - Renown 10`. The en dash of French texts counts as well, and so does a dash
  without a space before it, as one Spanish text writes it.
- **achievement:** a line whose label holds the game's word for achievement; the line below it names the
  achievement's category.
- **quest, renown rank:** a quest line, and a renown rank line such as `Ritual Sites Rank 3`. Neither gives a
  number, so they cannot be checked. They count only for decor the add-on's own list does not hold (see 4.).
- **cannot be checked:** a garrison building line such as `Building: Enchanter's Study`, a faction line after
  the vendor line that is not of the form `faction - standing`, such as a Paragon line, and a coloured line
  without a value such as `Available to purchase just before Hallow's End` or `Shop`.
  With a holiday price, such a line (`Can only be acquired during Brewfest`) is left to the calendar.
- **holiday vendor:** a price in Enchanted Snowflakes (Feast of Winter Veil), Brewfest Prize Tokens
  (Brewfest) or Tricky Treats (Hallow's End). Only holiday vendors take these, and they stand there only
  while their holiday runs.
- **Timewalking vendor, Endeavor trader:** a price in Timewarped Badges or Community Coupons. These vendors
  stand there only while the Timewalking of their expansion or their neighbourhood Endeavor runs, and the
  text does not say which one.

Quests and the other lines count from the vendor's part and from the parts without a price, which speak
for the decor as a whole. An achievement counts from every part: it belongs to the decor, and often only
the first of several vendors names it. Labels are recognised by the game's own words for achievement,
category, quest, renown and faction, so they read alike in every language. No word of the game is the
garrison building label in every language, so the add-on's language files hold it; in a client language
the add-on does not translate, such a line is not read.

If no part fits, the price stays unread, and the decor does not count as buyable.

## 4. Check whether you can buy it

| Need | Compared with |
| --- | --- |
| currency | the amount this character has |
| item | your bags, bank, reagent bank and warband bank |
| renown (`Renown 10`) | your renown with that faction |
| standing (`Honored`) | your standing with that faction |
| friendship rank | your rank with that person: by number, or by name when it is your current rank or you have the top rank |
| Alliance or Horde | your faction. No text in the game's data (12.1.7) names one; for the faction a vendor serves see 2. |
| achievement | your account's achievements: found by its name, compared by letters and digits only, in the category the text names; failing that, in a category whose title holds the words of the text's, or whose words the text's holds. When the achievement window lists the category the text names, but the achievement is neither there nor in such a similar one, it cannot be checked; when the window does not list that category, or the text names none, every achievement of that name counts. Among those, one written exactly so comes first. Every step of a series counts |
| holiday vendor | the game's calendar: today must list the holiday, and now must lie between its start and its end. With the calendar's filter **Holidays** off, it cannot be checked |
| quest, from the add-on's list | the quests this character has done. When only another of your characters has done it, the quest does not count, and the reason says so. One quest is an exception: the one that opens the place where Andu-falah-dor stands counts for all your characters |
| class or race, from the add-on's list | your character's. Tethalash in Valdrakken serves the Dracthyr and whoever is Exalted with the Dark Talons (Horde) or the Obsidian Warders (Alliance) |
| achievement, renown, friendship rank or standing, from the add-on's list | your own, found by its number. `Prepared for a Showdown` (3 decor) is earned by each character alone: when only another of yours has it, it does not count, and the reason says so |
| further copies only, from the add-on's list | never met: the vendor sells them to players who own one already, and the add-on checks only decor you do not own |
| garrison building, holiday line, shop line, Timewalking vendor, Endeavor trader, a holiday vendor known only from the add-on's list, and a quest or renown rank line of decor that list does not hold | cannot be checked |

**What vendors ask beyond the text.** Vendors often ask for something the decor's text leaves out: Trader
Caerel sells the `Emblem of the Naaru's Blessing` only after the quest `The Prophet's Final Message`, and its
text does not say so. No answer of the game names such a condition to an add-on. So the add-on brings a list
of them (`VendorNeeds.lua`), made from the data of 12.1.7: 716 decor with what their vendors ask. For decor in
this list, the quest and renown rank lines of the text no longer count. Another 99 decor stand in it without a
need: their text names `Decor Treasure Hunt`, and the vendors of the two housing zones sell them without it.
Three decor, for example the `Bolt Chair`, need a quest at one vendor and none at another; the quest then
counts only at the first. A standing from the list or the text also counts as met when your account has been
exalted with that faction, for the 19 factions whose vendors take that achievement in its place.

A decor can be bought when nothing above is missing. A need the add-on cannot compare (an unknown faction
name, a faction line it cannot read, a friendship rank given by name that is not your current rank while
you are below the top rank, an achievement it cannot find or finds several times with only some done, what
the last row of the table above lists, such as a garrison building, or a calendar that has not loaded, is
locked or hides holidays) or a price it cannot read counts as missing: the add-on calls nothing buyable that
it could not check. A vendor row is grey when no decor there passed every check; it then names the reason of
the first decor its tooltip lists.

Faction names are compared without letter case, with a no-break space read as a space. A name the list
does not know is tried once more without a leading article, as some texts write `The Golden Lotus` or
`Les Souffrenuit` where the list writes `Golden Lotus` or `Souffrenuit`. A name that stands
for several factions in the reputation list, such as `Bilgewater Cartel`, must give the same answer for
each; otherwise it cannot be checked. The achievements are read at the first check, again after you earn
one the list did not show, and once more when the game sends your account's achievement list.

When you click a vendor, the check runs again with your current currencies, items, quests, reputation,
achievements and holidays. If nothing there can be bought then, the chat names the first reason, and the click
leads you to the vendor all the same.

## 5. Set the waypoint

Blizzard's own map pins and objective tracker ask for a vendor's spot only while the decor is tracked. So a
click tracks one decor of the vendor, as a Shift-click in the Decor Catalog does; it then shows in the
game's objective tracker. A decor of the vendor you track already comes first: it takes no new tracking
slot, and the game tracks at most 15 collectables at once. Otherwise it is the first the tooltip lists, so
one you can buy comes before one you cannot. The click also turns the game's own navigation to it, which
leads across continents and through portals where the game knows a route; where it knows none, its objective
tracker says so. With TomTom, the add-on asks for the vendor's map and the spot of that decor on it, and
gives both to TomTom. If the answer is still on its way, it asks again up to 6 times, every half second. A
spot on the way, such as a portal, is not given to TomTom. A click on another vendor lets go of the decor
the add-on tracked for the last one, and of its TomTom waypoint; a click that leads to the same decor keeps
it. A click that sets no waypoint lets go of both as well, and ends the game's navigation the add-on turned
on; navigation you turned on yourself stays. Decor you tracked yourself stays tracked. One exception: the
add-on remembers what it turned on at your last click, not who turned it on last. If you turn that tracking
or navigation off and on again, your next click in the add-on that leads to other decor, or sets no
waypoint, ends it.

The game's own way leads to one vendor of a decor only. So a click uses decor for which the game names the
clicked vendor. Where there is none, for about one vendor in three, the add-on tracks nothing and gives the
vendor's spot from its own list: to TomTom, or without TomTom as a pin on the game's map, to which the
game's navigation then leads. Where that map takes no pin, the chat shows the spot, in percent from the left
and from the top, with the map's name: `Kil'rip (Frostfire Ridge): Frostwall 51.4, 61.0`. The game holds one
pin only, so the add-on's pin replaces yours. Your next click in the add-on takes this pin away, unless you
have set another since.

The objective tracker cannot show such a vendor: it names the one the game leads to, or does not know the
decor at all. So the add-on draws an entry of its own below the tracker, with the look and the words the
tracker has for tracked decor: the first decor of the tooltip, the vendor and the zone. While the tracker is
empty the entry takes its place, and while you have the tracker collapsed it is hidden. A click on the entry
is the same as a click on its vendor in the window. It goes with the next vendor you click, when its decor
reaches your House Chest, when you right-click it and choose **Untrack**, and at `/reload` and logout.

The spot from the list also steps in when the game gives TomTom no spot, and, together with such an entry,
when the game will not track the decor.

## Known gaps

- The game does not document which number its vendor lookup expects. The add-on tries two, the number the
  game's tracking gives and the decor's own, and keeps the answer whose vendor name appears in the decor's
  text. If the text names neither vendor, it keeps the tracking's answer, and `/decorscout debug` counts it as
  unconfirmed. The decor's own number alone is not trusted, as another collectable may have the same number:
  without the tracking's answer, decor whose text names no vendor counts as still loading.
- Quests done by another character: the game marks most of these quests as done for the whole account, and
  its quest window then says `Warband completed`. Players report vendors that refuse to sell all the same, and
  game masters advise to buy with the character that did the quest. So only this character's own quests count.
  Some vendors may sell to you without them; the add-on then says no although you could buy.
- Timewalking vendors and Endeavor traders: the add-on cannot see which Timewalking or which neighbourhood
  Endeavor runs, so their decor does not count as buyable. Whether some of the traders stand there all year is
  not known.
- Decor with a `Shop` line (40) is sold by a vendor only after you bought it in the in-game shop or got it
  from a promotion. The add-on cannot see that, so it does not count as buyable. Another 65 decor came with
  promotions, a chess set and cuddly toys; their vendors sell further copies only, so they do not count
  either.
- The holiday vendors of the housing zones, Holly Twinklebright and Jolli Maxiboom, have three decor whose
  text names no holiday, for example the `Traditional Brewfest Stein`. When they are sold is not known, so
  they do not count as buyable. Nor does the `Moonclasp Satchel` of Celestine of the Harvest, who moves with
  the Dreamsurge.
- Holiday vendors are checked against the game's calendar. It loads when the window opens, so right after
  login they may show as `cannot be checked` until you click **Search again**. In dungeons, raids,
  battlegrounds and arenas, and during boss fights, the calendar is locked, and they cannot be checked
  there. With the calendar's filter **Holidays** off, the
  calendar lists no holiday, so they cannot be checked either: turn it on under **Filters** in the calendar.
  A line such as `Available to purchase just before Hallow's End` cannot be checked: the calendar does not
  say how long before. A new holiday currency is not known.
- Whether a vendor stands there right now (phases, quest lines, spawns) is known only to the game server.
- The add-on's list of what vendors ask is that of 12.1.7; it comes from data about the game, not from a visit
  to each vendor. Decor a later patch brings is read from its text alone until a new version of the add-on, so
  it may call decor buyable before you can buy it. If a vendor refuses you such decor, please report it. Four
  decor ask for something an add-on cannot see, for example the `Horrific Head of the Horseman`, which needs
  the Headless Horseman defeated through the Group Finder; they do not count as buyable.
- Some texts name a higher price than the vendor asks. In the game's data (12.1.7) this is the Honor at
  Riica and Joruh, the War Resources at Caspian and the Echoes of Ny'alotha at MOTHER. The add-on then says
  you lack it although you could buy there.
- The vendors and spots in the add-on's own list are those of 12.1.7. If a patch moves such a vendor, the
  waypoint leads to the old spot. A vendor a patch brings is listed as soon as a decor's text names that
  vendor; if the game does not lead there, the chat says `No waypoint.` with the vendor's name and zone.
  Please report both. In 12.1.7 only Cravitz Lorent (Murder Row) has no spot.
- For 20 decor of the housing zones the text calls the vendor `Cursed Keepsake` and shows the price as a
  picture. The Last Architect sells them, and they are listed there. Another 24 decor have a text without a
  price, for example those of Firetender Zab'ni. The price of all 44 stays unread, so they do not count as
  buyable.
- T.J. Jinglepocket and Max Copperpinch have no translated name in the game's data, Fay Stouthammer and Dizzy
  Alechux none in Spanish and Italian. The add-on puts these names together from the game's names for their
  relatives, so the game may write them another way.
- In French, Cendvin and Cinnabar on the Isle of Dorn are both called Cendvin. The list shows them as one
  vendor, and the waypoint for the `Decorative Cinder Honeypot` leads to Cinnabar.
- Val'zuun in the Dalaran Sewers does not count for a rogue: players report that he is gone for rogues,
  probably once their class quests have gone far enough. To a rogue who still sees him the add-on says no,
  too.
- An achievement the add-on cannot find by its name cannot be checked. In the game's data (12.1.7) this is
  1 of 254 vendor offers with an achievement in English, 8 in German, 3 in French, 2 in Spanish and 1 in
  Italian. The achievement window leaves out the other faction's achievements and those hidden until
  earned; for a new account that makes up to 9 in English, 16 in German, 11 in French, 10 in Spanish and 9
  in Italian. An achievement found several times, with only some of them done, cannot be checked either, for
  example a name that a Remix achievement shares.
- A faction name the text writes in another form than the reputation list cannot be checked, for example
  German `Der Goldene Lotus` against `Goldener Lotus` (1 decor), where the article changes the word after it.
  A leading article from the language file's list, followed by a space (`The`, `Les`, `Los`), is understood; a
  shortened one such as French `l'` is not.
  A standing written as a phrase or as a wrong word cannot be checked either, for example French
  `relation honorée` for `Honoré`, or `Gilnéas - Région` for `Révéré` (1 decor each).
- A garrison building need cannot be checked: the add-on does not look into your garrison, so such decor
  does not count as buyable even when you have the building. In the game's data these are 13 decor.
- The decor the add-on tracked is forgotten at `/reload` and logout, and so is its pin on the map: the decor
  stays in the objective tracker until you stop tracking it, the pin until you remove it, and a click that
  sets no waypoint does not end the game's navigation to them. Buying the decor does not end the tracking
  either; the game ends it when the decor reaches your House Chest.
- The add-on's entry stands below the last line of the objective tracker. When the tracker fills the height
  of the screen, the entry is out of sight; collapse a part of the tracker to see it. While the tracker is
  empty, the entry can overlap what else the game shows below the minimap: the armour figure, boss frames,
  the seats of a vehicle or the displays of a zone. The entry has been seen in the game; its pin, and a
  click that leads to the vendor, have not been tried there yet.
- Currencies: only what the current character holds counts, not what other characters could transfer.
- Items in the bank count as owned. You may have to fetch them before you buy.
- That the game gives the vendor's spot once the decor is tracked follows Blizzard's own code. In the game a
  click did lead to the vendor, but whether TomTom's arrow led or the game's own navigation is not known. If
  TomTom never gets a waypoint and the chat always says
  `The game leads you to ... if it knows the way.`, please report it. Nobody has tried yet whether
  the game leads to a pin of the add-on.
