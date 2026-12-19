# How it works

Which vendor sells what, where and at what price comes from the game while you play, so it is always current
and in your language. The add-on brings only two short lists of its own: ten places where one faction shops
alone (see 2.), and where some vendors there stand (see 5.). In the game, only the list of vendors has been
seen at work so far; this page describes what the code does.

## 1. Find the decor you are missing

When the window opens, the add-on asks the game's housing catalog for every decor you have not collected,
with every catalog filter switched on. Decor that sits in your storage, is placed, or can still be redeemed
counts as owned and is skipped. A decor item still in your bags counts as missing until you use it and it
reaches your House Chest, as in the game's own catalog. The answer is read in portions of 100 entries per
frame, so the game keeps running. The first search of a session ends with one longer frame, as the add-on
reads the achievement list then; so does the first check after you earn an achievement the list did not
show, and the first after the game sends your account's achievement list. If the catalog does not answer
within 10 seconds, the search ends with a message.

## 2. Find the vendor

For each missing decor the add-on asks the game's collection tracking (the same system that tracks a decor
when you shift-click it in the catalog) where you can get it. Only answers of the kind "vendor" are kept;
decor from quests, achievements, drops or professions is counted as "elsewhere". Decor the tracking does not
know is never listed either, even when a vendor sells it: in the game's data (12.1.7) about 230 decor whose
text names a vendor and a price have no entry in the tracking, for example `Literature of Dornogal` from
Auditor Balwurz, and about 60 vendors sell only such decor. The add-on counts it as elsewhere or still
loading, as the game answers.

The tracking gives the vendor's name and zone, but not which faction the vendor serves. Most decor of the
housing zones is sold in both, to the Horde in Razorwind Shores and to the Alliance in Founder's Point, and
the game may name either vendor. So the add-on knows ten places where only one faction shops:

- **Horde:** Razorwind Shores, Orgrimmar, Warspear, Zuldazar
- **Alliance:** Founder's Point, Stormwind City, Stormshield, Boralus Harbor, Tiragarde Sound, Gates of Ironforge

When the game names a vendor in a place of the other faction, the vendor the decor's text names in a place of
your own faction counts instead. If the text names none there, the decor counts as elsewhere. The game may
also name a vendor the text does not know, in a zone the text does not name: then, too, a vendor the text
names in a place of your own faction comes first. Outside these ten places the game is expected to pick a
vendor of your faction.

Decor of the same vendor in the same zone forms one row.

## 3. Read the price and the needs

Each decor has a text in the catalog that says how to get it. Only a part of that text with a price can be
the vendor's part: the add-on takes the first such part that names the vendor; if none names it, the first
that names the zone; if neither, the only part that has a price, also when the vendor's own part has none.
Within that part:

- **price:** currencies and items with their amount. Gold is skipped.
  Thousands separators of every language are understood (`1.500`, `1,500`, `1 500`).
- **reputation:** lines of the form `faction - standing` after the vendor line, for example
  `Council of Dornogal - Renown 10`. The en dash of French texts counts as well, and so does a dash
  without a space before it, as one Spanish text writes it.
- **achievement:** a line whose label holds the game's word for achievement; the line below it names the
  achievement's category.
- **cannot be checked:** a quest line, a renown rank line such as `Ritual Sites Rank 3`, a garrison building
  line such as `Building: Enchanter's Study`, a faction line after the vendor line that is not of the form
  `faction - standing`, such as a Paragon line, and a coloured line without a value such as
  `Available to purchase just before Hallow's End`. The shop line is no need.
  With a holiday price, such a line (`Can only be acquired during Brewfest`) is left to the calendar.
