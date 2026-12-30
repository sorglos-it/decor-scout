# Development

## Folders

| Path | Content |
| --- | --- |
| `apps/desktop/decor-scout.toc` | what the game loads, in this order |
| `apps/desktop/VERSION` | the version number, the same as `## Version` in the TOC |
| `apps/desktop/Core.lua` | slash command, when to search |
| `apps/desktop/classes/Locale.lua` | text lookup; English is the fallback |
| `apps/desktop/classes/SourceText.lua` | reads the vendors, their prices and their needs from the catalog's source text |
| `apps/desktop/classes/VendorNeeds.lua` | what vendors ask for a decor beyond its text; only data, its header explains it |
| `apps/desktop/classes/VendorSpots.lua` | where the vendors stand, and what the texts do not say about them; only data, its header explains it |
| `apps/desktop/classes/Requirements.lua` | currency, item, quest, reputation, achievement and class checks, list order |
| `apps/desktop/classes/Scanner.lua` | catalog search, the vendors of each decor, the places where only one faction shops, grouping by vendor |
| `apps/desktop/classes/Waypoint.lua` | the way to a vendor: tracks one decor and turns the game's own navigation to it, or takes the spot from `VendorSpots.lua`; plus a TomTom waypoint when TomTom is installed |
| `apps/desktop/views/VendorList.lua` | the window, the rows and the tooltip |
| `apps/desktop/views/TrackerEntry.lua` | the entry below the game's objective tracker for a vendor the game does not lead to |
| `apps/desktop/lang/` | texts in English, German, French, Italian and Spanish |
| `apps/desktop/tests/` | offline tests and `mutate.py`, which plants faults; not copied into the game |
| `tools/install.ps1` | copies the add-on into the game |
| `tools/icons/logo.py` | draws `assets/logo.png`, the picture of the project page (needs `python -m pip install pillow`) |
| `docs/curseforge.md` | the text of the project page on CurseForge, in English and German |
| `.github/workflows/release.yml` | uploads a version to CurseForge and GitHub when its tag is pushed |
| `.pkgmeta` | what goes into the ZIP of that upload |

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
- `## Version` in the TOC equals `VERSION` and starts with the newest version of the game under
  `## Interface`,
- all five language files have the same keys and the same placeholders (`%d`, `%s`) in the same order,
- every language file except English stays silent in an English client; Spanish also loads for `esMX`,
- every text the code uses exists in English, and every English text is used; the name of a hidden quest
  (`QUEST_<number>`) is used when `VendorNeeds.lua` holds its number, the name of a vendor no text names
  (`VENDOR_<number>`) when `VendorSpots.lua` does,
- in each client language, the language file's building word turns that language's garrison building line
  into a need that cannot be checked,
- in English, French and Spanish, the faction names the game's texts write with an article the reputation
  list leaves out are found without it,
- the function the TOC names for the add-on button next to the minimap exists,
- the TOC names the add-on in each client language as its window does (`## Title`, `## Title-deDE` and
  so on).

Then it runs every case in `tests/test_*.lua`, each in a fresh Lua state with `wow-stub.lua` (a small stand-in
for the game), the add-on files in TOC order and the test file; a test file that does not even load counts
as one failure and is printed with its error. Lua runs with the C locale, as in the game:
bytes above 127 are no letters, spaces or punctuation (Windows would change them in `lower()` and `%s`). Of
the window, what a click does and what a row's tooltip says are tested offline, not how it looks; of the entry
below the objective tracker, its texts, what it is anchored to, what a click on it does and when it goes, not
how it looks.

Faults were planted in a copy of the code, one at a time, and the tests caught every one. `tests/mutate.py`
holds them. Run it from a local copy of `apps/desktop`:
`python tests/mutate.py <that copy> <empty work folder>`. It first runs the tests on that copy as it is
and stops if they are red; then it plants each fault in a fresh copy under the work folder and runs the tests
there.

## The two data files

`VendorSpots.lua` says where the vendors stand and what the texts leave out, `VendorNeeds.lua` what the
vendors ask. An add-on cannot read either in the game, so scripts outside this repository made both, from:

