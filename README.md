# Housing Vendors

[![Release](https://img.shields.io/github/v/release/sorglos-it/housing-vendors)](https://github.com/sorglos-it/housing-vendors/releases)
[![License](https://img.shields.io/github/license/sorglos-it/housing-vendors)](LICENSE)
[![Donate](https://img.shields.io/badge/Donate-PayPal-blue)](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)

A World of Warcraft add-on for player housing. It lists the vendors that still sell decor you do not own
and shows you the way to the one you click: the game's own navigation, and with TomTom also its arrow
while you are on the vendor's continent.
Before it sends you there, it checks what the decor's catalog text names: that you have enough
of the special currencies and items the decor costs, the reputation the vendor asks for and the achievements
the decor needs; gold is not checked.

| Folder | Purpose | Language | Start | Build |
| --- | --- | --- | --- | --- |
| `apps/desktop` | the add-on for the WoW Retail client | Lua 5.1 | `/hv` in game | – |

## Start in 3 steps

1. Download the repository (**Code**, **Download ZIP**) and unpack it, or clone it. Open PowerShell in the
   folder that holds `tools` and `apps` (after Windows' **Extract All**, the inner `housing-vendors-main`)
   and copy the add-on into the game (change the path if your game is installed elsewhere):

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\tools\install.ps1 -AddOns "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns"
   ```

2. Start the game. If it is running, quit it and start it again: `/reload` does not find a new add-on.
3. Type `/hv`, hover a vendor to see what it sells, and click it for the waypoint.

## Limits

- In the game, only the list has been seen at work so far; that the waypoints lead to the vendor is not
  confirmed there yet. Please report what you see as an
  [issue](https://github.com/sorglos-it/housing-vendors/issues), with the lines `/hv debug` prints.
- Only vendors are listed. Decor from quests, achievements, drops or professions is counted, not shown.
  So is decor the game's collection tracking does not know, even when a vendor sells it: about 230 decor
  in 12.1.7, for example the books of Auditor Balwurz in Dornogal. So is decor the tracking points to a
  vendor without a place: up to 49 in 12.1.7, for example the decor Mumples sells in Revendreth.
- A decor item still in your bags counts as missing until you use it, as in the game's own catalog.
- In ten places where only one faction shops (the two housing zones, Orgrimmar, Stormwind City and a few
  more) the add-on lists only vendors of your faction. Elsewhere it cannot see which faction a vendor serves
  and relies on the game to name one of yours. Decor that only the other faction's vendors sell counts as
  elsewhere or still loading.
- Decor whose price or need the add-on cannot check does not count: a vendor gets a waypoint only for
  decor there that passes every check. This holds, for example, for decor that needs a quest, a renown rank
  on a line of its own or a garrison building, for an achievement the add-on cannot find or finds several
  times with only some done, and for Timewalking vendors: an add-on cannot see quests by name or which
  Timewalking runs. Holiday vendors (Feast of Winter Veil, Brewfest, Hallow's End) count only while the
  game's calendar shows their holiday.
- The add-on knows only what the decor's catalog text names. Some vendors ask for more, for example an
  achievement the text leaves out; the add-on may then send you to a vendor where you cannot buy yet. A few
  texts name a higher price than the vendor asks, for example the Honor at Riica and Joruh; the add-on then
  says you lack it although you could buy.
- Whether a vendor stands there right now (phases, spawns) is known only to the game server.
- Some vendors stand in a class hall that only one class can enter; the add-on does not know which.
- A click on a vendor you can buy from turns on the game's own navigation; TomTom adds its arrow while you
  are on the vendor's continent, outside instances. Where the game knows no route, its objective tracker
  says so. A click that sets no waypoint takes the add-on's previous one away.
- For some vendors, mostly in the housing zones, the game would lead to the other faction's vendor instead.
  There only TomTom leads to yours; without TomTom the chat gives the spot on the zone's map. The add-on
  brings these spots itself, as of 12.1.7; a patch that moves such a vendor needs a new version.
- To show the way, the add-on tracks one decor of the vendor, as a Shift-click in the Decor Catalog does,
  or uses one you track already. Decor it tracked shows in the game's objective tracker until another click
  of the add-on lets go of it or the decor reaches your House Chest; after `/reload` or logout, until you
  stop tracking it. Decor you tracked yourself stays tracked.

Full documentation: [docs/index.md](docs/index.md)

## License

MIT – Copyright (c) 2026 Sorglos Thomas Weirich

## Donate via PayPal

If this project helps you: [Donate via PayPal](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)
