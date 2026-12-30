# Changelog

## 12.1.7.2 (2026-12-30)

- First release on GitHub. To install it, unpack its ZIP into the game's `AddOns` folder; no script is needed
  any more.
- The version number starts with the version of the game now: 12.1.7.2 is made for patch 12.1.7, and only the
  last part counts the versions of the add-on. It follows 0.1.3.0.
- Corrected the grammar of three texts in the window: two in Italian, one in French.
- The documentation is there in German, French, Italian and Spanish, too.

## 0.1.3.0 (2026-12-29)

- A vendor's tooltip names the decor you own from there already: `You already own: ...`. Before, the list left
  it out without a word, as if it had missed it. You may own decor you never bought: the game gives you a
  piece of 262 decor for quests and achievements, also for those you did long ago.
- The status line counts the vendors where you own everything. They have no row.
- The search goes through the whole catalog, no longer only through what the game's filter calls not
  collected.

## 0.1.2.2 (2026-12-29)

- The add-on is called **Decor Scout** in every language now: in its window, in the add-on list and menu,
  below the quests and in the chat.

## 0.1.2.1 (2026-12-29)

- The add-on's folder and this repository are called `decor-scout` now, like the add-on. If you had it before,
  delete the folder `housing-vendors` in AddOns: the game would load both.

## 0.1.2.0 (2026-12-29)

- New name **Decor Scout** and new command `/decorscout`, in place of `/mdv` and `/missingdecor`: there is
  another add-on called Decor Vendor, and the old name held its name whole. `/hv` opens the window as before,
  and in German, French, Italian and Spanish the add-on keeps its title.

## 0.1.1.3 (2026-12-29)

- The add-on's own entry below the objective tracker can be clicked now: a left-click leads you to the
  vendor, as a click in the window does. The pin beside it stands for that, as in the game's list.

## 0.1.1.2 (2026-12-28)

- A click shows under your quests again. Where the game's own way does not lead to the vendor, the add-on
  adds an entry of its own below the objective tracker: the decor, the vendor and the zone. To end it,
  right-click it and choose **Untrack**.

## 0.1.1.1 (2026-12-28)

- `/hv` opens the window again, as before 0.1.0.0, unless another add-on uses that command.

## 0.1.1.0 (2026-12-28)

- Lists every vendor of a decor, not just the one the game names: on the data of 12.1.7 a character without
  any decor sees 242 vendors instead of 170 as Horde and 250 instead of 182 as Alliance, with 260 and 218 more
  decor.
- A click leads to these vendors, too: without TomTom the add-on sets a pin on the game's map; where that map
  takes no pin, the chat gives the spot.
- About 100 more decor whose vendor asks for something the decor's text leaves out.
- Vendors in a garrison building: the list names the building you need.
- Vendors who serve one faction only are now left out for the other one wherever they stand; Tiragarde Sound
  is open to both factions again.

## 0.1.0.0 (2026-12-24)

- First release.
- New name **Missing Decor Vendors** and new command `/mdv` (or `/missingdecor`): another add-on, Housing
  Vendor, already opens with `/hv`, and two add-ons with one command get in each other's way.

## 0.0.1.0 (2026-12-17)

- First version: a window lists the vendors that sell decor you do not own yet.
- Checks the special currencies and items the decor costs and the quests, achievements, reputation and class
  its vendor asks for, at every search and again at every click; gold is not checked. What the decor's
  catalog text leaves out comes from a list in the add-on, made from the game's data of 12.1.7. A quest counts
  only when this character has done it; the list says when only another of your characters has.
- Holiday vendors count only while the game's calendar shows their holiday. What it cannot check does not
  count as buyable, for example decor from a garrison building or the in-game shop, an achievement it cannot
  find or finds several times with only some done, and the vendors of Timewalking and of neighbourhood
  Endeavors.
- Lists only vendors of your own faction in the two housing zones, in Orgrimmar, Stormwind City and six more
  places where only one faction shops.
- A click leads to every vendor of the list. Where nothing can be bought yet, the chat says what is missing.
- A click tracks one decor of the vendor, or uses one you track already, and turns the game's own navigation
  to it; with TomTom it also sets a TomTom waypoint there. Where the game would lead to the other faction's
  vendor, only TomTom leads, or the chat gives the spot. A click that sets no waypoint takes the add-on's
  previous one away.
- Five languages: German, English, Spanish, French, Italian.
