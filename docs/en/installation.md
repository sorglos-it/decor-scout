# Installation

## What you need

- World of Warcraft **Retail**, patch 12.0.5 or later (interface numbers 120005 to 120107 are declared).
- Optional: the add-on **TomTom**. With it you get TomTom's arrow to the vendor while you are on its
  continent and outside instances. The game's own navigation leads without it, where it knows a route.

## Install

1. Open the [latest release](https://github.com/sorglos-it/decor-scout/releases/latest) and download the file
   whose name starts with `decor-scout-v`, not **Source code**.
2. Right-click the file, choose **Extract All** and enter the game's folder for add-ons as the destination,
   for example `C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns`. If your game has no
   folder `Interface\AddOns` yet, create it.
3. Check the result: the file `decor-scout.toc` must lie in `...\Interface\AddOns\decor-scout`. If it lies one
   folder deeper, the game does not find the add-on.
4. Start the game. If it is running, quit it and start it again: `/reload` does not find a new add-on.

If the add-on is not active, switch it on in the AddOns list on the character selection screen.

## Update

Delete the folder `decor-scout` in `AddOns` and install the new version as above. If the game is running,
quit it and start it again: `/reload` does not find files a new version adds.

## Remove

Delete the folder `...\Interface\AddOns\decor-scout`; the add-on saves no files elsewhere. Decor it
tracked stays tracked by the game until you stop tracking it: Shift-click it under **Collections** in the
objective tracker.
