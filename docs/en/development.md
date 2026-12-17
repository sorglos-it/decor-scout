# Development

## Folders

| Path | Content |
| --- | --- |
| `apps/desktop/housing-vendors.toc` | what the game loads, in this order |
| `apps/desktop/VERSION` | the version number, the same as `## Version` in the TOC |
| `apps/desktop/Core.lua` | slash command, when to search |
| `apps/desktop/classes/Locale.lua` | text lookup; English is the fallback |
| `apps/desktop/classes/SourceText.lua` | reads price and needs from the catalog's source text |
| `apps/desktop/classes/Requirements.lua` | currency, item, reputation and achievement checks, list order |
| `apps/desktop/classes/Scanner.lua` | catalog search, vendor lookup, grouping by vendor |
| `apps/desktop/classes/Waypoint.lua` | tracks one decor of the vendor; TomTom waypoint or the game's own navigation |
| `apps/desktop/views/VendorList.lua` | the window, the rows and the tooltip |
| `apps/desktop/lang/` | texts in English, German, French, Italian and Spanish |
| `apps/desktop/tests/` | offline tests; not copied into the game |
| `tools/install.ps1` | copies the add-on into the game |

## Tests

They run without the game, on Lua 5.1 through Python. Once:

```powershell
python -m pip install lupa
```

Then, from the repository folder:

```powershell
python apps\desktop\tests\run.py
```

`run.py` first checks the files:

- every file in the TOC exists and every add-on file is in the TOC,
- no file starts with a byte order mark,
- `## Version` in the TOC equals `VERSION`,
- all five language files have the same keys and the same placeholders (`%d`, `%s`) in the same order,
- every language file except English stays silent in an English client; Spanish also loads for `esMX`,
- every text the code uses exists in English, and every English text is used.

Then it runs every case in `tests/test_*.lua`, each in a fresh Lua state with `wow-stub.lua` (a small stand-in
for the game), the add-on files in TOC order and the test file. Of the window, only what a click does is tested offline.

Each check was made to fail once on purpose: faults were planted in a copy of the code, one at a time,
and the tests caught every one.

## Texts and languages

No text is written into the code. Every text has a key in `lang/enUS.lua` and the same key in the other four
files. Game terms follow Blizzard's own words in each language (for example Decor, Dekoration, Adorno,
Decorazione, Élément de décoration). The tests stop on a missing key or a placeholder mismatch.

## Version number

Four parts, `0.0.1.0`. A new feature counts up the third part. `VERSION` and `## Version` in the TOC must be
equal; the tests check it.

## Decisions

| Decision | Reason |
| --- | --- |
| no vendor database in the add-on | the game knows the vendors, in every language and always current |
| gold is not checked | wish of the user; gold is rarely the limit |
| a need or price that cannot be checked gives no waypoint | the user asked for a check before being sent; when in doubt, the safer side |
| a click checks again | currencies, items and reputation may change after the search |
| searching only while the window is open | no load on the game when nobody looks |
| no live updates while the window is open, no saved window position | not asked for; opening the window or **Search again** shows the current state |
| missing vendor data is retried on a timer (2 seconds, 3 times) | works without knowing which game event reports the data; untested in game |
| TomTom optional, the game's navigation turned on with every click | the game's own navigation works without TomTom and leads across continents, where TomTom's arrow cannot |
| a spot with a waypoint text is not given to TomTom | it is a stop on the way, such as a portal |
| labels are compared with the game's own words, in any letter case | the same in every language; German compounds such as `Weltquest` count too |
| achievements are found by name, in their category first, then in every category | the text gives no achievement number; some texts name the category differently than the achievement list |
| achievement names are compared by letters and digits only | French texts write a dash where the achievement list writes a colon. Lower case alone missed 62 of 242 French names; letters and digits miss 1 to 8 of 254 offers per language |
| an achievement counts for every vendor of its decor | it belongs to the decor; in 10 texts only the first of several vendors names it |
| quest, renown rank and holiday lines and Timewalking vendors give no waypoint | an add-on cannot see a quest by its name, how long "just before" a holiday is, or which Timewalking runs; the safer side. Price: decor whose quest is done, or only another source, gets no waypoint |
| holiday vendors are known by their price and checked against the calendar | only holiday vendors take Enchanted Snowflakes, Brewfest Prize Tokens and Tricky Treats. The holiday is matched by its id and its calendar icons, which its regional copies share. Price: the calendar loads on request, so the first search after login may show them as not checkable |
| Timewalking vendors are known by the Timewarped Badge | only they take it; the add-on has no vendor list of its own |
| a click tracks one decor of the vendor | Blizzard's own map pins, tracker and track button ask for a vendor's spot only for tracked content; not tested whether the game answers for untracked decor |
| the vendor lookup tries two numbers | the game does not document which one it expects; the decor's text decides. Drop the other once `/hv debug` shows the answer in game |

## Debugging in the game

`/hv debug` prints the counters of the last search; see [Troubleshooting](troubleshooting.md).
