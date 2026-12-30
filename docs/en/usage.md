# Usage

## Open and close

- Type `/decorscout` in the chat, or click **Decor Scout** in the add-on menu next to
  the minimap.
- Close it with `Esc`, with the X in the corner, or with `/decorscout` again.
- Drag the window by its frame to move it. It stays there until you log out or type `/reload`; then it
  opens in the middle again.

## The window

**Status line** (top): while the search runs it shows `Searching the catalog... 40%`. Afterwards it shows how
many vendors were found and how much decor you are missing there, for example
`Vendors: 12, missing decor: 154.` If the game has not said yet where some decor comes from, it adds
`still loading: 30`. `Vendors where you own everything: 9.` counts the vendors without a row, as nothing is
missing there.

**List:** one row per vendor that sells decor you do not own yet. Decor that several vendors sell stands in
the row of each; the status line counts it once. Vendors who serve only the other faction are left out: of the
two housing zones, the Horde sees the vendors of Razorwind Shores, the Alliance those of Founder's Point.

You own a decor as soon as you have one piece of it, also one you never bought: the game gives you one for
many quests and achievements, even for those you did long ago. A decor item still in your bags counts as not
owned until you use it.

- Left: the picture of a decor this vendor sells.
- First line: the vendor's name. Grey when no decor there passed every check.
- Second line: the zone. When no decor passed, the reason instead, in red: the one of the first decor in
  the tooltip, for example `Not enough Resonance Crystals: 300 of 750`.
- Right: how much of it you can buy now, for example `3 of 5 buyable`.

Vendors where you can buy the most come first. Vendors where no decor passed come last.

**Search again** (bottom right): starts a new search.

## What the tooltip shows

Hover a row to see:

- the vendor and its zone,
- the decor you are missing there (up to 12; the rest is counted as `and 8 more`), decor you can buy first,
- next to each decor its price: `750` and the currency icon. In red as `300/750` when you have too little,
- below a decor its needs: quests, achievements, reputation and class green when you meet them, red when
  not, grey with `(cannot be checked)` when the add-on cannot compare them; such decor does not count as
  buyable. Examples: `Requires quest: The Prophet's Final Message`, `Only for: Monk`, `Requires Council of
  Dornogal: Renown 10 (you: Renown 7)`, `Requires achievement: Ready for War`. When only another of your
  characters has done a quest, the line adds `(done by another of your characters)` and stays red: the
  vendor may refuse to sell to this one. Always red is `Only for players who own one already`: the vendor
  sells further copies only. Always grey are garrison building, holiday and shop lines, the vendors of
  Timewalking and of neighbourhood Endeavors, and a quest or renown rank that only the decor's text names. A
  holiday vendor is green while its holiday runs, red when it does not, and grey when the calendar cannot
  tell (see [Troubleshooting](troubleshooting.md)),
- `Price could not be read.` in grey when the add-on could not find the price. Such decor does not count as
  buyable,
- in grey the decor of this vendor you own already, for example
  `You already own: Maldraxxi Shielding Lattice` (up to 12; the rest is counted),
- at the bottom `Click to set a waypoint.`

Gold is never checked and never shown.

## Set a waypoint

Click a row. The add-on checks your currencies, items, quests, reputation, achievements and holidays again at
that moment and leads you to the vendor, whether you can buy there or not.

- The game's own navigation leads you to the vendor, also across continents, where the game knows a route.
  With TomTom you also get its arrow while you are on the vendor's continent and outside instances
  (`Waypoint set: Jorid (Dornogal).`); without TomTom the chat says
  `The game leads you to Jorid (Dornogal) if it knows the way.` A new waypoint from this add-on replaces its
  previous one.
- If you cannot buy anything there, the chat first names what blocks, for example
  `Requires Council of Dornogal: Renown 10`. Decor whose price or need the add-on cannot check does not count
  as buyable (see [Troubleshooting](troubleshooting.md)).
- The game's own way leads to one vendor of a decor only. For every other vendor, about one in three of the
  list, the add-on brings the spot itself and tracks nothing: TomTom gets it, and without TomTom the game's
  map gets a pin, which replaces a pin of yours. Where that map takes no pin, the chat gives the spot, for
  example `Kil'rip (Frostfire Ridge): Frostwall 51.4, 61.0`: on the map of Frostwall, 51.4 percent from the
  left and 61.0 percent from the top.
- For the game's navigation the add-on tracks one decor of the vendor, as a Shift-click in the Decor Catalog
  does: one you track already if there is one, as it takes no new tracking slot, otherwise one you can buy
  before one you cannot. You see it in the game's objective tracker. A click on another vendor lets go of
  it, a click that leads to the same decor keeps it; decor you tracked yourself before the click stays
  tracked. Decor the add-on tracked stays its own, also when you turn that tracking off and on again: the
  next click that leads to other decor ends it (see [How it works](how-it-works.md)).
- For a vendor the game does not lead to, an entry of the add-on's own stands below the objective tracker,
  headed **Decor Scout**: the first decor of the tooltip, the vendor and the zone. Click it, or the pin
  beside it, and the add-on leads you there once more, as with a click on the vendor in the window. It makes
  way for the next vendor you click, and goes when that decor reaches your House Chest. To end it yourself,
  right-click it and choose **Untrack**; its waypoint goes as well.
- If the game will not track the decor and the add-on does not know the vendor's spot either, you get no
  waypoint, and the add-on takes its previous one away. The chat says why, for example
  `No waypoint. The tracking limit has been reached`.

## When the list is searched

- every time you open the window,
- when you press **Search again**,
- by itself while the status line shows `still loading`: after 2 seconds,
  at most 3 times after each opening or **Search again**.

Two seconds after the last search the list is drawn once more, without a search: by then the game has sent the
names of the quests.

The list does not follow changes while it is open. After you buy decor or earn currency or reputation,
open the window again or press **Search again**. While the window is closed, the add-on searches nothing.

## Slash commands

| Command | What it does |
| --- | --- |
| `/decorscout` | opens or closes the window |
| `/hv` | the same, unless another add-on uses it, such as Housing Vendor |
| `/decorscout debug` | prints what the add-on found, for error reports (see [Troubleshooting](troubleshooting.md)) |
| `/decorscout` with anything else | prints a short help |
