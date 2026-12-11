# Housing Vendors

[![Release](https://img.shields.io/github/v/release/sorglos-it/housing-vendors)](https://github.com/sorglos-it/housing-vendors/releases)
[![License](https://img.shields.io/github/license/sorglos-it/housing-vendors)](LICENSE)
[![Donate](https://img.shields.io/badge/Donate-PayPal-blue)](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)

A World of Warcraft add-on for player housing. It lists the vendors that still sell decor you do not own
and sets a TomTom waypoint to the one you click. Before it sends you there, it checks that you have enough
of the special currencies and items the decor costs and the reputation the vendor asks for; gold is not checked.

| Folder | Purpose | Language | Start | Build |
| --- | --- | --- | --- | --- |
| `apps/desktop` | the add-on for the WoW Retail client | Lua 5.1 | `/hv` in game | – |

## Start in 3 steps

1. Copy the add-on into the game (change the path if your game is installed elsewhere):

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\tools\install.ps1 -AddOns "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns"
   ```

2. Start the game. If it is running, quit it and start it again: `/reload` does not find a new add-on.
3. Type `/hv`, hover a vendor to see what it sells, and click it for the waypoint.

## Limits

- Not tested in the game yet; only the offline tests have run.
- Only vendors are listed. Decor from quests, achievements, drops or professions is counted, not shown.
- Decor whose price or reputation need the add-on cannot read does not count: a vendor gets a waypoint
  only for decor there that passes every check.
- TomTom is optional: without it the game's own navigation shows the way.
- To show the way, the add-on tracks one decor of the vendor, as the catalog's track button does. It shows
  in the game's objective tracker until you buy it or click another vendor.

Full documentation: [docs/index.md](docs/index.md)

## License

MIT – Copyright (c) 2026 Sorglos Thomas Weirich

## Donate via PayPal

If this project helps you: [Donate via PayPal](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)
