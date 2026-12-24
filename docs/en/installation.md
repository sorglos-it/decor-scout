# Installation

## What you need

- World of Warcraft **Retail**, patch 12.0.5 or later (interface numbers 120005 to 120107 are declared).
- Optional: the add-on **TomTom**. With it you also get TomTom's arrow to the vendor while you are on
  its continent and outside instances; the game's own navigation leads to most vendors either way, where it
  knows a route.

## Install with the script

Download the repository (**Code**, **Download ZIP**) and unpack it, or clone it. Run this in PowerShell
from the folder that holds `tools` and `apps`; after Windows' **Extract All** that is the inner
`housing-vendors-main`. Change the path if your game is installed elsewhere.

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\install.ps1 -AddOns "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns"
```

The script copies `apps\desktop` to `...\Interface\AddOns\housing-vendors`. The `tests` folder and the
`VERSION` file stay behind; the game does not need them. It stops with a message if the AddOns folder does
not exist: check the path. If it is right and your game has no `Interface\AddOns` folder yet, create that
folder and run the script again.

Then start the game. If it is running, quit it and start it again: `/reload` does not find a new add-on.
If the add-on is not active, switch it on in the AddOns list on the character selection screen.

## Install by hand

1. Copy the folder `apps\desktop` into `...\World of Warcraft\_retail_\Interface\AddOns\`.
2. Rename the copy to `housing-vendors`. The folder name must match the file `housing-vendors.toc`,
   otherwise the game does not list the add-on.
3. Delete `tests` and `VERSION` in the copy: the game does not need them, and the script does not remove
   them later.

## Update

Run the script again. It replaces the files in `AddOns\housing-vendors` and removes files that no longer
belong to the add-on, except a `tests` folder or `VERSION` file left from an install by hand: delete those
yourself. Nothing else in the AddOns folder is touched. Then type `/reload` in the game;
if the change does not show, quit the game and start it again.

## Remove

Delete the folder `...\Interface\AddOns\housing-vendors`; the add-on saves no files elsewhere. Decor it
tracked stays tracked by the game until you stop tracking it: Shift-click it under **Collections** in the
objective tracker.
