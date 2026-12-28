-- ============================================================
-- housing-vendors / classes/VendorNeeds.lua
-- What a vendor asks for a decor and the decor's catalog text does not
-- say, or says in a way that cannot be checked. Only data, as the game's
-- own tables and the vendors' wares had it in 12.1.7: an add-on can read
-- neither. Requirements.VendorNeed checks one need.
--
-- [decor] = { need, ... }, a need = { kind, ... }:
--   "quest", id, ...           one of these quests; of two the second is the Horde's;
--                              account = true: it opens the vendor's place, whichever character did it
--   "achievement", id          earned by the account, or by this character if it is no account achievement
--   "renown", faction, level
--   "rank", faction, rank, the Horde's faction if it is another one
--   "standing", faction, 5 (friendly) to 8 (exalted)
--   "class", id                the class that can reach the vendor; stands before every other need
--   "notclass", id             the class the vendor hides from
--   "race", id, ...            the races that can reach the vendor or may buy;
--                              exalted = { faction, the Horde's }: exalted with it does as well
--   "building", id             the garrison building the vendor stands in
--   "event"                    the vendor is there during an event only
--   "owner"                    the vendor sells further copies to those who own one
--   "other"                    something an add-on cannot check
-- A hidden quest has no name in the game; the lang files name it (QUEST_<id>).
--
-- With an entry the quest and renown lines of the decor's text no longer count: an empty one means
-- that the text names a quest and the vendor sells without it.
-- shortcut: decor newer than 12.1.7 is read from its text alone, fill this list again when a new
-- game version brings decor (docs/en/development.md says from what).
-- An entry speaks for every vendor of its decor but the one whose line in VendorSpots.lua has it as free.
-- ============================================================
local _, ns = ...

-- One achievement per faction that a vendor takes in place of any standing: one of the account's
-- characters was exalted with it.
ns.ExaltedAchievements = {
    [47]   = 948,   -- Ironforge: Ambassador of the Alliance
    [72]   = 948,   -- Stormwind: Ambassador of the Alliance
    [1134] = 948,   -- Gilneas: Ambassador of the Alliance
    [1174] = 4885,  -- Wildhammer Clan: Wildhammer Clan
    [1269] = 6546,  -- Golden Lotus: The Golden Lotus
    [1515] = 9469,  -- Arakkoa Outcasts: Arakkoa Outcasts
    [1731] = 9470,  -- Council of Exarchs: Council of Exarchs
    [1828] = 12292, -- Highmountain Tribe: Highmountain Tribe
    [1859] = 10778, -- The Nightfallen: The Nightfallen
    [1883] = 42619, -- Dreamweavers: Dreamweavers
    [2158] = 12949, -- Voldunai: The Voldunai
    [2165] = 12081, -- Army of the Light: Officer of the Light
    [2407] = 14335, -- The Ascended: The Ascended
    [2410] = 14336, -- The Undying Army: Undying Army
    [2413] = 14338, -- Court of Harvesters: Court of Harvesters
    [2465] = 14337, -- The Wild Hunt: The Wild Hunt
    [2673] = 41351, -- Bilgewater Cartel: Cartels Bestie
    [2675] = 41351, -- Blackwater Cartel: Cartels Bestie
    [2677] = 41351, -- Steamwheedle Cartel: Cartels Bestie
}

ns.VendorNeeds = {
    [676] = { { "achievement", 10698 } },                   -- Deluxe Val'sharah Bed: That's Val'sharah Folks!
    [750] = { { "class", 8 } },                             -- Tirisgarde Book Tempest: Mage
    [751] = { { "building", 34 } },                         -- Wooden Mug: Lunarfall Inn or Frostwall Tavern
    [756] = { { "other" } },                                -- Venthyr Tome of Unforgiven Sins: Venthyr, Renown 65
    [760] = { { "renown", 2590, 15 } },                     -- Literature of Dornogal: Council of Dornogal
    [761] = { { "renown", 2590, 15 } },                     -- Literature of Taelloch: Council of Dornogal
    [762] = { { "renown", 2590, 15 } },                     -- Literature of Gundargaz: Council of Dornogal
    [763] = { { "renown", 2688, 8 } },                      -- Collection of Arathi Scripture: Flame's Radiance
    [825] = { { "quest", 86408 } },                         -- Cozy Four-Pipe Bed: My Hole in the Wall
    [827] = { { "quest", 85780 } },                         -- Rocket-Unpowered Rocket: Right Where We Want Him
    [828] = { { "renown", 2685, 12 } },                     -- Well-Lit Incontinental Loveseat: Gallagio Loyalty Rewards Club
    [857] = { { "race", 22 } },                             -- Gilnean Celebration Keg: Worgen
    [858] = { { "quest", 24675 } },                         -- Worgen's Chicken Coop: Last Meal
    [859] = { { "achievement", 19719 } },                   -- Gilnean Bench: Reclamation of Gilneas
    [860] = { { "achievement", 19719 } },                   -- Gilnean Wooden Bed: Reclamation of Gilneas
    [862] = { { "quest", 51986 } },                         -- Forsaken Studded Table: Return to Zuldazar
    [863] = { { "quest", 51984 } },                         -- Tirisfal Wooden Chair: Return to Zuldazar
    [864] = { { "quest", 51601 } },                         -- Forsaken Spiked Chair: The Bridgeport Ride
    [865] = { { "quest", 46931 } },                         -- Forsaken Round Rug: Speaker of the Horde
    [923] = { { "quest", 27098 } },                         -- Lordaeron Fence: Lordaeron
    [924] = { { "quest", 27098 } },                         -- Lordaeron Fencepost: Lordaeron
    [928] = { { "quest", 35396 } },                         -- Hanging Draenethyst Light: The Dark Heart of Oshu'gun
    [930] = { { "quest", 47691 } },                         -- Draenic Bookcase: A Non-Prophet Organization
    [931] = { { "building", 111 } },                        -- Draenic Storage Chest: Trading Post
    [934] = { { "quest", 52122 } },                         -- Lordaeron Lantern: To Be Forsaken
    [935] = { { "quest", 51985 } },                         -- Forsaken Long Table: Return to Zuldazar
    [936] = { { "quest", 52978 } },                         -- Lordaeron Hanging Lantern: With Prince in Tow
    [947] = { { "quest", 38882 } },                         -- Dark Ship's Lantern: A New Life for Undeath
    [1080] = { { "quest", 88999 } },                        -- Replica Sky's Hope: Sky's Hope
    [1118] = { { "achievement", 12515 } },                  -- Dark Iron Expedition Tent: Allied Races: Dark Iron Dwarf
    [1120] = { { "race", 34 } },                            -- Replica Dark Iron Mole Machine: Dark Iron Dwarf
    [1136] = { { "renown", 2808, 5 } },                     -- Bound Silvermoon Drapes: Preyhunter's Journey
    [1140] = { { "quest", 98388 } },                        -- Unearthed Amani Sarcophagus Lid: Into the Vaults of Atal'Utek
    [1147] = { { "quest", 86867 } },                        -- Rutaani Sporepod: Into the Lightbloom
    [1148] = { { "quest", 86660 } },                        -- Ritual-Cursed Sarcophagus: Rescue from the Shadows
    [1150] = { { "quest", 98388 } },                        -- Unearthed Amani Sarcophagus Base: Into the Vaults of Atal'Utek
    [1159] = { { "quest", 90493 } },                        -- Sin'dorei Honor Stone: The Heart of Tranquillien
    [1160] = { { "quest", 90493 } },                        -- Diamond Honor Stone: The Heart of Tranquillien
    [1170] = { { "quest", 47188 } },                        -- Zandalari Rickshaw: The Aid of the Loa
    [1173] = { { "quest", 93456 } },                        -- Gemmed Eversong Lantern: hidden, Triple-Locked Safebox
    [1179] = { { "quest", 50808 } },                        -- Bwonsamdi's Golden Gong: Halting the Empire's Fall
    [1192] = { { "quest", 47250 } },                        -- Zuldazar Stool: We'll Meet Again
    [1193] = { { "quest", 47432, 48897 } },                 -- Tired Troll's Bench: The Bargain is Struck
    [1195] = { { "quest", 94781 } },                        -- Silvermoon Library Bookcase: hidden, Incomplete Book of Sonnets
    [1196] = { { "quest", 47741 } },                        -- Idol of Rezan, Loa of Kings: To Sacrifice a Loa
    [1198] = { { "renown", 2710, 7 } },                     -- Long Silvermoon Table: Silvermoon Court
    [1205] = { { "quest", 50963 } },                        -- Golden Zandalari Bed: Of Dark Deeds and Dark Days
    [1235] = { { "quest", 42590 } },                        -- Whitewash River Basket: Moozy's Reunion
    [1251] = { { "quest", 42622 } },                        -- Large Highmountain Drum: Ceremonial Drums
    [1257] = { { "renown", 2653, 10 } },                    -- Undermine Round Table: The Cartels of Undermine
    [1258] = { { "renown", 2653, 10 } },                    -- Undermine Rectangular Table: The Cartels of Undermine
    [1262] = { { "renown", 2653, 5 } },                     -- Undermine Fencepost: The Cartels of Undermine
    [1263] = { { "renown", 2653, 5 } },                     -- Undermine Fence: The Cartels of Undermine
    [1266] = { { "quest", 85711 } },                        -- Undermine Market Stall: Unsolicited Feedback
    [1267] = { { "quest", 87297 } },                        -- Cartel Head's Schmancy Desk: Cashing the Check
    [1274] = { { "quest", 87008 } },                        -- "Elegant" Lawn Flamingo: Ad-Hoc Wedding Planner
    [1276] = { { "quest", 83176 } },                        -- Reinforced Goblin Umbrella: Just a Hunch
    [1277] = { { "quest", 83542 } },                        -- Rusty Patchwork Tub: Quick Gills for Gold Now
    [1281] = { { "quest", 26397 } },                        -- Tauren Bluff Rug: Walk With The Earth Mother
    [1287] = { { "quest", 39579 } },                        -- Warbrave's Brazier: The Backdoor
    [1291] = { { "quest", 39780 } },                        -- Tauren Vertical Windmill: The Underking
    [1294] = { { "quest", 39614 } },                        -- Riverbend Netting: Fish Out of Water
    [1309] = { { "quest", 39496 } },                        -- Dried Whitewash Corn: The Flow of the River
    [1310] = { { "quest", 47874 } },                        -- Akunda the Tapestry: Clearing the Fog
    [1315] = { { "quest", 28035 } },                        -- Shadowforge Wooden Box: The Mountain-Lord's Support
    [1317] = { { "building", 111 } },                       -- Draenor Cookpot: Trading Post
    [1318] = { { "quest", 33527 } },                        -- Frostwolf Bookcase: Last Steps
    [1322] = { { "building", 111 } },                       -- Blackrock Strongbox: Trading Post
    [1326] = { { "building", 26 } },                        -- Orc-Forged Weaponry: Barracks
    [1352] = { { "building", 26 } },                        -- Warsong Footrest: Barracks
    [1353] = { { "quest", 34378 } },                        -- Frostwolf Round Table: Establish Your Garrison
    [1354] = { { "building", 111 }, { "quest", 37062 } },   -- Orcish Communal Stove: Trading Post, Tricks of the Trade
    [1355] = { { "building", 111 }, { "quest", 37062 } },   -- Frostwolf Axe-Dart Board: Trading Post, Tricks of the Trade
    [1407] = { { "quest", 36614 } },                        -- Orcish Warlord's Planning Table: My Very Own Fortress
    [1408] = { { "quest", 35154 } },                        -- Warsong Workbench: Things Are Not Goren Our Way
    [1412] = { { "quest", 33470 } },                        -- Youngling's Courser Toys: Pool of Visions
    [1413] = { { "building", 111 }, { "quest", 37062 } },   -- Orcish Lumberjack's Stool: Trading Post, Tricks of the Trade
    [1414] = { { "building", 111 }, { "quest", 37062 } },   -- Frostwolf Banded Stool: Trading Post, Tricks of the Trade
    [1428] = { { "quest", 95571 } },                        -- Forgotten Amani Urn: hidden, Forgotten Treasure
    [1442] = { { "quest", 86650 } },                        -- Silvermoon Sundial: Fractured
    [1443] = { { "quest", 36567 } },                        -- Orcish Scribe's Drafting Table: Bigger is Better
    [1481] = { { "quest", 26187, 25720 } },                 -- Surwich Peddler's Wagon: The Downfall of Marl Wormthorn
    [1489] = { { "quest", 90907 } },                        -- Majestic Lightwood Table: The First to Know
    [1692] = { { "quest", 42751 } },                        -- Val'sharah Bookcase: Moon Reaver
    [1693] = { { "quest", 92577 } },                        -- Small Val'sharah Bookcase: Dreamy Inspiration
    [1697] = { { "quest", 48554 } },                        -- Zocalo Drinks: The Source of the Problem
    [1726] = { { "quest", 86973 } },                        -- Sturdy Haranir Handcart: Halting Harm in Har'mara
    [1740] = { { "class", 3 } },                            -- Trueshot Lodge Fireplace: Hunter
    [1741] = { { "class", 11 } },                           -- Runed Dreamweaver Moonstone: Druid
    [1747] = { { "quest", 44955 } },                        -- Elaborate Suramar Window: Visitor in Shal'Aran
    [1750] = { { "renown", 2590, 9 } },                     -- Ornate Ochre Window: Council of Dornogal
    [1795] = { { "achievement", 19719 } },                  -- Arched Rose Trellis: Reclamation of Gilneas
    [1801] = { { "quest", 39117 } },                        -- Bradensbrook Smoke Lantern: Shriek No More
    [1802] = { { "quest", 46107 } },                        -- Bradensbrook Thorned Well: Source of the Corruption
    [1826] = { { "achievement", 19719 } },                  -- Gilnean Stocks: Reclamation of Gilneas
    [1829] = { { "quest", 14402 } },                        -- Little Wolf's Loo: Ready to Go
    [1833] = { { "quest", 26760 } },                        -- Waning Wood Fence: Cry For The Moon
    [1834] = { { "quest", 76283, account = true } },        -- Bel'ameth Bench: Andu-falah-dor
    [1861] = { { "quest", 92577 } },                        -- Filigree Moon Lamp: Dreamy Inspiration
    [1882] = { { "quest", 40573 } },                        -- Kaldorei Stone Fence: The Nightmare Lord
    [1883] = { { "quest", 40573 } },                        -- Kaldorei Stone Fencepost: The Nightmare Lord
    [1884] = { { "quest", 38663 } },                        -- Kaldorei Cushioned Seat: The Die is Cast
    [1885] = { { "quest", 40321 } },                        -- Elven Round Table: Feathersong's Redemption
    [1886] = { { "quest", 38147 } },                        -- Kaldorei Wall Shelf: Entangled Dreams
    [1888] = { { "quest", 76283, account = true } },        -- Bel'ameth Barrel: Andu-falah-dor
    [1889] = { { "quest", 40890 } },                        -- Crescent Moon Lamppost: The Tears of Elune
    [1896] = { { "renown", 2710, 18 } },                    -- Silvermoon Sanctum Focus: Silvermoon Court
    [1900] = { { "quest", 50783 } },                        -- Sagehold Window: The Abyssal Council
    [1901] = { { "renown", 2710, 15 } },                    -- Floating Azure Lantern: Silvermoon Court
    [1908] = { { "quest", 86741 } },                        -- Ornate Silvermoon Candelabra: Lightbloom Looming
    [1987] = { { "quest", 76283, account = true } },        -- Bel'ameth Wooden Table: Andu-falah-dor
    [1989] = { { "quest", 76283, account = true } },        -- Bel'ameth Crafter's Tent: Andu-falah-dor
    [1990] = { { "quest", 76283, account = true } },        -- Small Bel'ameth Tent: Andu-falah-dor
    [2086] = { { "class", 11 } },                           -- Sprouting Lamppost: Druid
    [2219] = { { "renown", 2704, 3 } },                     -- Hollowed Harandar Gourds: Hara'ti
    [2224] = { { "quest", 86857 } },                        -- Stoppered Spring Water Gourd: Descent into the Rift
    [2225] = { { "renown", 2704, 3 } },                     -- Haranir Herb Rack: Hara'ti
    [2226] = { { "quest", 28064 } },                        -- Shadowforge Grinding Wheel: Welcome to the Brotherhood
    [2232] = { { "quest", 86911 } },                        -- Ruddy Haranir Pigment Bowl: Echoes and Memories
    [2233] = { { "quest", 92431 } },                        -- Waterlogged Haranir Pigment Bowl: hidden, Reliquary's Lost Paint Supplies
    [2239] = { { "quest", 26868 } },                        -- Thelsamar Hanging Lantern: Axis of Awful
    [2244] = { { "quest", 28244 } },                        -- Dilapidated Wildhammer Well: Eye Spy
    [2245] = { { "quest", 28655 } },                        -- Overgrown Wildhammer Fountain: Wild, Wild, Wildhammer Wedding
    [2299] = { { "quest", 88942 } },                        -- Grand Aethercharged Crystal: The Elves Are Going to War
    [2330] = { { "quest", 92580 } },                        -- Gnomish Tesla Coil: Spare A Chair
    [2433] = { { "quest", 92580 } },                        -- Bolt Chair: Spare A Chair
    [2459] = { { "rank", 2714, 5 } },                       -- Murder Row Wine Decanter: Shades of the Row
    [2466] = { { "quest", 54992, 55651 } },                 -- Gnomish Sprocket Table: The Start of Something Bigger
    [2467] = { { "quest", 55736 } },                        -- Double-Sprocket Table: Welcome to the Resistance
    [2469] = { { "quest", 67047 } },                        -- Elegant Dracthyr's Tea Cup: Warm Away These Shivers
    [2517] = { { "quest", 84996 } },                        -- "Raising Your Eyes" Painting: Vereesa's Tale
    [2529] = { { "quest", 66001 } },                        -- Open Tome of the Dragon's Dedication: A Last Hope
    [2530] = { { "quest", 37470 } },                        -- Tome of the Lost Dragon: The Head of the Snake
    [2588] = { { "renown", 2704, 7 } },                     -- Sealed Fungal Jar: Hara'ti
    [2594] = { { "quest", 67063 } },                        -- Roast Riverbeast Platter: 10,000 Years of Roasting
    [2605] = { { "quest", 86896 } },                        -- Rustic Harandar Planter: Light Finds a Way
    [3837] = { { "achievement", 40953 } },                  -- MOTHER's Titanic Brazier: A Farewell to Arms
    [3838] = { { "achievement", 40953 } },                  -- N'Zoth's Captured Eye: A Farewell to Arms
    [3869] = { { "quest", 31230 } },                        -- Pandaren Stone Lamppost: Welcome to Dawn's Blossom
    [3880] = { { "achievement", 6981 } },                   -- Kotmogu Pedestal: Master of Temple of Kotmogu
    [3881] = { { "achievement", 6981 } },                   -- Kotmogu Orb of Power: Master of Temple of Kotmogu
    [3891] = { { "renown", 2658, 19 } },                    -- Deactivated K'areshi Warp Cannon: The K'aresh Trust
    [3981] = { { "quest", 44756 } },                        -- Nightborne Merchant's Stall: Sign of the Dusk Lily
    [3995] = { { "quest", 32816 } },                        -- Shaohao Ceremonial Bell: Path of the Last Emperor
    [4022] = { { "quest", 92581 } },                        -- Nightborne Lantern: Last Light
    [4025] = { { "quest", 43318 } },                        -- Shal'dorei Seat: Ly'leth's Champion
    [4028] = { { "quest", 44052 } },                        -- Covered Ornate Suramar Table: And They Will Tremble
    [4029] = { { "quest", 92581 } },                        -- Square Suramar Table: Last Light
    [4031] = { { "quest", 41915 } },                        -- Covered Small Suramar Table: The Master's Legacy
    [4040] = { { "quest", 42489 } },                        -- Suramar Window: Thalyssra's Drawers
    [4042] = { { "class", 3 } },                            -- Trueshot Skeletal Dragon Head: Hunter
    [4157] = { { "event" } },                               -- Traditional Brewfest Stein
    [4161] = { { "quest", 76258 } },                        -- Valdrakken Sconce: By Time Fire be Purged!
    [4172] = { { "quest", 92578 } },                        -- Valdrakken Chandelier: Draconic Decor
    [4403] = { { "quest", 36404 } },                        -- Stormwind Wooden Bench: Clearing the Garden
    [4404] = { { "quest", 36202 } },                        -- Stormwind Wooden Stool: Anglin' In Our Garrison
    [4405] = { { "quest", 59583 }, { "standing", 72, 6 } }, -- Stormwind Wooden Table: Welcome to Stormwind, Stormwind
    [4423] = { { "quest", 76213 }, { "race", 4 } },         -- Ornamental Kaldorei Glaive: Honor of the Goddess, Night Elf
    [4444] = { { "quest", 26270 } },                        -- Westfall Woven Basket: You Have Our Thanks
    [4447] = { { "quest", 26390 } },                        -- Stormwind Arched Trellis: Ending the Invasion!
    [4448] = { { "quest", 12227 } },                        -- Wooden Outhouse: Doing Your Duty
    [4477] = { { "quest", 72935 } },                        -- Draconic Memorial Stone: Archives Return
    [4479] = { { "quest", 71097 } },                        -- Valdrakken Stone Stool: A Helping Claw
    [4481] = { { "quest", 70880 } },                        -- Elegant Dracthyr's Tea Set: To Cook With Finery
    [4485] = { { "quest", 34192 } },                        -- Stormwind Workbench: Things Are Not Goren Our Way
    [4486] = { { "quest", 36592 } },                        -- Northshire Scribe's Desk: Bigger is Better
    [4487] = { { "quest", 543 } },                          -- Jewelcrafter's Tent: The Perenolde Tiara
    [4488] = { { "quest", 30526 } },                        -- Wooden Doghouse: Lost and Lonely
    [4561] = { { "quest", 76283, account = true } },        -- Amirdrassil Stool: Andu-falah-dor
    [4814] = { { "quest", 26229 } },                        -- City Wanderer's Candleholder: "I TAKE Candle!"
    [4815] = { { "quest", 54 } },                           -- Northshire Barrel: Report to Goldshire
    [4816] = { { "quest", 34586 } },                        -- Wooden Storage Crate: Establish Your Garrison
    [4818] = { { "quest", 36615 } },                        -- Architect's Drafting Table: My Very Own Castle
    [4819] = { { "quest", 26297 } },                        -- Stormwind Weapon Rack: The Dawning of a New Day
    [4844] = { { "quest", 35176 } },                        -- Rough Wooden Chair: Keeping it Together
    [5112] = { { "class", 10 } },                           -- Five Dawns Weapon Rack: Monk
    [5113] = { { "class", 10 } },                           -- Five Dawns Shrine of the Smoking Fish: Monk
    [5115] = { { "quest", 60 } },                           -- Hooded Iron Lantern: Kobold Candles
    [5117] = { { "class", 9 } },                            -- Replica Felblood Altar: Warlock
    [5119] = { { "class", 10 } },                           -- Five Dawns Planning Table: Monk
    [5120] = { { "class", 9 } },                            -- Black Harvest Banner: Warlock
    [5126] = { { "class", 10 } },                           -- Monastery Gong: Monk
    [5127] = { { "class", 9 } },                            -- Dreadscar Bookcase: Warlock
    [5128] = { { "class", 9 } },                            -- Dreadscar Dais: Warlock
    [5132] = { { "renown", 2699, 3 } },                     -- Cosmic Void Table: The Singularity
    [5292] = { { "class", 9 } },                            -- Black Harvest Orrery: Warlock
    [5525] = { { "class", 12 } },                           -- Replica Cursed Forge of the Nathrezim: Demon Hunter
    [5526] = { { "class", 1 } },                            -- Replica Forge of Odyn: Warrior
    [5527] = { { "class", 12 } },                           -- Illidari Glaiverest: Demon Hunter
    [5528] = { { "class", 1 } },                            -- Skyhold Brazier: Warrior
    [5529] = { { "class", 1 } },                            -- Skyhold War Table: Warrior
    [5530] = { { "class", 12 } },                           -- Illidari Banner: Demon Hunter
    [5531] = { { "class", 12 } },                           -- Illidari Skull Sentinel: Demon Hunter
    [5532] = { { "class", 1 } },                            -- Valarjar Banner: Warrior
    [5534] = { { "class", 1 } },                            -- Valarjar Shield Wall: Warrior
    [5555] = { { "class", 12 } },                           -- Fel Hammer Scouting Map: Demon Hunter
    [5556] = { { "race", 52, 70, exalted = { 2524, 2523 } } },   -- Preserver's Censer: Dracthyr
    [5558] = { { "race", 52, 70, exalted = { 2524, 2523 } } },   -- Evoker's Elegant Rug: Dracthyr
    [5559] = { { "race", 52, 70, exalted = { 2524, 2523 } } },   -- Augmenter's Opal Banner: Dracthyr
    [5560] = { { "race", 52, 70, exalted = { 2524, 2523 } }, { "quest", 72515 } },   -- Draconic Crafter's Table: Dracthyr, Augmenting a Dragon
    [5562] = { { "class", 1 } },                            -- Skyhold Spear Rack: Warrior
    [5564] = { { "renown", 2710, 18 } },                    -- Reverent Sin'dorei Statue: Silvermoon Court
    [5575] = { { "class", 12 } },                           -- Replica Tome of Fel Secrets: Demon Hunter
    [5648] = { { "renown", 2772, 3 } },                     -- Amani Supply Sack: Zul'jarra's Forces
    [5651] = { { "renown", 2704, 7 } },                     -- Fungarian Barrel: Hara'ti
    [5689] = { { "race", 52, 70, exalted = { 2524, 2523 } } },   -- Devastator's Brazier: Dracthyr
    [5877] = { { "class", 3 } },                            -- Trueshot Lodge Weapon Rack: Hunter
    [5878] = { { "class", 11 } },                           -- Replica Tome of the Ancients: Druid
    [5879] = { { "class", 6 } },                            -- Ebon Blade Planning Map: Death Knight
    [5880] = { { "class", 6 } },                            -- Ebon Blade Tome: Death Knight
    [5881] = { { "class", 6 } },                            -- Acherus Worktable: Death Knight
    [5882] = { { "class", 6 } },                            -- Ebon Blade Weapon Rack: Death Knight
    [5888] = { { "class", 6 } },                            -- Replica Acherus Soul Forge: Death Knight
    [5889] = { { "class", 6 } },                            -- Ebon Blade Banner: Death Knight
    [5890] = { { "class", 3 } },                            -- Replica Altar of the Eternal Hunt: Hunter
    [5891] = { { "class", 3 } },                            -- Unseen Path Archer's Gallery: Hunter
    [5892] = { { "class", 3 } },                            -- Replica Tales of the Hunt: Hunter
    [5893] = { { "class", 3 } },                            -- Banner of the Unseen Path: Hunter
    [5894] = { { "class", 8 } },                            -- Tirisgarde Candle: Mage
    [5895] = { { "class", 8 } },                            -- Tirisgarde War Map: Mage
    [5896] = { { "class", 8 } },                            -- Tirisgarde Brazier: Mage
    [5897] = { { "class", 11 } },                           -- Dreamweaver Banner: Druid
    [5898] = { { "class", 11 } },                           -- Seed of Ages Cutting: Druid
    [7571] = { { "class", 2 } },                            -- Replica Altar of Ancient Kings: Paladin
    [7572] = { { "class", 2 } },                            -- Silver Hand Banner: Paladin
    [7573] = { { "class", 2 } },                            -- Sanctum of Light Hallway Rug: Paladin
    [7574] = { { "class", 2 } },                            -- Replica Libram of Ancient Kings: Paladin
    [7575] = { { "class", 2 } },                            -- Sanctum of Light Candelabra: Paladin
    [7576] = { { "class", 2 } },                            -- Silver Hand Tribute to the Fallen: Paladin
    [7577] = { { "class", 2 } },                            -- Silver Hand Weapon Rack: Paladin
    [7579] = { { "class", 8 } },                            -- Tirisgarde Banner: Mage
    [7606] = { { "class", 5 } },                            -- Netherlight Conclave Voidwell: Priest
    [7607] = { { "class", 5 } },                            -- Conclave Pedestal: Priest
    [7608] = { { "class", 5 } },                            -- Netherlight Lightwell: Priest
    [7609] = { { "class", 8 } },                            -- Conjured Altar of the Guardian: Mage
    [7610] = { { "notclass", 4 } },                         -- Tome of the Corrupt: Rogue
    [7620] = { { "notclass", 4 } },                         -- Vrykul Lord's Throne: Rogue
    [7621] = { { "notclass", 4 } },                         -- Legion's Holo-Communicator: Rogue
    [7622] = { { "notclass", 4 } },                         -- Hanging Felsteel Chain: Rogue
    [7623] = { { "notclass", 4 } },                         -- Legion's Fel Torch: Rogue
    [7624] = { { "notclass", 4 } },                         -- Corruption Pit: Rogue
    [7625] = { { "notclass", 4 } },                         -- Legion's Fel Brazier: Rogue
    [7658] = { { "notclass", 4 } },                         -- Vertical Felsteel Chain: Rogue
    [7686] = { { "notclass", 4 } },                         -- Legion Torture Rack: Rogue
    [7687] = { { "notclass", 4 } },                         -- Eredar Lord's Fel Torch: Rogue
    [7690] = { { "notclass", 4 } },                         -- Altar of the Corrupted Flames: Rogue
    [7782] = { { "rank", 2714, 3 } },                       -- Crimson Lightwood Privacy Screen: Shades of the Row
    [7815] = { { "class", 4 } },                            -- Uncrowned Apothecary's Cabinet: Rogue
    [7816] = { { "class", 4 } },                            -- Uncrowned Apothecary's Supplies: Rogue
    [7817] = { { "class", 4 } },                            -- Uncrowned Banner: Rogue
    [7818] = { { "class", 4 } },                            -- Uncrowned Planning Table: Rogue
    [7819] = { { "class", 4 } },                            -- Replica Crucible of the Uncrowned: Rogue
    [7820] = { { "class", 4 } },                            -- Stolen Copy of the Blood Ledger: Rogue
    [7821] = { { "class", 5 } },                            -- Netherlight Conclave Banner: Priest
    [7822] = { { "class", 5 } },                            -- Replica Altar of Light and Shadow: Priest
    [7823] = { { "class", 5 } },                            -- Replica Word of the Conclave: Priest
    [7824] = { { "class", 5 } },                            -- Scroll of the Conclave: Priest
    [7832] = { { "renown", 2808, 10 } },                    -- Crimson Crystal Column: Preyhunter's Journey
    [7834] = { { "renown", 2808, 5 } },                     -- Crimson Crystal Fragment: Preyhunter's Journey
    [7835] = { { "quest", 76597 } },                        -- Draconic Crafter's Forge: On New Wings
    [7837] = { { "class", 7 } },                            -- Elemental Altar of the Maelstrom: Shaman
    [7838] = { { "class", 7 } },                            -- Replica Words of Wind and Earth: Shaman
    [7839] = { { "class", 7 } },                            -- Pedestal of the Maelstrom's Wisdom: Shaman
    [7841] = { { "class", 7 } },                            -- Maelstrom Banner: Shaman
    [7873] = { { "class", 11 } },                           -- Cenarion Arch: Druid
    [7874] = { { "class", 7 } },                            -- Earthen Ring Scouting Map: Shaman
    [7875] = { { "class", 7 } },                            -- Maelstrom Chimes: Shaman
    [7896] = { { "quest", 78864 } },                        -- Bel'ameth Traveler's Pack: The Returning
    [8177] = { { "quest", 34792 } },                        -- Draenic Fencepost: The Traitor's True Name
    [8186] = { { "quest", 36169 } },                        -- Draenic Wooden Table: The Trial of Champions
    [8187] = { { "quest", 35196, 35197 } },                 -- Square Draenic Table: Forging Ahead
    [8189] = { { "quest", 44004 } },                        -- Draenic Wooden Wall Shelf: Bringer of the Light
    [8235] = { { "building", 111 } },                       -- Telredor Recliner: Trading Post
    [8239] = { { "quest", 34792 } },                        -- Draenic Fence: The Traitor's True Name
    [8240] = { { "quest", 37322 } },                        -- Emblem of the Naaru's Blessing: The Prophet's Final Message
    [8768] = { { "class", 5 } },                            -- Netherlight Command Map: Priest
    [8772] = { { "quest", 34099 } },                        -- Draenic Forge: The Battle for Shattrath
    [8785] = { { "quest", 35685 } },                        -- Draenethyst Lamppost: Socrethar's Demise
    [8786] = { { "quest", 33256 } },                        -- Large Karabor Fountain: The Defense of Karabor
    [8810] = { { "notclass", 4 } },                         -- Sentinel's Moonwing Gaze: Rogue
    [8811] = { { "notclass", 4 } },                         -- Fel Fountain: Rogue
    [8874] = { { "achievement", 62186 } },                  -- Eversong Dessert Platter: The Party Must Go On
    [8875] = { { "quest", 93061 } },                        -- Goldenmist Grapes: hidden, Stone Vat
    [8877] = { { "quest", 88941 } },                        -- Sumptuous Berry Pie: For Quel'Thalas
    [8916] = { { "renown", 2704, 7 } },                     -- Fungarian Sack: Hara'ti
    [8993] = { { "quest", 86861 } },                        -- Fungal Pergola: Herding Manifestations
    [9035] = { { "quest", 50972 } },                        -- Admiralty's Upholstered Chair: Proudmoore's Parley
    [9041] = { { "quest", 48089 } },                        -- Admiral's Chandelier: Mountain Sounds
    [9044] = { { "quest", 51401 } },                        -- Brennadam Coop: Carry On
    [9049] = { { "quest", 53887 } },                        -- Tiragarde Emblem: War Marches On
    [9052] = { { "achievement", 13163 } },                  -- Admiral's Bed: Allied Races: Kul Tiran
    [9054] = { { "quest", 48089 } },                        -- Admiral's Low-Hanging Chandelier: Mountain Sounds
    [9055] = { { "quest", 47489 } },                        -- Green Boralus Market Tent: Stow and Go
    [9142] = { { "quest", 50611 } },                        -- Copper Tidesage's Sconce: Storm's Vengeance
    [9165] = { { "notclass", 4 } },                         -- Demonic Storage Chest: Rogue
    [9166] = { { "quest", 55045 } },                        -- Seaworthy Boralus Bell: My Brother's Keeper
    [9168] = { { "quest", 79530 } },                        -- Stonelight Countertop: Bad Business
    [9178] = { { "quest", 78761 } },                        -- Earthen Etched Throne: Into the Machine
    [9179] = { { "quest", 78999 } },                        -- Freywold Bench: Heart of a Hero
    [9182] = { { "quest", 82895 } },                        -- Fallside Lantern: The Weight of Duty
    [9183] = { { "quest", 79703 } },                        -- Freywold Seat: Hope, An Anomaly
    [9186] = { { "quest", 82895 } },                        -- Dornogal Hanging Lantern: The Weight of Duty
    [9188] = { { "quest", 82144 } },                        -- Coreway Sentinel Lamppost: On the Road
    [9236] = { { "renown", 2594, 12 } },                    -- Earthen Chain Wall Shelf: The Assembly of the Deeps
    [9240] = { { "quest", 78759 } },                        -- Freywold Fountain: To Wake a Giant
    [9242] = { { "quest", 92572 } },                        -- Earthen Storage Crate: Furniture Favor
    [9246] = { { "quest", 83160 } },                        -- Gundargaz Grand Keg: Cinderbrew Reserve
    [9247] = { { "quest", 92572 } },                        -- Meadery Storage Barrel: Furniture Favor
    [9248] = { { "quest", 92327 } },                        -- Dried Gilnean Roses: A Generational Moment
    [9249] = { { "quest", 92323 } },                        -- Hyjal Climbing Vine: Where the Fire Once Burned
    [9250] = { { "quest", 92322 } },                        -- Ancient Zandalari Ritual Scroll: Timear Foresees a Proof of Demise!
    [9251] = { { "quest", 92324 } },                        -- Pylon Fragment: Uncrowned's Cold Case
    [9252] = { { "quest", 92320 } },                        -- Inactive Filigree Moon Lamp: Still Behind Enemy Portals
    [9253] = { { "quest", 92326 } },                        -- Ornamental Proudmoore Anchor: The Fragrance of the Dunes
    [9267] = { { "quest", 39801 } },                        -- Blightfire Candle: The Splintered Fleet
    [9439] = { { "quest", 92319 } },                        -- Scarred Orcish Spear: A Favor to Axe
    [9440] = { { "quest", 92327 } },                        -- Clefthoof Hide Rug: A Generational Moment
    [9441] = { { "quest", 92325 } },                        -- Weathered History of the Warchiefs: Hellscream's Heritage
    [9475] = { { "quest", 92321 } },                        -- Banner of the Ebon Blade: A Frostbitten Tally
    [9479] = { { "achievement", 42117 } },                  -- "Silvermoon in Summer" Painting: The War of Light and Shadow
    [9480] = { { "achievement", 42117 } },                  -- "The Last Day of the Semester" Painting: The War of Light and Shadow
    [9481] = { { "achievement", 42117 } },                  -- "A Bridge Over Calm Waters" Painting: The War of Light and Shadow
    [9482] = { { "achievement", 42117 } },                  -- "Family Portrait" Painting: The War of Light and Shadow
    [9483] = { { "quest", 92710 } },                        -- "Brunch and a Book" Unframed Painting: hidden, Deed of Patronage
    [9484] = { { "achievement", 42117 } },                  -- "Eversong in Bloom" Painting: The War of Light and Shadow
    [9485] = { { "achievement", 42117 } },                  -- "Nature's Strength" Painting: The War of Light and Shadow
    [9486] = { { "quest", 92710 } },                        -- "River's Protectors" Unframed Painting: hidden, Deed of Patronage
    [9487] = { { "quest", 92710 } },                        -- "Isolation" Unframed Painting: hidden, Deed of Patronage
    [9488] = { { "quest", 92710 } },                        -- "The Fallen Protectors" Unframed Painting: hidden, Deed of Patronage
    [9489] = { { "quest", 92710 } },                        -- "Autumnal Eversong" Unframed Painting: hidden, Deed of Patronage
    [9490] = { { "quest", 92710 } },                        -- "Reclamation" Unframed Painting: hidden, Deed of Patronage
    [9491] = { { "achievement", 42117 } },                  -- "Brunch and a Book" Painting: The War of Light and Shadow
    [9492] = { { "achievement", 42117 } },                  -- "Autumnal Eversong" Painting: The War of Light and Shadow
    [9493] = { { "achievement", 42117 } },                  -- "Isolation" Painting: The War of Light and Shadow
    [9494] = { { "achievement", 42117 } },                  -- "Reclamation" Painting: The War of Light and Shadow
    [9495] = { { "achievement", 42117 } },                  -- "The Light Blooms" Painting: The War of Light and Shadow
    [9496] = { { "achievement", 42117 } },                  -- "The Fallen Protectors" Painting: The War of Light and Shadow
    [9497] = { { "achievement", 42117 } },                  -- "River's Protectors" Painting: The War of Light and Shadow
    [9624] = { { "quest", 92326 } },                        -- Sandy Vulpera Banner: The Fragrance of the Dunes
    [9628] = { { "quest", 92710 } },                        -- Fresh Canvas: hidden, Deed of Patronage
    [9629] = { { "quest", 92710 } },                        -- "The Light Blooms" Unframed Painting: hidden, Deed of Patronage
    [10327] = { { "quest", 86866 } },                       -- Root-Woven Door: Can We Heal This?
    [10778] = { { "quest", 86891 } },                       -- Root-Woven Window: A Last Resort
    [10858] = { { "quest", 86693 } },                       -- Zul'Aman Ancestral Fountain: De Legend of de Hash'ey
    [10888] = { { "event" } },                              -- Moonclasp Satchel
    [10913] = { { "rank", 2767, 7, 2766 } },                -- Champion Brawler's Gloves: Bizmo's Brawlpub or Brawl'gar Arena
    [10944] = { { "renown", 2710, 7 } },                    -- Silvermoon Gemmed Chair: Silvermoon Court
    [10962] = { { "quest", 92578 } },                       -- Draconic Sconce: Draconic Decor
    [11130] = { { "race", 3, 7, 34, 37 } },                 -- Kharanos Stone Bed: Dwarf, Gnome, Dark Iron Dwarf, Mechagnome
    [11131] = { { "quest", 28183, 28425 } },                -- Shadowforge Lamppost: Return to Keeshan
    [11164] = { { "quest", 70745 } },                       -- Valdrakken Lamppost: Enforced Relaxation
    [11274] = { { "quest", 7604 } },                        -- Stormwind Forge: A Binding Contract
    [11275] = { { "class", 8 } },                           -- Conjured Archive of the Tirisgarde: Mage
    [11276] = { { "class", 12 } },                          -- Illidari Tent: Demon Hunter
    [11278] = { { "notclass", 4 } },                        -- Large Legion Candle: Rogue
    [11279] = { { "notclass", 4 } },                        -- Small Legion Candle: Rogue
    [11280] = { { "class", 10 } },                          -- Replica Chronicle of Ages: Monk
    [11301] = { { "quest", 28337 } },                       -- Gilnean Banded Crate: The Shredders of Irontree
    [11305] = { { "quest", 26754 } },                       -- Small Gilnean Table: Morbent's Bane
    [11307] = { { "class", 9 } },                           -- Replica Tome of Blighted Implements: Warlock
    [11324] = { { "renown", 2696, 15 } },                   -- Hash'ey Heartbroth Cauldron: Amani Tribe
    [11326] = { { "renown", 2696, 15 } },                   -- Empty Amani Cauldron: Amani Tribe
    [11327] = { { "renown", 2696, 7 } },                    -- Carved Idol of Nalorakk, Loa of War: Amani Tribe
    [11328] = { { "quest", 91087 } },                       -- Banner of the Amani Tribe: Reports Returned
    [11333] = { { "renown", 2696, 7 } },                    -- Carved Idol of Jan'alai, Loa of Fire: Amani Tribe
    [11334] = { { "renown", 2696, 15 } },                   -- Boiling Amani Cauldron: Amani Tribe
    [11454] = { { "quest", 77283 } },                       -- Large Brazier of Elune: A Multi-Front Battle
    [11470] = { { "achievement", 61507 } },                 -- Silvermoon Energy Focus: A Bloody Song
    [11484] = { { "standing", 2156, 6 } },                  -- Zandalari War Torch: Talanji's Expedition
    [11486] = { { "class", 1 } },                           -- Replica Saga of the Valarjar: Warrior
    [11487] = { { "quest", 39992 } },                       -- Tauren Storyteller's Frame: Huln's War - The Nathrezim
    [11491] = { { "quest", 39387 } },                       -- Skyhorn Banner: The Skies of Highmountain
    [11493] = { { "class", 7 } },                           -- Maelstrom Lava Lamp: Shaman
    [11498] = { { "quest", 27550 } },                       -- Stoppered Gilnean Barrel: Pyrewood's Fall
    [11499] = { { "quest", 92025 } },                       -- Ornate Sin'dorei Sconce: Flowers for Amalthea
    [11502] = { { "renown", 2710, 15 } },                   -- Bejeweled Silvermoon Chandelier: Silvermoon Court
    [11503] = { { "renown", 2710, 7 } },                    -- Gilded Sunfury Chair: Silvermoon Court
    [11752] = { { "quest", 39426 } },                       -- Hanging Arrow Kite: Blood Debt
    [11753] = { { "quest", 39305 } },                       -- Skyhorn Eagle Kite: Empty Nest
    [11905] = { { "quest", 40230 } },                       -- Driftwood Barrel: Oh, the Clawdacity!
    [11906] = { { "quest", 11566 } },                       -- Murloc Driftwood Hut: Surrender... Not!
    [11907] = { { "quest", 40230 } },                       -- Driftwood Junk Pile: Oh, the Clawdacity!
    [11908] = { { "quest", 41143 } },                       -- Shellscale Standard: Mglrgrs Of Our Grmlgrlr
    [11930] = { { "quest", 79510 } },                       -- Kobold Digger's Chair: The Wickless Candle
    [11931] = { { "quest", 78642 } },                       -- Kobold Candle Trio: New Candle, New Hope
    [11932] = { { "quest", 80516 } },                       -- Kobold Wagon: Bump off the Boss
    [11933] = { { "quest", 79565 } },                       -- Candle-Festooned Wooden Awning: Janky Candles
    [11936] = { { "renown", 2696, 7 } },                    -- Carved Idol of Halazzi, Loa of the Hunt: Amani Tribe
    [11942] = { { "notclass", 4 } },                        -- Hanging Felsteel Cage: Rogue
    [11944] = { { "achievement", 19719 } },                 -- Gilnean Washing Line: Reclamation of Gilneas
    [11948] = { { "renown", 2658, 19 } },                   -- K'areshi Warp Platform: The K'aresh Trust
    [11952] = { { "renown", 2658, 19 } },                   -- K'areshi Protectorate Portal: The K'aresh Trust
    [12154] = { { "renown", 2696, 11 } },                   -- Burning Amani Pinecone: Amani Tribe
    [12195] = { { "renown", 2658, 15 } },                   -- Ethereal Pipe Segment: The K'aresh Trust
    [12196] = { { "renown", 2658, 15 } },                   -- Angled Ethereal Pipe Segment: The K'aresh Trust
    [12197] = { { "renown", 2658, 15 } },                   -- Long Ethereal Pipe Segment: The K'aresh Trust
    [12198] = { { "renown", 2658, 15 } },                   -- Corner Ethereal Pipe Segment: The K'aresh Trust
    [12201] = { { "quest", 35671 } },                       -- Writings of Reshad the Outcast: A Gathering of Shadows
    [12202] = { { "quest", 33582 } },                       -- Scroll of the Adherent: Kura's Vengeance
    [12205] = { { "quest", 35704 } },                       -- High Arakkoan Library Shelf: When All Is Aligned
    [12208] = { { "quest", 35273 } },                       -- "Rising Glory of Rukhmar" Statue: Hot Seat
    [12209] = { { "quest", 35896 } },                       -- Uncorrupted Eye of Terokk: The Avatar of Terokk
    [12211] = { { "renown", 2658, 15 } },                   -- Exposed Corner Ethereal Pipe Segment: The K'aresh Trust
    [12212] = { { "renown", 2658, 15 } },                   -- Exposed Long Ethereal Pipe Segment: The K'aresh Trust
    [12217] = { { "renown", 2658, 15 } },                   -- Exposed Intersecting Ethereal Pipe Segment: The K'aresh Trust
    [12218] = { { "renown", 2658, 15 } },                   -- Reinforced Corner Ethereal Pipe Segment: The K'aresh Trust
    [12220] = { { "renown", 2658, 15 } },                   -- Exposed Angled Ethereal Pipe Segment: The K'aresh Trust
    [12263] = { { "rank", 2767, 5, 2766 } },                -- Brawler's Guild Punching Bag: Bizmo's Brawlpub or Brawl'gar Arena
    [14204] = { { "renown", 2696, 18 } },                   -- Visage of Akil'zon, Loa of Victory: Amani Tribe
    [14350] = { { "renown", 2696, 18 } },                   -- Visage of Nalorakk, Loa of War: Amani Tribe
    [14351] = { { "renown", 2696, 18 } },                   -- Visage of Halazzi, Loa of the Hunt: Amani Tribe
    [14352] = { { "renown", 2696, 18 } },                   -- Visage of Jan'alai, Loa of Fire: Amani Tribe
    [14358] = { { "class", 11 } },                          -- Brazier of Elune: Druid
    [14359] = { { "quest", 86820 } },                       -- Cartel Collector's Cage: Manaforge Omega: Dimensius Looms
    [14360] = { { "quest", 82141 } },                       -- Arathi Bartender's Shelves: To Kill a Queen
    [14361] = { { "class", 6 } },                           -- Replica Libram of the Dead: Death Knight
    [14379] = { { "quest", 39772 } },                       -- Kobold Trassure Pile: Can't Hold a Candle To You
    [14381] = { { "quest", 84675 } },                       -- Gob-chanical Trash Heap: Showdown in the Attic
    [14461] = { { "class", 4 } },                           -- Uncrowned Market Stall: Rogue
    [14554] = { { "quest", 86513 } },                       -- Ornate Cosmic Rug: Face the Tide
    [14583] = { { "other" } },                              -- Hearthlight Armillary: House Level 6
    [14592] = { { "renown", 2699, 8 } },                    -- Dark Void Inkwell: The Singularity
    [14593] = { { "renown", 2699, 12 } },                   -- Cosmic Void Ashwell: The Singularity
    [14596] = { { "renown", 2699, 8 } },                    -- Void Elf Table: The Singularity
    [14602] = { { "quest", 86561 } },                       -- Cosmic Kettle: A Strange, Different World
    [14603] = { { "renown", 2699, 5 } },                    -- Cosmic Chalice: The Singularity
    [14631] = { { "quest", 86521 } },                       -- Smoldering Energy Forge: Nexus-Point Xenas: Eclipse
    [14632] = { { "renown", 2699, 3 } },                    -- Void Elf Throne: The Singularity
    [14634] = { { "renown", 2699, 12 } },                   -- Void Elf Floating Lantern: The Singularity
    [14635] = { { "quest", 88700 } },                       -- Swirling Ritual Pedestal: Two Tons of Metal and Holy Fire
    [14639] = { { "quest", 88994 } },                       -- Harandar Runestone: The Cauldron of Echoes
    [14644] = { { "class", 10 } },                          -- Replica Forge of the Roaring Mountain: Monk
    [14799] = { { "quest", 88997 } },                       -- Harandar Anvil: Russula's Outreach
    [14808] = { { "renown", 2704, 18 } },                   -- Haranir Pennant: Hara'ti
    [14809] = { { "quest", 90834 } },                       -- Ward of the Shul'ka: From This Point Forward
    [14815] = { { "rank", 2767, 2, 2766 } },                -- Brawler's Barricade: Bizmo's Brawlpub or Brawl'gar Arena
    [14823] = { { "quest", 88993 } },                       -- Replica Wey'nan's Ward: Wey'nan's Ward
    [14824] = { { "quest", 96507 } },                       -- Haranir Reclined Bed: Haranir Reclined Bed
    [14825] = { { "renown", 2704, 12 } },                   -- Harandar Flowering Lamp: Hara'ti
    [14827] = { { "quest", 88998 } },                       -- Replica Root of the World: Root of the World
    [14965] = { { "renown", 2704, 12 } },                   -- Harandar Glowvine Sconce: Hara'ti
    [14967] = { { "renown", 2704, 12 } },                   -- Harandar Glowvine Lamppost: Hara'ti
    [14968] = { { "quest", 88995 } },                       -- Harandar Glowvine Lantern: Aln'hara's Bloom
    [14970] = { { "rank", 2712, 3 } },                      -- Rack of Silvermoon Arms: Blood Knights
    [14971] = { { "renown", 2710, 3 } },                    -- Crimson Silvermoon Runner: Silvermoon Court
    [14972] = { { "renown", 2710, 3 } },                    -- Plum Eversong Rug: Silvermoon Court
    [14977] = { { "quest", 93544 } },                       -- Gilded Eversong Cup: hidden, Gift of the Phoenix
    [14978] = { { "rank", 2713, 3 } },                      -- Farstrider's Comfy Cushion: Farstriders
    [14979] = { { "rank", 2713, 5 } },                      -- Gilded Lightwood Wardrobe: Farstriders
    [14985] = { { "renown", 2710, 3 } },                    -- Gilded Sky-Blue Drapery: Silvermoon Court
    [14995] = { { "rank", 2711, 5 } },                      -- Gentle Floating Planter: Magisters
    [15013] = { { "rank", 2711, 3 } },                      -- Sunlit Glass Mirror: Magisters
    [15059] = { { "renown", 2710, 7 } },                    -- Grand Lightwood Table: Silvermoon Court
    [15060] = { { "renown", 2710, 7 } },                    -- Ornate Lightwood Table: Silvermoon Court
    [15062] = { { "quest", 86735, 86736 } },                -- Silvermoon Curio Shelves: Paved in Ash
    [15063] = { { "renown", 2710, 11 } },                   -- Floating Spire Shelf: Silvermoon Court
    [15065] = { { "renown", 2710, 11 } },                   -- Turning Silvermoon Archives: Silvermoon Court
    [15071] = { { "quest", 86531 } },                       -- Sturdy Void Elf Crate: Work Disruption
    [15155] = { { "quest", 86956 } },                       -- Bubbling Haranir Cauldron: The Traveling Flowers
    [15156] = { { "renown", 2772, 3 } },                    -- Amani Storage Crate: Zul'jarra's Forces
    [15158] = { { "renown", 2696, 3 } },                    -- Simple Amani Basket: Amani Tribe
    [15160] = { { "renown", 2696, 3 } },                    -- Rope-Bound Amani Basket: Amani Tribe
    [15260] = { { "renown", 2699, 5 } },                    -- Sturdy Void Elf Trunk: The Singularity
    [15399] = { { "renown", 2742, 2 } },                    -- Fungal Chest: Delves: Season 1
    [15400] = { { "renown", 2742, 10 } },                   -- Delver's Bountiful Coffer: Delves: Season 1
    [15401] = { { "renown", 2742, 1 } },                    -- Twilight Tabernacle: Delves: Season 1
    [15412] = { { "renown", 2742, 8 } },                    -- Corewarden's Spoils: Delves: Season 1
    [15413] = { { "renown", 2742, 7 } },                    -- Root-Wrapped Reliquary: Delves: Season 1
    [15455] = { { "renown", 2742, 4 } },                    -- Ancient Kaldorei Coffer: Delves: Season 1
    [15460] = { { "renown", 2742, 3 } },                    -- Amani Strongbox: Delves: Season 1
    [15463] = { { "quest", 91589 } },                       -- Harandar Charcuterie Board: Root Dash Delivery
    [15477] = { { "class", 9 } },                           -- Dreadscar Battle Planning Map: Warlock
    [15478] = { { "quest", 96500 } },                       -- Firm Haranir Pillow: Firm Haranir Pillow
    [15480] = { { "quest", 96504 } },                       -- Warm Haranir Blanket: Warm Haranir Blanket
    [15483] = { { "quest", 86739 } },                       -- Sin'dorei Storage Jar: Fairbreeze Favors
    [15490] = { { "quest", 86654 } },                       -- Amani Trophy Frame: Gnarldin Bashing
    [15492] = { { "quest", 86711 } },                       -- Zul'Aman Armament Rest: Amani Clarion Call
    [15497] = { { "quest", 88996 } },                       -- Haranir Whistling Arrow: The Echoless Flame
    [15499] = { { "renown", 2710, 15 } },                   -- Gilded Vigil Post: Silvermoon Court
    [15500] = { { "renown", 2710, 15 } },                   -- Sanctified Flame Lantern: Silvermoon Court
    [15502] = { { "renown", 2704, 15 } },                   -- Rutaani Birdfeeder: Hara'ti
    [15503] = { { "renown", 2704, 15 } },                   -- Rutaani Birdbath: Hara'ti
    [15504] = { { "renown", 2704, 15 } },                   -- Rutaani Bird Perch: Hara'ti
    [15506] = { { "renown", 2772, 15 } },                   -- Amani Ritual Totem: Zul'jarra's Forces
    [15569] = { { "renown", 2772, 3 } },                    -- Amani Wayfarer's Torch: Zul'jarra's Forces
    [15571] = { { "renown", 2696, 11 } },                   -- Amani Incense Burner: Amani Tribe
    [15572] = { { "quest", 86712 } },                       -- Amani War Drum: The Amani Stand Strong
    [15575] = { { "renown", 2699, 18 } },                   -- Cosmic Void Training Dummy: The Singularity
    [15578] = { { "renown", 2699, 18 } },                   -- Cosmic Void Summoning Crystal: The Singularity
    [15579] = { { "quest", 86540 } },                       -- Cosmic Barrel: Third, Blow It Up
    [15581] = { { "renown", 2699, 18 } },                   -- Cosmic Void Crate: The Singularity
    [15584] = { { "renown", 2699, 8 } },                    -- Cosmic Void Orb: The Singularity
    [15595] = { { "quest", 30612 } },                       -- Kun-Lai Lacquered Rickshaw: The Leader Hozen
    [15596] = { { "renown", 2696, 7 } },                    -- Carved Idol of Akil'zon, Loa of Victory: Amani Tribe
    [15597] = { { "renown", 2699, 12 } },                   -- Ornate Cosmic Banner: The Singularity
    [15605] = { { "quest", 30000 } },                       -- Golden Pandaren Privacy Screen: The Jade Serpent
    [15741] = { { "quest", 39487 } },                       -- Thunder Totem Mailbox: Crystal Fury
    [15743] = { { "quest", 86681 } },                       -- Skyweave Amani Tapestry: Den of Nalorakk: A Taste of Vengeance
    [15744] = { { "quest", 86681 } },                       -- Greenvine Amani Tapestry: Den of Nalorakk: A Taste of Vengeance
    [15745] = { { "quest", 86681 } },                       -- Earthhide Amani Tapestry: Den of Nalorakk: A Taste of Vengeance
    [15768] = { { "quest", 86557 } },                       -- Sturdy Void Elf Barricade: A Matter of Strife and Death
    [15769] = { { "renown", 2699, 3 } },                    -- Void Elf Barrel: The Singularity
    [15891] = { { "quest", 86530 } },                       -- Open Sturdy Void Elf Trunk: First, The Shells
    [15894] = { { "quest", 86512 } },                       -- Cosmic Traveler's Satchel: The Harvest
    [15895] = { { "quest", 88706 } },                       -- Ren'dorei Spired Tent: Nothing Stands Forever
    [16092] = { { "quest", 86663 } },                       -- Zul'Aman Flame Cradle: Embers to a Flame
    [16095] = { { "quest", 95203 } },                       -- Amani Fishing Canoe: The Ties That Bind
    [16316] = { { "renown", 2796, 4 } },                    -- Zul'Aman Brazier Post: Delves: Season 2
    [16691] = { { "quest", 90867 } },                       -- Farstriders' Pride Statue: From Darkness, Light
    [16808] = { { "renown", 2796, 1 } },                    -- Fortified Amani Awning: Delves: Season 2
    [17294] = { { "quest", 90867 } },                       -- Farstriders' Glory Statue: From Darkness, Light
    [17442] = { { "achievement", 62174 } },                 -- Preyseeker's Breaker Effigy: Prey: Anger Management (Nightmare)
    [17518] = { { "renown", 2764, 4 } },                    -- Preyseeker's Plinth: Prey: Season 1
    [17519] = { { "renown", 2764, 8 } },                    -- Preyseeker's Ornate Plinth: Prey: Season 1
    [17799] = { { "quest", 98388 } },                       -- Soulcoiler Canopy: Into the Vaults of Atal'Utek
    [17886] = { { "quest", 86851 } },                       -- Altar of the Shul'ka: The Foundation of Aln
    [18617] = { { "quest", 86516 } },                       -- Ornate Cosmic Table: All Become Prey
    [18798] = { { "renown", 2796, 6 } },                    -- Amani Territorial Totem: Delves: Season 2
    [18800] = { { "quest", 86541 } },                       -- Open Void Elf Bedroll: Just In Case...
    [18802] = { { "achievement", 62905 } },                 -- Luminant Scout's Golden Fence: Pain of Command
    [18897] = { { "class", 10 } },                          -- Banner of Five Dawns: Monk
    [18900] = { { "renown", 2772, 18 } },                   -- Ula'tek Ritual Monolith: Zul'jarra's Forces
    [18901] = { { "quest", 98388 } },                       -- Venom Scholar's Focus: Into the Vaults of Atal'Utek
    [20679] = { { "achievement", 61083 } },                 -- Bartender Bob's "No Weapons Allowed" Rack: Highly Decorated
    [21102] = { { "quest", 98388 } },                       -- Serpent-Caller Spike: Into the Vaults of Atal'Utek
    [21324] = { { "renown", 2772, 7 } },                    -- Stitched Blisterfang Bag: Zul'jarra's Forces
    [21325] = { { "renown", 2772, 7 } },                    -- Fanged Scaleskin Pouch: Zul'jarra's Forces
    [21598] = { { "renown", 2792, 7 } },                    -- Dark Obelisk: Ritual Sites
    [21615] = { { "quest", 95835 } },                       -- Venomjade Necklace: hidden, Venomjade Necklace
    [21616] = { { "quest", 93339 } },                       -- Feathered Ula'tek Talisman: Trinket Trading
    [21617] = { { "renown", 2772, 18 } },                   -- Open Serpentine Reliquary: Zul'jarra's Forces
    [21653] = { { "quest", 98388 } },                       -- Clutch of Ula'tek: Into the Vaults of Atal'Utek
    [21720] = { { "quest", 98388 } },                       -- Egg of Ula'tek: Into the Vaults of Atal'Utek
    [21725] = { { "quest", 96457 } },                       -- Destroyed Clutch of Ula'tek: Nothing Must Remain
    [21832] = { { "quest", 98388 } },                       -- Venomous Tendril: Into the Vaults of Atal'Utek
    [21833] = { { "quest", 95564 } },                       -- Oozing Vilescar Barricade: The Serpent's Tail
    [21951] = { { "renown", 2796, 8 } },                    -- Ula'tek Ritual Stone: Delves: Season 2
    [21953] = { { "quest", 98388 } },                       -- Venombound Ropes: Into the Vaults of Atal'Utek
    [22143] = { { "renown", 2792, 3 } },                    -- Void Elf Scribe's Desk: Ritual Sites
    [22181] = { { "renown", 2792, 3 } },                    -- Void Elf Floating Desk: Ritual Sites
    [22182] = { { "renown", 2792, 3 } },                    -- Runic Parchment: Ritual Sites
    [22183] = { { "renown", 2792, 3 } },                    -- Voidflame Candle: Ritual Sites
    [22388] = { { "renown", 2792, 3 } },                    -- Void Inkwell: Ritual Sites
    [23871] = { { "quest", 98388 } },                       -- Cauldron of Ula'tek: Into the Vaults of Atal'Utek
    [23873] = { { "renown", 2772, 18 } },                   -- Sealed Serpentine Reliquary: Zul'jarra's Forces
    [23874] = { { "renown", 2772, 11 } },                   -- Wrapped Scaleskin Urn: Zul'jarra's Forces
    [23875] = { { "renown", 2772, 11 } },                   -- Cracked Vilescar Urn: Zul'jarra's Forces
    [23876] = { { "renown", 2772, 11 } },                   -- Charmed Blisterfang Urn: Zul'jarra's Forces
    [23881] = { { "quest", 98388 } },                       -- Soulcoiler Sconce: Into the Vaults of Atal'Utek
    [24512] = { { "quest", 98388 } },                       -- Soulcoiler Skull: Into the Vaults of Atal'Utek
    [24519] = { { "quest", 98388 } },                       -- Soulcoiler Jaw: Into the Vaults of Atal'Utek
    [25137] = { { "quest", 98388 } },                       -- Venomous Thread: Into the Vaults of Atal'Utek
    [25138] = { { "quest", 98388 } },                       -- Venomous Globule: Into the Vaults of Atal'Utek
    [25139] = { { "quest", 98388 } },                       -- Venomous Defender's Barricade: Into the Vaults of Atal'Utek
    [25272] = { { "quest", 95305 } },                       -- Ancient Uldaman Tome: Synthesis Scrap
    [25274] = { { "renown", 2808, 4 } },                    -- Gilded Silvermoon Compass: Preyhunter's Journey
    [25279] = { { "renown", 2808, 9 } },                    -- Blood Knight's Decorative Shield: Preyhunter's Journey
    [25284] = { { "renown", 2808, 4 } },                    -- Sturdy Silvermoon Crate: Preyhunter's Journey
    [25286] = { { "renown", 2808, 1 } },                    -- Sturdy Silvermoon Crate Lid: Preyhunter's Journey
    [25287] = { { "renown", 2808, 7 } },                    -- Adorned Sin'dorei Satchel: Preyhunter's Journey
    [25288] = { { "renown", 2808, 6 } },                    -- Stonecarved Sin'dorei Jar: Preyhunter's Journey
    [25289] = { { "renown", 2808, 2 } },                    -- Mysterious Sin'dorei Candlestick: Preyhunter's Journey
    [25292] = { { "quest", 98388 }, { "achievement", 63636 } },   -- Altar of Corrosion: Into the Vaults of Atal'Utek, Fully Corroded
    [25294] = { { "renown", 2772, 15 } },                   -- Amani Worship Candle: Zul'jarra's Forces
    [25295] = { { "renown", 2772, 15 } },                   -- Amani Ritual Candles: Zul'jarra's Forces
    [25297] = { { "rank", 2773, 5 } },                      -- Traditional Tortollan Tent: Captain Tokka
    [25299] = { { "rank", 2773, 2 } },                      -- Aged Tortollan Scroll Case: Captain Tokka
    [25300] = { { "rank", 2773, 4 } },                      -- Blue Tortollan Signpost: Captain Tokka
    [25301] = { { "rank", 2838, 4 } },                      -- Nourished Clutch of Brood Eggs: Aqir Research Enclave
    [25302] = { { "rank", 2838, 3 } },                      -- Nourished Brood Egg Cluster: Aqir Research Enclave
    [25303] = { { "rank", 2838, 2 } },                      -- Nourished Brood Eggs: Aqir Research Enclave
    [25304] = { { "rank", 2838, 4 } },                      -- Dormant Clutch of Brood Eggs: Aqir Research Enclave
    [25305] = { { "rank", 2838, 2 } },                      -- Dormant Brood Egg: Aqir Research Enclave
    [25306] = { { "rank", 2838, 3 } },                      -- Dormant Brood Egg Cluster: Aqir Research Enclave
    [25308] = { { "quest", 95200 } },                       -- Symbol of Halazzi, Loa of the Hunt: An Offering for Halazzi
    [25336] = { { "rank", 2773, 2 } },                      -- Yellowed Kelp Pile: Captain Tokka
    [25360] = { { "class", 11 }, { "quest", 42430 } },      -- Dreamgrove Statue of Ferocity: Druid, The Fangs of Ashamane
    [25361] = { { "class", 11 }, { "quest", 41689 } },      -- Dreamgrove Statue of Regrowth: Druid, Cleansing the Mother Tree
    [25402] = { { "class", 11 }, { "quest", 40838 } },      -- Dreamgrove Statue of Balance: Druid, The Dark Riders
    [25564] = { { "achievement", 62905 } },                 -- Luminant Defender's Golden Barricade: Pain of Command
    [25565] = { { "achievement", 62905 } },                 -- Luminant Soldier's War Banner: Pain of Command
    [25566] = { { "achievement", 63384 } },                 -- Lightveil's Transport Pad: Prepared for a Showdown
    [25664] = { { "achievement", 63384 } },                 -- De-Powered Lightforged Siegebreaker: Prepared for a Showdown
    [25665] = { { "achievement", 63384 } },                 -- Grand Artificer's Lightforged Console: Prepared for a Showdown
    [25675] = { { "event" } },                              -- Brewfest Crate
    [26054] = { { "other" } },                              -- Horrific Head of the Horseman: a run through the Group Finder
    [26097] = { { "renown", 2772, 7 } },                    -- Vilescar Weapon Rack: Zul'jarra's Forces
    [26196] = { { "rank", 2773, 4 } },                      -- Rustic Fishing Rack: Captain Tokka
    [26197] = { { "rank", 2773, 3 } },                      -- Hanging Yellowed Kelp: Captain Tokka
    [26200] = { { "quest", 95307 } },                       -- Broken Uldaman Statue: Worldcore Revealed
    [26201] = { { "quest", 95781 } },                       -- Kobold's Hanging Kandles: No Wax Like Home
    [26202] = { { "quest", 95780 } },                       -- Arathor Toy Sword: Hope for the Orphans
    [26203] = { { "quest", 94531 } },                       -- Twilight Brazier: Like Mother, Like Son
    [26204] = { { "quest", 98388 } },                       -- Corrosive Cache: Into the Vaults of Atal'Utek
    [26375] = { { "quest", 95841 } },                       -- Pungent Atal'Utek Shroom: hidden, Stinking Vessel
    [26376] = { { "quest", 95558 } },                       -- Atal'Utek Ivy: hidden, Crumbling Urn
    [26377] = { { "quest", 93420 } },                       -- Zul'Aman Pine Tree: Lor'themar's Judgement
    [26481] = { { "quest", 96099 } },                       -- Tortollan Scholar Satchel: La'una's Fate
    [26484] = { { "quest", 92933 } },                       -- Lost Tortollan Scroll: Haunted Shore
    [26651] = { { "quest", 95779 } },                       -- Stormstout Hanging Lantern: Moments in a Mug
    [27041] = { { "quest", 92930 } },                       -- "Summoning of Ula'tek" Mural: Written by the Victors
    [27042] = { { "quest", 93418 } },                       -- "The Hunger Awakens" Mural: The Venomous Abyss
    [27216] = { { "rank", 2838, 5 } },                      -- Aqir Hunter's Trophy: Aqir Research Enclave
    [27255] = { { "standing", 2158, 5 } },                  -- Caravan Smith's Anvil: Voldunai
    [27608] = { { "achievement", 12102 } },                 -- Shielded Lightforged Pylon: To Kill Demons...
    [27610] = { { "quest", 51364 } },                       -- Ornate Vulpera Caravan: An Explosive Exit
    [27615] = { { "quest", 66108 } },                       -- Windyfin Screaming Totem: A Sledgehammer of a Solution
    [27616] = { { "standing", 2673, 7 } },                  -- Illuminated Undermine Shield Sign: Bilgewater Cartel
    [27982] = { { "quest", 49676 } },                       -- Vulpera War Banner: Dressed for Battle
    [28111] = { { "rank", 2518, 5 } },                      -- Obsidian Lava Pool: Sabellian
    [28113] = { { "standing", 2677, 7 } },                  -- Gathering Goblins Game Deck: Steamwheedle Cartel
    [28115] = { { "standing", 2675, 7 } },                  -- Goblins & Grummles Dice Set: Blackwater Cartel
    [28339] = { { "achievement", 63604 } },                 -- Origin of the Silver Hand: Lorewalking: Tyr
    [28340] = { { "achievement", 63691 } },                 -- Tale of the First Warchief: Lorewalking: Thrall
    [28341] = { { "standing", 2413, 6 } },                  -- Small Darkhaven Window: Court of Harvesters
    [28343] = { { "standing", 2413, 6 } },                  -- Nathrian Window: Court of Harvesters
    [28344] = { { "quest", 57982 } },                       -- Maldraxxi Shielding Lattice: Breaking Down Barriers
    [28354] = { { "standing", 2407, 7 } },                  -- Ceremonial Kyrian Standard: The Ascended
    [28441] = { { "quest", 47654 } },                       -- Replica Crown of the Triumvirate: Seat of the Triumvirate: The Crest of Knowledge
    [28448] = { { "achievement", 12026 } },                 -- Ceremonial Lightforged Standard: Invasion Obliteration
    [28451] = { { "class", 11 }, { "quest", 40647 } },      -- Dreamgrove Statue of Tenacity: Druid, When Dreams Become Nightmares
    [28452] = { { "quest", 41368 } },                       -- Premium Parcel, Postage Paid: Lost Mail
    [28463] = { { "standing", 2158, 7 } },                  -- Wooden Vulpera Caravan: Voldunai
    [28464] = { { "standing", 2158, 6 } },                  -- Damaged Nomad's Makeshift Barricade: Voldunai
    [28465] = { { "standing", 2158, 6 } },                  -- Fortified Nomad's Makeshift Barricade: Voldunai
    [28466] = { { "standing", 2158, 5 } },                  -- Nomad's Wooden Lamppost: Voldunai
    [28471] = { { "standing", 2158, 5 } },                  -- Nomad's Steel Lantern: Voldunai
    [28481] = { { "standing", 2158, 6 } },                  -- Reinforced Nomad's Makeshift Barricade: Voldunai
    [28496] = { { "achievement", 63712 } },                 -- Tome of the Sea: Lorewalking: Jaina
    [28498] = { { "standing", 2158, 7 } },                  -- Vacant Buzzard Roost: Voldunai
    [28508] = { { "standing", 2158, 7 } },                  -- Vulpera Postbox: Voldunai
    [28531] = { { "standing", 2413, 7 } },                  -- Sinner's Gibbet: Court of Harvesters
    [28532] = { { "standing", 2413, 7 } },                  -- Revendreth Sinner's Prison: Court of Harvesters
    [28537] = { { "quest", 60778 } },                       -- Dormant Wildseed: Wildseed Rescue
    [28538] = { { "standing", 2465, 5 } },                  -- Leaning Wildgrove Tree: The Wild Hunt
    [28539] = { { "standing", 2465, 6 } },                  -- Hanging Wildseed: The Wild Hunt
    [28543] = { { "achievement", 14337 } },                 -- Fae Moonbough Gate: The Wild Hunt
    [28546] = { { "standing", 2410, 6 } },                  -- Suspended Lich Scroll: The Undying Army
    [28547] = { { "standing", 2465, 5 } },                  -- Fae Lantern Blossom: The Wild Hunt
    [28559] = { { "standing", 2410, 7 } },                  -- Maldraxxi Anima Crystal: The Undying Army
    [28565] = { { "standing", 2465, 7 } },                  -- Small Shimmering Moonvine: The Wild Hunt
    [28570] = { { "standing", 2465, 7 } },                  -- Fae Moonbough Cocoon: The Wild Hunt
    [28571] = { { "quest", 59426 } },                       -- Kyrian Steward Effigy: Your Personal Assistant
    [28578] = { { "standing", 2407, 7 } },                  -- Ornate Kyrian Glass Platform: The Ascended
    [28579] = { { "standing", 2407, 6 } },                  -- Anima-Powered Kyrian Oven: The Ascended
    [28582] = { { "achievement", 63710 } },                 -- A Brief History of the Titans: Lorewalking: Titans
    [28585] = { { "other" } },                              -- Onyx Experimenter's Mortar and Pestle: Wrathion's or Sabellian's favour
    [28628] = { { "quest", 27502, 27503 } },                -- Twilight Citadel Lamppost: Up to the Citadel
    [28634] = { { "standing", 2465, 6 } },                  -- Blooming Celestial Dreamleaf: The Wild Hunt
    [30255] = { { "standing", 1731, 7 } },                  -- Ritual Embaari Arch: Council of Exarchs
    [31574] = { { "event" } },                              -- The Ornament of Midnight

    -- further copies only: Pepe, a chess set and cuddly toys that came with promotions
    [25546] = { { "owner" } }, [12249] = { { "owner" } }, [12250] = { { "owner" } }, [12251] = { { "owner" } },
    [12252] = { { "owner" } }, [12253] = { { "owner" } }, [12254] = { { "owner" } }, [12255] = { { "owner" } },
    [12256] = { { "owner" } }, [12257] = { { "owner" } }, [12258] = { { "owner" } }, [12259] = { { "owner" } },
    [12260] = { { "owner" } }, [12261] = { { "owner" } }, [12262] = { { "owner" } }, [15070] = { { "owner" } },
    [15072] = { { "owner" } }, [15073] = { { "owner" } }, [15074] = { { "owner" } }, [15142] = { { "owner" } },
    [15143] = { { "owner" } }, [15144] = { { "owner" } }, [15145] = { { "owner" } }, [15146] = { { "owner" } },
    [15147] = { { "owner" } }, [15148] = { { "owner" } }, [15149] = { { "owner" } }, [15150] = { { "owner" } },
    [15151] = { { "owner" } }, [15152] = { { "owner" } }, [15153] = { { "owner" } }, [16027] = { { "owner" } },
    [16028] = { { "owner" } }, [16029] = { { "owner" } }, [16030] = { { "owner" } }, [16031] = { { "owner" } },
    [16032] = { { "owner" } }, [16033] = { { "owner" } }, [16034] = { { "owner" } }, [16035] = { { "owner" } },
    [16036] = { { "owner" } }, [16037] = { { "owner" } }, [16038] = { { "owner" } }, [16811] = { { "owner" } },
    [16812] = { { "owner" } }, [16813] = { { "owner" } }, [16814] = { { "owner" } }, [16815] = { { "owner" } },
    [16816] = { { "owner" } }, [16817] = { { "owner" } }, [16818] = { { "owner" } }, [16819] = { { "owner" } },
    [16820] = { { "owner" } }, [16821] = { { "owner" } }, [16822] = { { "owner" } }, [16964] = { { "owner" } },
    [16965] = { { "owner" } }, [16966] = { { "owner" } }, [16967] = { { "owner" } }, [16968] = { { "owner" } },
    [16969] = { { "owner" } }, [16970] = { { "owner" } }, [16971] = { { "owner" } }, [16972] = { { "owner" } },
    [16973] = { { "owner" } },

    -- the text names the treasure hunt of the two housing zones, the vendors there sell without it
    [80] = {}, [81] = {}, [373] = {}, [374] = {}, [377] = {}, [378] = {}, [383] = {}, [389] = {},
    [390] = {}, [494] = {}, [495] = {}, [496] = {}, [523] = {}, [524] = {}, [525] = {}, [528] = {},
    [529] = {}, [530] = {}, [726] = {}, [984] = {}, [985] = {}, [987] = {}, [988] = {}, [994] = {},
    [1122] = {}, [1123] = {}, [1153] = {}, [1162] = {}, [1163] = {}, [1280] = {}, [1329] = {}, [1356] = {},
    [1435] = {}, [1436] = {}, [1437] = {}, [1438] = {}, [1486] = {}, [1488] = {}, [1700] = {}, [1723] = {},
    [1724] = {}, [1736] = {}, [1737] = {}, [1738] = {}, [1739] = {}, [1744] = {}, [1745] = {}, [1770] = {},
    [1771] = {}, [1772] = {}, [1774] = {}, [1776] = {}, [1844] = {}, [1878] = {}, [1879] = {}, [1977] = {},
    [1991] = {}, [1992] = {}, [1993] = {}, [1994] = {}, [1996] = {}, [1997] = {}, [2087] = {}, [2088] = {},
    [2093] = {}, [2098] = {}, [2099] = {}, [2100] = {}, [2101] = {}, [2104] = {}, [2105] = {}, [2108] = {},
    [2109] = {}, [2110] = {}, [2113] = {}, [2114] = {}, [2116] = {}, [2342] = {}, [2384] = {}, [2446] = {},
    [2454] = {}, [2496] = {}, [2534] = {}, [2535] = {}, [2546] = {}, [2548] = {}, [2549] = {}, [2592] = {},
    [4386] = {}, [4562] = {}, [7842] = {}, [8907] = {}, [8917] = {}, [9255] = {}, [9471] = {}, [10860] = {},
    [11719] = {}, [11720] = {}, [11721] = {},
}
