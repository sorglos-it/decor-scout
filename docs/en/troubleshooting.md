# Troubleshooting

Not tested in the game yet. If something does not work, type `/hv debug` and send the lines it prints
together with a description.

## Messages in the status line

| Message | Meaning | What to do |
| --- | --- | --- |
| `Searching the catalog... 40%` | the search runs | wait |
| `Vendors: 12, missing decor: 154.` | the search is done | nothing |
| `..., still loading: 30.` | the game has not sent the vendor of 30 decor yet; the add-on searches again by itself, up to 3 times | wait, or press **Search again** |
| `Unreadable catalog entries: 2.` | 2 catalog entries caused an error and were skipped | `/hv debug` shows the first error; please report it |
| `Housing is not available in this game version.` | the game lacks the housing catalog or the collection tracking | use World of Warcraft Retail, patch 12 |
| `The housing catalog did not answer. Try again in a moment.` | no answer within 10 seconds | press **Search again** |

## Messages in an empty list

| Message | Meaning | What to do |
| --- | --- | --- |
| `Vendors that sell decor you are missing appear here.` | no vendor found | you may own all decor sold by vendors; or the data is still loading: press **Search again** |
| `Collection tracking is unavailable right now, so no vendor can be found.` | the game reports its collection tracking as off | try again later; check whether shift-click tracking works in the catalog |

## Messages in the chat

| Message | Meaning | What to do |
| --- | --- | --- |
| `Waypoint set: Jorid (Dornogal).` | TomTom shows the way | follow the arrow |
| `Map pin set: Jorid (Dornogal). TomTom adds an arrow.` | TomTom is not installed; the game's own map pin is set | install TomTom if you want an arrow |
| `No waypoint. Not enough Resonance Crystals: 300 of 750` | you clicked a vendor where you cannot buy anything yet | collect more of that currency or item |
| `No waypoint. Needs Council of Dornogal: Renown 10` | your reputation is too low | raise it first |
| `No waypoint. Needs Farmer Fung: Friendly (cannot be checked)` | the add-on cannot compare this reputation need, so it sends you nowhere | check it in your reputation window and go there yourself |
| `No waypoint. Price could not be read.` | the add-on did not find the price, so it cannot check it | look at the price in the catalog and go there yourself |
| `The exact spot of Jorid is unknown. Look for it in Dornogal.` | the game gave no position; the vendor's map opens if it is known | look on the map. If this comes for every vendor, please report it |
| `This map takes no pin. Jorid is in Dornogal.` | without TomTom, the game does not allow a pin on that map | install TomTom, or look yourself |
| `Not possible during combat.` | without TomTom, the map pin cannot be set in combat | click again after the fight |
| `/hv opens the list. /hv debug shows what the add-on found.` | you typed an unknown command | use `/hv` or `/hv debug` |

## Marks in the tooltip

| Mark | Meaning |
| --- | --- |
| `Price could not be read.` | the add-on did not find the price for this vendor in the decor's text, so it sends you nowhere for this decor |
| `(cannot be checked)` | a reputation need the add-on cannot compare, so it sends you nowhere for this decor |
| red `300/750` | you have 300 of the 750 needed |
| `Item 12345` or `Currency 3008` instead of a name | the game has not sent the name yet. Hover the row again; the red reason in the list follows after **Search again** |

## What `/hv debug` prints

Two lines, and a third after an error. The numbers below are made up; they only show the form.

1. `Catalog 2088, missing 920, at vendors 640, elsewhere 250, loading 30, unreadable 0. Vendors 85, price unread 4, unchecked needs 2. Tracking yes, TomTom yes.`
   How many catalog entries came back, how many you are missing, how many of those are sold by vendors,
   come from elsewhere or are still loading, how many entries failed, the number of vendors, how many prices
   and needs could not be checked, whether the game's collection tracking is on and whether TomTom is loaded.
2. `Vendor lookup: 320 by target, 320 by decor, 0 unconfirmed.` Which way of asking for the vendor worked.
   Please report these numbers: they decide which way the next version keeps.
3. Only after an error: `First error: ...` with the text of the first error.