- the game's own tables of 12.1.7 (build 71401), as wago.tools shows them: the decor and their texts in five
  languages, the vendors the tracking knows and their spots (`CollectableSourceVendor`,
  `CollectableSourceVendorSparse`, turned into map percent with `UiMapAssignment`), and the conditions
  (`PlayerCondition`, `ModifierTree`, the renown and friendship tables),
- Wowhead: the pages of the vendors with their spots, goods, conditions, names and the players' comments, and
  the decor gallery,
- the data of the add-on AllTheThings, to compare and to find conditions the others leave out.

A spot is the game's own where its table has one (180 of 288 spots), else the one of the vendor's page (65) or
of the gallery (12); 31 are set by hand, most of them in places with several floors and for vendors no text
names. Where the game's spot can be compared with the page's, 132 of 134 lie within 1 percent; of the other
two vendors one walks up and down. No vendor was visited for it.

Checked with a stand-in for the game, on the data of 12.1.7, in five languages and for both factions: the
lists are alike but for one vendor in French (see Known gaps in [How it works](how-it-works.md)), nobody in a
place of the other faction is listed, every vendor but one has a way, and 899 decor are blocked for a
character that has done nothing and free for one that has done everything.

Make both files again when a game version brings decor. Until then the add-on reads such decor from its text
alone.

## Texts and languages

No text is written into the code. Every text has a key in `lang/enUS.lua` and the same key in the other four
files. Game terms follow Blizzard's own words in each language (for example Decor, Dekoration, Adorno,
Decorazione, Élément de décoration), and so does the way a text addresses the player: German `Ihr`,
French `vous`, Italian `tu`, Spanish `tú`. The tests stop on a missing key or a placeholder mismatch.

## Version number

Four parts, for example `12.1.7.2`. The first three are the version of the game the add-on is made for, the
newest one under `## Interface` in the TOC. Only the last part counts the versions of the add-on; for a new
version of the game it starts at 0 again. `VERSION` and `## Version` in the TOC must be equal. The tests check
both. Up to 0.1.3.0 the add-on had numbers of its own.

## Release

1. Count up the last part of the version, write it into `CHANGELOG.md` and run the tests.
2. Make the German, Spanish, French and Italian pages of `docs/` from the English ones.
3. Commit and push, then push the tag of the version from the repository folder:

   ```powershell
   git tag "v$(Get-Content apps\desktop\VERSION)"
   git push origin "v$(Get-Content apps\desktop\VERSION)"
   ```

