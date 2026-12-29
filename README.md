# Decor Scout

[![Release](https://img.shields.io/github/v/release/sorglos-it/decor-scout)](https://github.com/sorglos-it/decor-scout/releases)
[![License](https://img.shields.io/github/license/sorglos-it/decor-scout)](LICENSE)
[![Donate](https://img.shields.io/badge/Donate-PayPal-blue)](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)

A World of Warcraft add-on for player housing. It lists the vendors that still sell decor you do not own
and shows you the way to the one you click: the game's own navigation, and with TomTom also its arrow
while you are on the vendor's continent.
It also says whether you can buy there: it checks that you have enough of the special currencies and items the
decor costs, and that you meet what the vendor asks: quests, achievements, reputation, your class. Gold is not
checked.

| Folder | Purpose | Language | Start | Build |
| --- | --- | --- | --- | --- |
| `apps/desktop` | the add-on for the WoW Retail client | Lua 5.1 | `/decorscout` in game | – |

## Start in 3 steps

1. Download the repository (**Code**, **Download ZIP**) and unpack it, or clone it. Open PowerShell in the
   folder that holds `tools` and `apps` (after Windows' **Extract All**, the inner `decor-scout-main`)
   and copy the add-on into the game (change the path if your game is installed elsewhere):

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\tools\install.ps1 -AddOns "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns"
   ```

2. Start the game. If it is running, quit it and start it again: `/reload` does not find a new add-on.
3. Type `/decorscout`, hover a vendor to see what it sells, and click it for the waypoint.

## Limits

- The list, what blocks and the way to a vendor have been seen at work in the game, with TomTom installed.
  Not every vendor has been visited, and none of those 0.1.1.0 added. Please report a wrong or a missing one
  as an [issue](https://github.com/sorglos-it/decor-scout/issues), with the lines `/decorscout debug` prints.
- Only vendors are listed. Decor from quests, achievements, drops or professions is counted, not shown. Who
  sells a decor comes from its catalog text and from a list in the add-on, made from the data of 12.1.7.
- You own a decor as soon as you have one piece of it, also one the game gave you for a quest or an
  achievement. A vendor's tooltip names what you own from there; a vendor where you own everything has no row.
  A decor item still in your bags counts as missing until you use it, as in the game's own catalog.
- Only vendors of your own faction are listed: the add-on knows nine places where one faction shops alone (the
  two housing zones, Orgrimmar, Stormwind City and a few more) and the vendors elsewhere who serve one faction
  only.
- A click leads you to every vendor of the list, also where you cannot buy anything yet; the list and the chat
  then say what is missing.
- Decor whose price or need the add-on cannot check does not count as buyable. This holds, for example, for
  decor from a garrison building or the in-game shop, for an achievement the add-on cannot find or finds
  several times with only some done, and for the vendors of Timewalking and of neighbourhood Endeavors: an
  add-on cannot see which of these stand there now. Holiday vendors (Feast of Winter Veil, Brewfest, Hallow's
  End) count only while the game's calendar shows their holiday.
- A quest counts only when the character you play has done it. If another of your characters has, the list
  says so, and the decor does not count as buyable: players report vendors that then refuse to sell, although
  the game calls the quest done for the whole account. Some vendors may sell to you all the same.
- The decor's catalog text often leaves out what the vendor asks, and no answer of the game names it to an
  add-on. So the add-on brings a list of it, made from the data of 12.1.7. For decor a later patch brings, it
  knows only the text until a new version: it may then call decor buyable that you cannot buy yet.
- A few texts name a higher price than the vendor asks, for example the Honor at Riica and Joruh; the add-on
  then says you lack it although you could buy.
- Whether a vendor stands there right now (phases, spawns) is known only to the game server.
- The vendors in the class halls count only for a character of that class. Val'zuun in Dalaran does not count
  for a rogue: players report that he is gone for rogues, though a few may still see him.
- A click turns on the game's own navigation; TomTom adds its arrow while you are on the vendor's continent,
  outside instances. Where the game knows no route, its objective tracker says so. A click that sets no
  waypoint, for example because no spot is known, takes the add-on's previous one away.
- The game's own way leads to one vendor of a decor only. For the others, about one vendor in three, the
  add-on brings the spot itself, as of 12.1.7: it goes to TomTom, or without TomTom to a pin on the game's
  map. Where that map takes no pin, the chat gives the spot. A patch that moves such a vendor needs a new
  version.
- To show the way, the add-on tracks one decor of the vendor, as a Shift-click in the Decor Catalog does,
  or uses one you track already. Decor it tracked shows in the game's objective tracker until another click
  of the add-on lets go of it or the decor reaches your House Chest; after `/reload` or logout, until you
  stop tracking it. Decor you tracked yourself stays tracked. For a vendor the game does not lead to, an entry
  of the add-on's own stands below the tracker instead.

Full documentation: [docs/index.md](docs/index.md)

## License

MIT – Copyright (c) 2026 Sorglos Thomas Weirich

## Donate via PayPal

If this project helps you: [Donate via PayPal](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)
