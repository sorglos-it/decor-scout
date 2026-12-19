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
| `Gronthul (Razorwind Shores): 54.1, 59.1` | TomTom is not installed, and for what you can buy at this vendor the game would lead to another one, mostly in the other faction's housing zone. So the chat gives the vendor's spot on the zone's map, in percent from the left and from the top | go to that spot, or install TomTom and click again |
| `No waypoint. Gronthul (Razorwind Shores)` | for what you can buy at this vendor the game would lead to another one, and the add-on does not know where this one stands | look for the vendor in that zone, and please report it |
| `No waypoint. Not enough Resonance Crystals: 300 of 750` | you clicked a vendor where you cannot buy anything yet. A few decor texts name a higher price than the vendor asks (see Known gaps in [How it works](how-it-works.md)) | collect more of that currency or item, or look at the price at the vendor |
| `No waypoint. Requires Council of Dornogal: Renown 10` | your reputation is too low | raise it first |
| `No waypoint. Requires Farmer Fung: Friendly (cannot be checked)` | the add-on cannot compare this reputation need, so it sends you nowhere | check it in your reputation window and go there yourself |
| `No waypoint. Requires achievement: Explorer` | your account does not have this achievement | earn it first |
| `No waypoint. Requires achievement: Explorer (cannot be checked)` | the add-on did not find this achievement by its name in the category the text names, for example because the achievement window does not show the other faction's achievements, or it found it several times with only some done | look it up in the achievement window and go there yourself |
| `No waypoint. Quest: Revamping the Recoil (cannot be checked)` | the decor needs a quest, and the add-on cannot see quests | if you did the quest, go there yourself |
| `No waypoint. Renown: Ritual Sites Rank 7 (cannot be checked)` | the vendor asks for a renown rank on a line of its own, which the add-on cannot compare | check your renown and go there yourself |
| `No waypoint. Building: Enchanter's Study (cannot be checked)` | the vendor stands in a garrison building, and the add-on does not look into your garrison | if you have that building, go there yourself |
| `No waypoint. Available to purchase just before Hallow's End (cannot be checked)` | the game's text sells this decor shortly before a holiday; the calendar does not say how long before | go there shortly before the holiday |
| `No waypoint. Vendor only there during its event` | a holiday vendor, and the game's calendar shows that its holiday does not run now | go there while the holiday runs |
| `No waypoint. Vendor only there during its event (cannot be checked)` | a Timewalking vendor (Timewarped Badges), or a holiday vendor while the calendar has not loaded, is locked (in a dungeon, raid, battleground or arena, or during a boss fight), or its filter **Holidays** is off | Timewalking: go there while its Timewalking runs. Holiday: turn on **Holidays** under **Filters** in the game's calendar, then click **Search again** outside an instance |
| `No waypoint. Price could not be read.` | the add-on did not find the price, so it cannot check it | look at the price in the catalog and go there yourself |
| `No waypoint. The tracking limit has been reached` | you track 15 collection items (appearances and decor) already; quests and achievements do not count | stop tracking one in the **Collections** part of the objective tracker (Shift-click it) and click again |
| `No waypoint. This item can't be tracked` | the game will not track this decor | look for the vendor yourself |
| `/hv opens the list. /hv debug shows what the add-on found.` | you typed an unknown command | use `/hv` or `/hv debug` |

## Marks in the tooltip

| Mark | Meaning |
| --- | --- |
| `Price could not be read.` | the add-on did not find the price for this vendor in the decor's text, so it sends you nowhere for this decor |
| `(cannot be checked)` | a need the add-on cannot compare (reputation, an achievement it cannot find or finds several times, a quest, a renown rank line, a garrison building, a holiday line, a Timewalking vendor, a calendar it cannot read or that hides holidays), so it sends you nowhere for this decor |
| red `300/750` | you have 300 of the 750 needed |
| `Item 12345` or `Currency 3008` instead of a name | the game has not sent the name yet. Hover the row again; the red reason in the list follows after **Search again** |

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
