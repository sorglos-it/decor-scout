# Usage

## Open and close

- Type `/hv` (or `/housingvendors`) in the chat, or click **Housing Vendors** in the add-on menu next to the
  minimap.
- Close it with `Esc`, with the X in the corner, or with `/hv` again.
- Drag the window by its frame to move it. It opens in the middle of the screen again next time.

## The window

**Status line** (top): while the search runs it shows `Searching the catalog... 40%`. Afterwards it shows how
many vendors were found and how much decor you are missing there, for example
`Vendors: 12, missing decor: 154.` If the game has not sent the vendor of some decor yet, it adds
`still loading: 30`.

**List:** one row per vendor that sells decor you do not own yet.

- Left: the picture of a decor this vendor sells.
- First line: the vendor's name. Grey when you cannot buy anything there yet.
- Second line: the zone. When nothing can be bought, the reason instead, in red, for example
  `Not enough Resonance Crystals: 300 of 750`.
- Right: how much of it you can buy now, for example `3 of 5 buyable`.

Vendors where you can buy the most come first. Vendors where you cannot buy anything come last.

**Search again** (bottom right): starts a new search.

## What the tooltip shows

Hover a row to see:

- the vendor and its zone,
- the decor you are missing there (up to 12; the rest is counted as `and 8 more`), decor you can buy first,
- next to each decor its price: `750` and the currency icon. In red as `300/750` when you have too little,
- below a decor its reputation need: green when you have it, red when not, grey with `(cannot be checked)`
  when the add-on cannot compare it; such decor gets no waypoint. Example: `Needs Council of Dornogal: Renown 10 (you: Renown 7)`,
- `Price could not be read.` in grey when the add-on could not find the price. Such decor gets no waypoint,
- at the bottom `Click to set a waypoint.`, or `Nothing here can be bought yet.` in red.

Gold is never checked and never shown.

## Set a waypoint

Click a row. The add-on checks your currencies, items and reputation again at that moment.

- If you can buy at least one decor there, you get a waypoint to the vendor: with TomTom an arrow
  (`Waypoint set: Jorid (Dornogal).`), without TomTom the game's own map pin
  (`Map pin set: Jorid (Dornogal). TomTom adds an arrow.`). A new waypoint from this add-on replaces its
  previous one.
- If you cannot buy anything there, you get no waypoint. The chat says why, for example
  `No waypoint. Needs Council of Dornogal: Renown 10`. The same happens when the add-on cannot
  check a price or a reputation need there.
- If the game knows the vendor's map but not the exact spot, the map opens and the chat names the zone.

## When the list is searched

- every time you open the window,
- when you press **Search again**,
- by itself while the game still sends vendor data (`still loading` in the status line): after 2 seconds,
  at most 3 times per opening.

The list does not follow changes while it is open. After you buy decor or earn currency or reputation,
open the window again or press **Search again**. When the window is closed, the add-on does nothing.

## Slash commands

| Command | What it does |
| --- | --- |
| `/hv` or `/housingvendors` | opens or closes the window |
| `/hv debug` | prints what the add-on found, for error reports (see [Troubleshooting](troubleshooting.md)) |
| `/hv` with anything else | prints a short help |
