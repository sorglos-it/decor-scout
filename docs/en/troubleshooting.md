# Troubleshooting

In the game, only the list has been seen at work so far. If something does not work, type `/hv debug` and
send the lines it prints together with a description as an [issue](https://github.com/sorglos-it/housing-vendors/issues).

## Messages in the status line

| Message | Meaning | What to do |
| --- | --- | --- |
| `Searching the catalog... 40%` | the search runs | wait |
| `Vendors: 12, missing decor: 154.` | the search is done | nothing |
| `..., still loading: 30.` | the game has not sent the vendor of 30 decor yet, or sent one the add-on cannot confirm; the add-on searches again by itself, up to 3 times | wait, or press **Search again**. If the number stays, see the vendor lookup in [How it works](how-it-works.md), Known gaps |
| `Vendors: 0, missing decor: 0, still loading: 30.`, also after **Search again** | the game named no vendor for any decor. It may answer only for decor you track; then the add-on cannot list vendors | send the lines of `/hv debug` |
| `Unreadable catalog entries: 2.` | 2 catalog entries caused an error and were skipped | `/hv debug` shows the first error; please report it |
| `Housing is not available in this game version.` | the game lacks the housing catalog or the collection tracking | use World of Warcraft Retail, patch 12.0.5 or later |
| `The Decor Catalog did not answer. Try again in a moment.` | no answer within 10 seconds | press **Search again** |

## Messages in an empty list

| Message | Meaning | What to do |
| --- | --- | --- |
| `Vendors that sell decor you are missing appear here.` | no vendor found | you may own all decor sold by vendors; or the data is still loading: press **Search again** |
| `Collection tracking is unavailable right now, so no vendor can be found.` | the game reports its collection tracking as off | try again later; check whether shift-click tracking works in the catalog |

## Messages in the chat

Each line starts with `Housing Vendors:` in blue; the table leaves that out.

| Message | Meaning | What to do |
| --- | --- | --- |
| `Waypoint set: Jorid (Dornogal).` | TomTom has the waypoint. The game's own navigation leads too where it knows a route, except for a vendor it would not lead to, mostly in your faction's housing zone: there TomTom leads alone. Where it knows no route, its objective tracker says `Route unavailable`. TomTom's arrow shows while you are on the vendor's continent and outside instances | follow TomTom's arrow, and the game's when it shows one |
| `The game leads you to Jorid (Dornogal) if it knows the way.` | TomTom is not installed, or the game gave no spot for TomTom; the game's own navigation leads where it knows a route. Where it knows none, its objective tracker says `Location unavailable` or `Route unavailable` | follow the game's arrow. If TomTom is installed and this comes for every vendor, please report it |
| `Gronthul (Razorwind Shores): 54.1, 59.1` | TomTom is not installed, and for the decor of this vendor the game would lead to another one, mostly in the other faction's housing zone. So the chat gives the vendor's spot on the zone's map, in percent from the left and from the top | go to that spot, or install TomTom and click again |
| `No decor here passed every check. Requires Council of Dornogal: Renown 10` | as far as the add-on can tell, you cannot buy anything at the vendor you clicked; the reason after it stands in the next table. The way there comes all the same, in a line of its own | see the next table |
| `No waypoint. Gronthul (Razorwind Shores)` | for the decor of this vendor the game would lead to another one, and the add-on does not know where this one stands | look for the vendor in that zone, and please report it |
| `No waypoint. The tracking limit has been reached` | you track 15 collection items (appearances and decor) already; quests and achievements do not count | stop tracking one in the **Collections** part of the objective tracker (Shift-click it) and click again |
| `No waypoint. This item can't be tracked` | the game will not track this decor | look for the vendor yourself |
| `/hv opens the list. /hv debug shows what the add-on found.` | you typed an unknown command | use `/hv` or `/hv debug` |

## Why you cannot buy

The first reason stands in red in the vendor's row, and in the chat after `No decor here passed every check.`

| Reason | Meaning | What to do |
| --- | --- | --- |
| `Not enough Resonance Crystals: 300 of 750` | you have too little of that currency or item. A few decor texts name a higher price than the vendor asks (see Known gaps in [How it works](how-it-works.md)) | collect more of it, or look at the price at the vendor |
| `Requires Council of Dornogal: Renown 10` | your reputation is too low | raise it first |
| `Requires Farmer Fung: Friendly (cannot be checked)` | the add-on cannot compare this reputation need | check it in your reputation window |
| `Requires achievement: Explorer` | your account does not have this achievement | earn it first |
| `Requires achievement: Explorer (cannot be checked)` | the add-on did not find this achievement by its name in the category the text names, for example because the achievement window does not show the other faction's achievements, or it found it several times with only some done | look it up in the achievement window |
| `Requires quest: The Prophet's Final Message` | the vendor sells this decor only after this quest, and the character you play has not done it | do the quest first |
| `Requires quest: The Prophet's Final Message (done by another of your characters)` | another of your characters has done the quest, this one has not. Players report that vendors then often refuse to sell, although the game calls the quest done for the whole account | log in with the character that did the quest and buy with it |
| `Requires achievement: Prepared for a Showdown (done by another of your characters)` | every character earns this achievement alone, and this one has not | log in with the character that has it, or earn it with this one |
| `Requires treasure: Triple-Locked Safebox` or `Requires a Deed of Patronage` | the vendor sells this decor only after the character you play has found this treasure or used such a deed | find the treasure or get the deed first |
| `Only for: Monk` | only a character of this class or race reaches the vendor or may buy there, for example in a class hall | log in with such a character. For `Dracthyr`, Exalted with the Dark Talons (Horde) or the Obsidian Warders (Alliance) does as well |
| `Only for players who own one already` | this decor came with a promotion, and the vendor sells further copies only | nothing: without the first one you cannot buy it |
| `Not for: Rogue` | players report that this vendor is gone for characters of this class | log in with a character of another class |
| `The vendor asks for something more (cannot be checked)` | the vendor has a condition an add-on cannot see, for example a run through the Group Finder | look at the decor at the vendor, its tooltip names the condition |
| `Quest: ... (cannot be checked)` | a later patch than 12.1.7 brought this decor. Its text names a quest, or a renown rank (`Renown: ...`), and the add-on does not know whether the vendor asks for it | look at the decor at the vendor |
| `Shop (cannot be checked)` | a vendor sells this decor only after you got it from the in-game shop or a promotion | if you have it from there, buy it at the vendor |
| `Building: Enchanter's Study (cannot be checked)` | the vendor stands in a garrison building, and the add-on does not look into your garrison | if you have that building, go there |
| `Available to purchase just before Hallow's End (cannot be checked)` | the game's text sells this decor shortly before a holiday; the calendar does not say how long before | go there shortly before the holiday |
| `Vendor only there during its event` | a holiday vendor, and the game's calendar shows that its holiday does not run now | go there while the holiday runs |
| `Vendor only there during its event (cannot be checked)` | a Timewalking vendor (Timewarped Badges), a trader of a neighbourhood Endeavor (Community Coupons), one of three decor of the housing zones' holiday vendors whose text names no holiday, or a holiday vendor while the calendar has not loaded, is locked (in a dungeon, raid, battleground or arena, or during a boss fight), or its filter **Holidays** is off | Timewalking, Endeavor: go there while it runs. Holiday: turn on **Holidays** under **Filters** in the game's calendar, then click **Search again** outside an instance |
| `Price could not be read.` | the add-on did not find the price, so it cannot check it | look at the price in the catalog |

## Marks in the tooltip

| Mark | Meaning |
| --- | --- |
| `Price could not be read.` | the add-on did not find the price for this vendor in the decor's text, so the decor does not count as buyable |
| `(cannot be checked)` | a need the add-on cannot compare (reputation, an achievement it cannot find or finds several times, a quest or renown rank only the text names, a garrison building, a holiday or shop line, a Timewalking or Endeavor vendor, a calendar it cannot read or that hides holidays), so the decor does not count as buyable |
| `(done by another of your characters)` | this character has not done the quest or earned the achievement, and the vendor may refuse to sell to it |
| red `300/750` | you have 300 of the 750 needed |
| `Item 12345`, `Currency 3008` or `Requires quest: 37322` instead of a name | the game has not sent the name yet. Hover the row again; the red reason in the list follows after **Search again** |

## What `/hv debug` prints

Two lines, and a third after an error, each after `Housing Vendors:` like every chat line of the add-on.
The numbers below are made up; they only show the form.

1. `Catalog 2088, missing 920, at vendors 640, elsewhere 250, loading 30, unreadable 0. Vendors 85, price unread 4, unchecked needs 2. Tracking yes, TomTom yes.`
   How many catalog entries came back, how many you are missing, how many of those are sold by vendors,
   come from elsewhere or are still loading, how many entries failed, the number of vendors, how many prices
   and needs could not be checked, whether the game's collection tracking is on and whether TomTom is loaded.
2. `Vendor lookup: 320 by target, 320 by decor, 0 unconfirmed.` Which way of asking for the vendor worked.
   Unconfirmed: the decor's text names neither answer's vendor, so the add-on took the one the game's
   tracking named. Please report these numbers: they decide which way the next version keeps.
3. Only after an error: `First error: ...` with the text of the first error.