GitHub does the rest, as `.github/workflows/release.yml` says: it runs the tests, stops if the tag does not
name the version in `VERSION`, packs the ZIP with
[BigWigs' packager](https://github.com/BigWigsMods/packager), uploads it to CurseForge and makes the GitHub
release with the same ZIP. CurseForge checks every file before players get it.

| Part of the upload | Comes from |
| --- | --- |
| the ZIP: the folder `decor-scout` with the add-on and the licence | `.pkgmeta` |
| what is new | `CHANGELOG.md` |
| game versions | `## Interface` in the TOC |
| TomTom as an optional dependency | `.pkgmeta` |

To try it without uploading anything, choose **Actions**, **Release**, **Run workflow** on GitHub.

The upload needs an environment `curseforge` in the settings of the repository on GitHub, with two secrets:
`CF_API_TOKEN`, an [API token](https://authors.curseforge.com/#/settings/api-tokens) of the project's owner on
CurseForge, and `CF_PROJECT_ID`, the number of the project there.

What the project page holds, filled in by hand:

| Field | Value |
| --- | --- |
| Name | Decor Scout |
| Summary | Shows which vendors still have housing decor for you, what you need before they sell it, and how to get there. |
| Description | all of `docs/curseforge.md`, as Markdown |
| Class | Addons |
| Main category, further category | Housing, Map & Minimap |
| Licence | MIT |
| Logo | `assets/logo.png` |

## Decisions

| Decision | Reason |
| --- | --- |
| who sells a decor is read from its text in the game; the add-on's own lists hold only what the game does not say | the texts are there in every language and always current |
| what a vendor asks beyond the decor's text comes from `VendorNeeds.lua` | reported by a player: the list sent players to Trader Caerel for an emblem he sells only after a quest, and to Caydori Brightstar, whom only monks reach; neither text says so, and no answer of the game names a vendor's condition. What the decor's text names itself and the add-on can compare is left out. Drawback: decor a later patch brings is read from its text alone until the file is made again |
| a quest counts only when this character has done it | of the 172 quest conditions the game's tables hold for decor, 147 are marked as valid for the whole account, and `IsQuestFlaggedCompletedOnAccount` then says yes. Yet players report from December 2025 to May 2026 that vendors refuse, and game masters call it a bug; others could buy. Being sent in vain is what the user complained about, so the reason names the other character instead. Drawback: where the vendor would sell, the add-on says no. One quest counts for the account (`account` in `VendorNeeds.lua`): it opens the vendor's place, whichever character did it |
| a vendor hidden from a class blocks for that class | Val'zuun is gone for rogues, as players report from December 2025 to December 2026; one of them still sees him with one rogue out of several. `notclass` in `VendorNeeds.lua` |
| the list is shown once more 2 seconds after a search | the game sends the name of a quest only after it is asked for; until then the reason shows the quest's number |
| vendors who serve only the other faction are left out: nine places by their area id in `Scanner.lua`, single vendors elsewhere by `side` in `VendorSpots.lua`; decor only they sell counts as elsewhere | reported by a player: the list mixed the vendors of Razorwind Shores and Founder's Point. The game cannot decide there: its table marks nearly all vendors of both zones for both factions. The names of the places come from the game (`C_Map.GetAreaInfo`). `C_Housing.DoesFactionMatchNeighborhood` does not help: it asks for a neighbourhood, not for a vendor or a zone |
| a decor stands at every vendor its text names; the game's tracking counts only where the text names nobody | reported by a player: vendors were missing. The list took the one vendor the tracking names for a decor, and it names none for 227 decor whose text names one. On the data of 12.1.7 a character without any decor now sees 242 vendors instead of 170 as Horde and 250 instead of 182 as Alliance. The tracking also names visitors and test vendors, such as T.J. Jinglepocket in Gates of Ironforge, and for one decor a child who sells nothing. It is asked for every decor all the same: the click needs to know where the game leads |
| decor the player owns stays at its vendors by name, and the status line counts the vendors where nothing is missing | reported by a player: a decor Collector Xorik sells was missing from the list. Most likely the player owned it: the game gives it for a quest, also for one of long ago. In 12.1.7 that holds for 262 decor, and vendors sell 260 of them; the list left them out without a word. For the names the search asks for the whole catalog, no longer only for what the game's filter calls not collected. Vendors where nothing is missing get no rows, as the list is for shopping |
| the way to a vendor the game does not lead to comes from `VendorSpots.lua`, without tracking | tracking a decor leads to the one vendor the game names for it. A line of the file holds decor, not names: `decor, n` is the n-th vendor the text of that decor names, which holds in every language. Drawback: a patch that moves such a vendor or brings a new one needs a new file |
| such a vendor gets an entry of the add-on's own below the game's objective tracker | reported by a player: such a click put nothing under the quests any more. Tracking a decor of the vendor is no way out: on the data of 12.1.7 the tracker would name another vendor, another place or none for 26 vendors as Horde and 35 as Alliance, and it knows no decor at all of 56 and 55. The entry is no module of the tracker: the game updates its modules in one run with the quests, and code of an add-on in that run can block the buttons for quest items in combat. So it only follows the tracker, by its background and by hooks on `OnShow`, `OnHide`, `SetCollapsed` and `UpdateSystem`. While the tracker is empty, the entry takes the anchor of the game's column on the right instead: the game places the tracker only when it fills, and an empty column has no width to hang anything on. Drawback: below a tracker that fills the screen's height it is out of sight |
| a click on that entry is a click on its vendor in the window | reported by a player: the entry could not be clicked. In the game's own list the name opens the map and the pin beside it leads; here both lead, as a second meaning would have to be explained |
| without TomTom such a spot becomes a pin on the game's map; the chat gives it only where the map takes no pin | the game's own navigation leads to its pin. Drawback: the game holds one pin, so the add-on's replaces the player's; that the game leads there is untested |
| vendors no text names have their names in the language files (`VENDOR_<number>`) | no answer of the game gives an add-on the name of a creature it has not met |
| the add-on is called Decor Scout and opens with `/decorscout`; its folder and this repository are `decor-scout` | CurseForge already has a Housing Vendor, which opens with `/hv`, and a Decor Vendor, which the name before this one, Missing Decor Vendors, held whole. CurseForge wants names that stand apart, and with two add-ons on one command the game picks either. The name is the same in every language, in the window as on the project page; up to 0.1.2.1 the other four had titles of their own. `/hv`, the first command, still works, but any other add-on that has it gets it: `Core.lua` sets it in the game's `hash_SlashCmdList`, where the others overwrite it. The folder follows the name, because the game's error messages show the folder; up to 0.1.2.0 it was `housing-vendors` |
| gold is not checked | wish of the user; gold is rarely the limit |
| a need or price that cannot be checked counts as missing | when in doubt, the safer side: the list says no, and the player can still go and look |
| a click leads to every vendor of the list, also where nothing can be bought; the chat then names the first reason | wish of the user, who also did not want a sentence that says so; the row and the tooltip name what is missing before the click |
| a click checks again | currencies, items, reputation, achievements and holidays may change after the search |
| searching only while the window is open | no load on the game when nobody looks |
| no live updates while the window is open, no saved window position | not asked for; opening the window or **Search again** shows the current state |
| missing vendor data is retried on a timer (2 seconds, 3 times) | works without knowing which game event reports the data; untested in game |
| TomTom optional, the game's navigation turned on with every click on a vendor the game leads to | the game's own navigation works without TomTom and leads across continents, where TomTom's arrow cannot |
| a spot with a waypoint text is not given to TomTom | it is a stop on the way, such as a portal |
| labels are compared with the game's own words, in any letter case | the same in every language; German compounds such as `Weltquest` count too |
| achievements are found by name in the category the text names, then in a category whose title holds its words or whose words it holds; a category the window lists without such an achievement blocks, one it does not list lets every achievement of that name count | the text gives no achievement number. The window leaves out the other faction's achievements and hidden ones, so a namesake in another category must not decide: Spanish `¡A la mar!` stands in Battle for Azeroth for one faction and in the garrison for the other. Some texts write a category their own way (`The War Within` for `War Within`, `Dungeons von Legion`); whole words, so that German `Berufe` does not hold `Ruf`. Checked against the 12.1.7 data in five languages, for both factions: no wrong match among needs whose achievement the data names once in its category. Five needs at Horde vendors in Zuldazar name an achievement the Alliance has under the same name in the same category, which the add-on could not tell apart; an Alliance character does not get these vendors listed |
| achievement names are compared by letters and digits only | French texts write a dash where the achievement list writes a colon. Lower case alone missed 62 of 242 French names; letters and digits miss 1 to 8 of 254 offers per language |
| achievements are read from the rows the achievement window shows, plus every step of each series | the window shows a series as one row, any step of it can be a need, and the index past those rows is not documented |
| among the achievements the category leaves, one written exactly so comes first; letters and digits only when none is | Italian has two achievements whose names differ only in letter case |
| the achievements are read again after you earn one they do not hold, and once when the account's achievement list arrives | a click right after earning a hidden one must see it. Reading them costs one long frame (80 to 130 ms of Lua on the 12.1.7 data, measured offline), so an achievement they hold already leaves them be. The list may arrive after the first check |
| faction names are compared without letter case and no-break spaces; a name the list does not know is tried once more without a leading article from the language files; a name the reputation list holds twice must give the same answer for both | French texts write some names in lower case (`concordat de Valdrakken`); German texts write a no-break space where the list writes a space (`Schwarzmeer AG`), and the French list writes some names with one. Some texts put an article before a name the list writes without one (`The Golden Lotus`, `Les Souffrenuit`, `Los Defensores del Honor`): 15 offers in 12.1.7. `Bilgewater Cartel` stands twice in the list |
| a click that sets no waypoint, as no spot is known, takes the add-on's last one away | no arrow may lead to another vendor than the one clicked last |
| the add-on ends the game's navigation it turned on, also when it led to decor you track; it remembers what it turned on at the last click, not who turned it on last | a click may lead to decor you track already; its arrow must still end with the next click that leads elsewhere. Telling who turned it on last would need the game's guidance events, untested in game, and a mistake there would leave the add-on's arrow on. Drawback: tracking or navigation the add-on turned on, which you turn off and on again, ends with its next click that leads to other decor or sets no waypoint |
| a garrison building line blocks; its word is in the language files | the vendor stands only in that building, and the add-on does not look into the garrison; no string of the game is the label's word in every language |
| with a holiday price, the text's holiday line is left to the calendar | Brewfest texts say `Can only be acquired during Brewfest`, just what the calendar checks; the line alone would block the decor all year |
| an achievement counts for every vendor of its decor | it belongs to the decor; in 10 texts only the first of several vendors names it |
| quest and renown rank lines count only for decor `VendorNeeds.lua` does not hold, and then block | an add-on cannot see a quest by its name. Where the vendor's condition is known, the line adds nothing: for 99 decor it names a treasure hunt the vendors do not ask for. Drawback: decor of a later patch with such a line does not count as buyable, also when the quest is only another source |
| an entry of `VendorNeeds.lua` holds for every vendor of its decor but those whose line in `VendorSpots.lua` has it as `free` | three decor are known whose vendors ask for different things; a vendor's name in every entry is not worth that |
| holiday and shop lines, Timewalking vendors and Endeavor traders block | an add-on cannot see how long "just before" a holiday is, what you bought in the shop, or which Timewalking or Endeavor runs; the safer side |
| holiday vendors are known by their price and checked against the calendar | only holiday vendors take Enchanted Snowflakes, Brewfest Prize Tokens and Tricky Treats. The holiday is matched by its id and its calendar icons, which its regional copies share. Drawback: the calendar loads on request, so the first search after login may show them as not checkable |
| Timewalking vendors are known by the Timewarped Badge, Endeavor traders by the Community Coupon | only they take it |
| a click tracks one decor of the vendor, one the player tracks already first | Blizzard's own map pins and objective tracker ask for a vendor's spot only for tracked content; not tested whether the game answers for untracked decor. A decor tracked already takes no new slot of the 15 the game allows |
| the chat says the game leads "if it knows the way" | the add-on does not ask the game whether it knows a route: `C_ContentTracking.IsNavigable` is untested in game. Where it knows none, the game's objective tracker says so |
| an answer of the tracking without a zone counts only when the text holds the vendor's name | in 12.1.7 the data lists five vendors of no zone for 83 decor, a test vendor (`Decor Z. Tauren`) as the only one for 19 of them; listed, they would lead where nobody stands |
| a search reads 100 catalog entries per frame; the achievement list is read in one frame | measured offline on the 12.1.7 data, the stand-in for the game included: 15 to 24 ms per frame for about 30 frames, and once a session about 20 ms more for the list of vendors and 80 to 130 ms for the achievement list. Spreading the list over frames would need a second walk beside the catalog's; one known long frame is the smaller risk |
| the vendor lookup tries two numbers; when the decor's text names neither vendor, only the answer to the tracking's number counts | the game does not document which one it expects; the decor's text decides. The decor's own number may belong to another collectable, whose vendor the list would show. Drop the other once `/decorscout debug` shows the answer in game |

## Try it in the game

Run this in PowerShell from the repository folder. Change the path if your game is installed elsewhere.

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\install.ps1 -AddOns "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns"
```

The script copies `apps\desktop` to `...\Interface\AddOns\decor-scout`, without the `tests` folder and the
`VERSION` file, and removes files from that folder that no longer belong to the add-on. Nothing else in
`AddOns` is touched. It stops with a message if the `AddOns` folder does not exist. For changed files
`/reload` is enough; a new file or a changed TOC needs a restart of the game.

`/decorscout debug` prints the counters of the last search; see [Troubleshooting](troubleshooting.md).