- **holiday vendor:** a price in Enchanted Snowflakes (Feast of Winter Veil), Brewfest Prize Tokens
  (Brewfest) or Tricky Treats (Hallow's End). Only holiday vendors take these, and they stand there only
  while their holiday runs.
- **Timewalking vendor:** a price in Timewarped Badges. These vendors stand there only while the
  Timewalking of their expansion runs, and the text does not say which expansion.

Quests and the other lines count from the vendor's part and from the parts without a price, which speak
for the decor as a whole. An achievement counts from every part: it belongs to the decor, and often only
the first of several vendors names it. Labels are recognised by the game's own words for achievement,
category, quest, renown and faction, so they read alike in every language. No word of the game is the
garrison building label in every language, so the add-on's language files hold it; in a client language
the add-on does not translate, such a line is not read.

If no part fits, the price stays unread, and the decor gets no waypoint.

## 4. Check whether you can buy it

| Need | Compared with |
| --- | --- |
| currency | the amount this character has |
| item | your bags, bank, reagent bank and warband bank |
| renown (`Renown 10`) | your renown with that faction |
| standing (`Honored`) | your standing with that faction |
| friendship rank | your rank with that person: by number, or by name when it is your current rank or you have the top rank |
| Alliance or Horde | your faction. No text in the game's data (12.1.7) names one; for the faction a vendor serves see 2. |
| achievement | your account's achievements: found by its name, compared by letters and digits only, in the category the text names; failing that, in a category whose title holds the words of the text's, or whose words the text's holds. When the achievement window lists the text's category and neither has the achievement, it cannot be checked; when the window does not list it, or the text names none, every achievement of that name counts. Among those, one written exactly so comes first. Every step of a series counts |
| holiday vendor | the game's calendar: today must list the holiday, and now must lie between its start and its end. With the calendar's filter **Holidays** off, it cannot be checked |
| quest, renown rank, garrison building, holiday line, Timewalking vendor | cannot be checked |

A decor can be bought when nothing above is missing. A need the add-on cannot compare (an unknown faction
name, a faction line it cannot read, a friendship rank given by name that is not your current rank while
you are below the top rank, an achievement it cannot find or finds several times with only some done, a
quest, a renown rank line, a garrison building, a holiday line, a Timewalking vendor, or a calendar that
has not loaded, is locked or hides holidays) or a price it cannot read counts as missing: the add-on sends
you nowhere it could not check. What the text does not name, it cannot see (see Known gaps). A vendor row
is grey when no decor there passed every check; it then names the reason of the first decor its tooltip
lists.

Faction names are compared without letter case, with a no-break space read as a space. A name the list
does not know is tried once more without a leading article, as some texts write `The Golden Lotus` or
`Les Souffrenuit` where the list writes `Golden Lotus` or `Souffrenuit`. A name that stands
for several factions in the reputation list, such as `Bilgewater Cartel`, must give the same answer for
each; otherwise it cannot be checked. The achievements are read at the first check, again after you earn
one the list did not show, and once more when the game sends your account's achievement list.

When you click a vendor, the check runs again with your current currencies, items, reputation,
achievements and holidays. If nothing there can be bought then, the add-on sets no waypoint and takes its
previous one away, so no arrow leads where the chat says no.

## 5. Set the waypoint

Blizzard's own map pins and objective tracker ask for a vendor's spot only while the decor is tracked.
So a click tracks one decor you can buy there, as a Shift-click in the Decor Catalog does; it then shows in the
game's objective tracker. A decor of the vendor you track already comes first: it takes no new tracking slot,
and the game tracks at most 15 collectables at once.
The click also turns the game's own navigation to it, which leads across continents and through portals
where the game knows a route; where it knows none, its objective tracker says so.
With TomTom, the add-on asks for the vendor's map and the spot of that decor on it, and gives both to
TomTom. If the answer is still on its way, it asks again up to 6 times, every half second. A spot on the
way, such as a portal, is not given to TomTom. A click on another vendor you can buy from lets go of the decor
the add-on tracked for the last one, and of its TomTom waypoint; a click that leads to the same decor keeps it.
A click that sets no waypoint lets go of both as well, and ends the game's navigation the add-on turned on;
navigation you turned on yourself stays. Decor you tracked yourself stays tracked. One exception: the
add-on remembers what it turned on at its last click, not who turned it on last. If you turn that tracking
or navigation off and on again, the add-on's next click that leads to other decor, or sets no waypoint,
ends it.

For some decor the list shows another vendor than the one the game names (see 2.), and tracking it would lead
to the game's. So a click uses decor for which the game names the clicked vendor, if you can buy any there.
If there is none, the add-on tracks nothing and gives TomTom the vendor's spot from its own list; without
TomTom, the chat shows that spot, for example `Gronthul (Razorwind Shores): 54.1, 59.1`. The list also steps
in when the game gives TomTom no spot for one of these vendors, or a spot on another map.

## Known gaps

- The game does not document which number its vendor lookup expects. The add-on tries two, the number the
  game's tracking gives and the decor's own, and keeps the answer whose vendor name appears in the decor's
  text. If the text names neither vendor (for example `Draenor World Vendors`), it keeps the tracking's
  answer, unless the text names a vendor in a place of your faction (see 2.), and `/hv debug` counts it as
  unconfirmed. An answer without a zone then counts as elsewhere, as a waypoint there would lead where
  nobody stands: the game's data (12.1.7) lists five vendors of no place for 83 decor. For 34 of them the
  text names a vendor in each housing zone, so they are listed there. For 19 the tracking names a test
  vendor (`Decor Z. Tauren`) as the only vendor, for example for the decor Mumples sells in Revendreth. The
  other 30 are sold by Botanist Taania or the Stolen Royal Vendorbot too; when the game answers with the
  vendor of no place, they count as elsewhere unless the lookup by the decor's own number names the other
  one. The decor's own number alone is not trusted, as another collectable may have the same
  number: without the tracking's answer, such decor counts as still loading. `/hv debug` shows which way
  worked.
- Quests: the text names a quest but gives no number, so the add-on cannot see whether you did it. Decor
  with a quest line gets no waypoint, also when you did the quest or when the quest is only another way to
  get the decor. In the game's data this is about 340 decor; for about 135 of them no purchase condition
  names the quest. Most of those (99) name `Decor Treasure Hunt` at the vendors of the starter
  neighbourhoods. If you can buy such decor there without the hunt, please report it.
- Timewalking vendors: the add-on cannot see which expansion's Timewalking runs, so their decor gets no
  waypoint.
- Holiday vendors are checked against the game's calendar. It loads when the window opens, so right after
  login they may show as `cannot be checked` until you click **Search again**. In dungeons, raids,
  battlegrounds and arenas, and during boss fights, the calendar is locked, and they cannot be checked
  there. With the calendar's filter **Holidays** off, the
  calendar lists no holiday, so they cannot be checked either: turn it on under **Filters** in the calendar.
  A line such as `Available to purchase just before Hallow's End` cannot be checked: the calendar does not
  say how long before. A new holiday currency is not known.
- Whether a vendor stands there right now (phases, quest lines, spawns) is known only to the game server.
- The add-on knows only what the decor's text names, and some vendors ask for more. For example, the
  vendors of `Kotmogu Pedestal` and `Kotmogu Orb of Power` also want the achievement `Master of Temple of
  Kotmogu`, and `Horrific Head of the Horseman` also needs the Headless Horseman defeated through the
  Group Finder; the texts name neither. The add-on may send you to such a vendor before you can buy there.
  No catalog or tracking answer of the game names such conditions.
- Some texts name a higher price than the vendor asks. In the game's data (12.1.7) this is the Honor at
  Riica and Joruh, the War Resources at Caspian and the Echoes of Ny'alotha at MOTHER. The add-on then says
  you lack it although you could buy there.
- When several vendors sell a decor, the game picks the one it leads to when you click. That is the vendor
  the list shows, unless the list put one of your faction in its place (see 2.) or the game changed its
  choice since the search; after such a change the price there may differ.
- The spots in the add-on's own list are those of 12.1.7. If a patch moves such a vendor, the waypoint leads
  to the old spot; if it brings a new one the game does not lead you to, the chat says `No waypoint.` with
  the vendor's name and zone. Please report both.
- Class halls: some vendors stand in a hall that only one class can enter. The text does not say which
  class, so the add-on may send you to a hall your character cannot enter.
- An achievement the add-on cannot find by its name cannot be checked. In the game's data (12.1.7) this is
  1 of 254 vendor offers with an achievement in English, 8 in German, 3 in French, 2 in Spanish and 1 in
  Italian. The achievement window leaves out the other faction's achievements and those hidden until
  earned; for a new account that makes up to 9 in English, 16 in German, 11 in French, 10 in Spanish and 9
  in Italian. An achievement found several times, with only some of them done, cannot be checked either, for
  example a name that a Remix achievement shares.
- A faction name the text writes in another form than the reputation list cannot be checked, for example
  German `Der Goldene Lotus` against `Goldener Lotus` (1 decor). A leading article from the language file's
  list, followed by a space (`The`, `Les`, `Los`), is understood; a shortened one such as French `l'` is not.
  A standing written as a phrase or as a wrong word cannot be checked either, for example French
  `relation honorée` for `Honoré`, or `Gilnéas - Région` for `Révéré` (1 decor each).
- A garrison building need cannot be checked: the add-on does not look into your garrison, so such decor
  gets no waypoint even when you have the building. In the game's data these are 2 decor.
- The decor the add-on tracked is forgotten at `/reload` and logout: it stays in the objective tracker
  until you stop tracking it, and a click that sets no waypoint does not end the game's navigation to it.
  Buying it does not end the tracking either; the game ends it when the decor reaches your House Chest.
- Currencies: only what the current character holds counts, not what other characters could transfer.
- Items in the bank count as owned. You may have to fetch them before you buy.
- That the game gives the vendor's spot once the decor is tracked follows Blizzard's own code; it is not
  confirmed in the game yet. If TomTom never gets a waypoint and the chat always says
  `The game leads you to ... if it knows the way.`, please report it.
