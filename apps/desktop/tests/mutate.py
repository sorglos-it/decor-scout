"""Mutation check for housing-vendors: every planted fault must turn the tests red.

Works on a copy of apps/desktop, never on the repository itself.
    python mutate.py <apps/desktop> <work folder>
"""
import pathlib
import shutil
import subprocess
import sys

# Not planted: lower() before the byte strip in fold(), and %s in plain()'s trim. In the game's
# C locale both behave exactly as the code does, so no test can tell them apart. Nor `if row and
# not seen[row]` as `if row`: a row already indexed is walked again to no effect. Nor, in the click,
# the `break` after a decor the player tracks: another tracked decor leads to the same vendor.
MUTANTS = [
    ("classes/SourceText.lua", "named = { lines = lines, from = vendorAt + 1 }", "named = { lines = lines, from = 1 }"),
    ("classes/SourceText.lua", '[%d%.,%s\\194\\160]', '[%d%.,\\194\\160]'),
    ("classes/SourceText.lua", 'return value:lower():find("moneyframe", 1, true) ~= nil', "return false"),
    ("classes/SourceText.lua", 'match("^(.*%S) ?%- (.+)$")', 'match("^(.-%S) ?%- (.+)$")'),
    ("classes/SourceText.lua", 'match("^(.*%S) ?%- (.+)$")', 'match("^(.*%S) %- (.+)$")'),
    ("classes/SourceText.lua", 'match("^(.*%S) ?%- (.+)$")', 'match("^(.*) ?%- (.+)$")'),
    ("classes/Requirements.lua", "return current >= level and \"ok\" or \"low\", L.RENOWN:format(current)", "return current > level and \"ok\" or \"low\", L.RENOWN:format(current)"),
    ("classes/Requirements.lua", "C_Item.GetItemCount(cost.id, true, false, true, true)", "C_Item.GetItemCount(cost.id)"),
    ("classes/Requirements.lua", "if a.buyable ~= b.buyable then return a.buyable > b.buyable end", "if a.buyable ~= b.buyable then return a.buyable < b.buyable end"),
    ("classes/Requirements.lua", "return side == need.name and \"ok\" or \"low\", side", "return \"ok\", side"),
    ("classes/Requirements.lua", "and (not data.isHeader or data.isHeaderWithRep) then", "then"),
    ("classes/Scanner.lua", "(info.totalNumPlaced or 0) > 0 then return end", "(info.totalNumPlaced or 0) > 1 then return end"),
    ("classes/Scanner.lua", 'if (sourceText or ""):find(name, 1, true) then return seller, try[2] end', 'if true then return seller, try[2] end'),
    ("classes/Scanner.lua", "local ok, err = pcall(Scanner.Add, results[i], groups, vendors, stats)", "local ok, err = true, Scanner.Add(results[i], groups, vendors, stats)"),
    ("classes/Scanner.lua", "if job == asked and listeners then onDone(nil, nil) end", "if false then onDone(nil, nil) end"),
    ("classes/Waypoint.lua", "local TRIES, DELAY = 6, 0.5", "local TRIES, DELAY = 5, 0.5"),
    ("classes/Waypoint.lua", "if lastTomTom and TomTom and TomTom.RemoveWaypoint then TomTom:RemoveWaypoint(lastTomTom) end", ""),
    ("Core.lua", "                rescans = rescans + 1   -- a try counts when it runs: a search that answers twice is one try\n", ""),
    ("Core.lua", "local RESCANS = 3", "local RESCANS = 4"),
    ("Core.lua", "function ns.OnHide()\n    if timer then timer:Cancel() end\n", "function ns.OnHide()\n"),
    ("Core.lua", "if stats.loading > 0 and rescans < RESCANS then", "if rescans < RESCANS then"),
    ("Core.lua", "local function search()\n    if timer then timer:Cancel() end\n", "local function search()\n"),
    ("Core.lua", "function ns.Rescan()\n    rescans = 0\n", "function ns.Rescan()\n"),
    ("classes/Requirements.lua", 'if need.state ~= "ok" and not item.reason then\n                item.reason = L.REASON_FACTION', 'if need.state == "low" and not item.reason then\n                item.reason = L.REASON_FACTION'),
    ("classes/Requirements.lua", "item.reason = not item.found and L.TIP_PRICE_UNREAD or nil", "item.reason = nil"),
    ("classes/Requirements.lua", "if top or friend.reaction == need.standing then", "if friend.reaction == need.standing then"),
    ("views/VendorList.lua", "    ns.Requirements.Evaluate(vendor)", "    --ns.Requirements.Evaluate(vendor)"),
    ("classes/Waypoint.lua", "if click ~= clicks then return end", "if false then return end"),
    ("classes/Waypoint.lua", 'if spot.trackableID == decorID and (spot.waypointText or "") == "" then', "if true then"),
    ("classes/Waypoint.lua", 'if listed == result.DataPending then return "pending", mapID end', ""),
    ("classes/Waypoint.lua", "    if C_ContentTracking.IsTracking(DECOR, decorID) then return end\n", ""),
    ("classes/Waypoint.lua", "        ourTrack = decorID\n", ""),
    ("classes/Waypoint.lua", "elseif refused ~= refusal.AlreadyTracked then", "else"),
    ("classes/Waypoint.lua", "if ourGuide and kind == DECOR and id == ourGuide then C_SuperTrack.ClearSuperTrackedContent() end", ""),
    ("classes/Waypoint.lua", "if not (TomTom and TomTom.AddWaypoint) then", "if false then"),
    ("classes/Waypoint.lua", "local ignoreWaypoint = true", "local ignoreWaypoint = false"),
    ("classes/Waypoint.lua", "if ourTrack and C_ContentTracking.IsTracking(DECOR, ourTrack) then", "if ourTrack then"),
    ("Core.lua", "            if timer then timer:Cancel() end   -- one search can answer twice; keep one waiting search\n", ""),
    ("classes/SourceText.lua", 'if zoneName and zoneName ~= "" and readable == zoneName and not zoneAt then', "if readable == zoneName and not zoneAt then"),
    ("classes/SourceText.lua", "zoned = { lines = lines, from = zoneAt + 1 }", "zoned = { lines = lines, from = 1 }"),
    # conditions: achievements, quests, holidays, event prices
    ("classes/SourceText.lua", "label:lower():find(word:lower(), 1, true)", "label:find(word, 1, true)"),
    ("classes/SourceText.lua", "        if has(label, CATEGORY) then return end   -- belongs to the achievement above it\n", ""),
    ("classes/SourceText.lua", "category = nextLabel and has(nextLabel, CATEGORY) and plain(nextValue) or nil }", "category = plain(nextValue) }"),
    ("classes/SourceText.lua", "        offer.achievements[#offer.achievements + 1] = need\n        return\n", "        offer.achievements[#offer.achievements + 1] = need\n"),
    ("classes/SourceText.lua", "if has(label, LOOT_JOURNAL_LEGENDARIES_SOURCE_QUEST) or has(label, LANDING_PAGE_RENOWN_LABEL)", "if has(label, LANDING_PAGE_RENOWN_LABEL)"),
    ("classes/SourceText.lua", "if has(label, LOOT_JOURNAL_LEGENDARIES_SOURCE_QUEST) or has(label, LANDING_PAGE_RENOWN_LABEL)", "if has(label, LOOT_JOURNAL_LEGENDARIES_SOURCE_QUEST)"),
    ("classes/SourceText.lua", 'and label ~= "" and label ~= BLIZZARD_STORE then', 'and label ~= "" then'),
    ("classes/SourceText.lua", 'if plain(value) == "" and label ~= "" and label ~= BLIZZARD_STORE then', "if false then"),
    ("classes/SourceText.lua", '((text or ""):gsub("|n[ \\t]+|n", "|n|n"))', '(text or "")'),
    ("classes/SourceText.lua", "for i in ipairs(lines) do readNeed(lines, i, offer, false) end", "for i in ipairs(lines) do readNeed(lines, i, offer, true) end"),
    ("classes/SourceText.lua", "        for i in ipairs(lines) do readNeed(lines, i, offer, false) end\n", ""),
    ("classes/SourceText.lua", "readNeed(pick.lines, i, offer, i >= pick.from)", "readNeed(pick.lines, i, offer, true)"),
    ("classes/SourceText.lua", 'if cost.kind == "currency" and cost.id == TIMEWALKING_BADGE then', "if false then"),
    ("classes/SourceText.lua", "local TIMEWALKING_BADGE = 1166", "local TIMEWALKING_BADGE = 1167"),
    ("classes/Requirements.lua", "            if found.category == category then same[#same + 1] = found end\n", ""),
    ("classes/Requirements.lua", "(title:find(said, 1, true) or said:find(title, 1, true))", "title:find(said, 1, true)"),
    ("classes/Requirements.lua", "(title:find(said, 1, true) or said:find(title, 1, true))", "said:find(title, 1, true)"),
    ("classes/Requirements.lua", "elseif near[1] then named = near", "elseif false then named = near"),
    ("classes/Requirements.lua", "elseif titles[category] then named = {}", "elseif false then named = {}"),
    ("classes/Requirements.lua", "elseif titles[category] then named = {}", "elseif true then named = {}"),
    ("classes/Requirements.lua", "    if category then\n        -- The text's", "    if false then\n        -- The text's"),
    ("classes/Requirements.lua", "if found.name == need.name then exact[#exact + 1] = found.id end", "if true then exact[#exact + 1] = found.id end"),
    ("classes/Requirements.lua", "            known[titles[categoryID].folded] = true\n", ""),
    ("classes/Requirements.lua", 'if done == #ids then return "ok" end', 'if done > 0 then return "ok" end'),
    ("classes/Requirements.lua", 'return done == 0 and "low" or "unknown"', 'return "low"'),
    ("classes/Requirements.lua", "if found then achievementsByName, categoryTitles, achievementIDs = byName, known, ids end", ""),
    ("classes/Requirements.lua", "local key = fold(name)", "local key = name:lower()"),
    ("classes/Requirements.lua", 'return (text:gsub("\\226\\128.", ""):gsub("\\194.", ""):lower():gsub("[%s%p%c]", ""))', 'return (text:gsub("\\194.", ""):lower():gsub("[%s%p%c]", ""))'),
    ("classes/Requirements.lua", 'return (text:gsub("\\226\\128.", ""):gsub("\\194.", ""):lower():gsub("[%s%p%c]", ""))', 'return (text:gsub("\\226\\128.", ""):lower():gsub("[%s%p%c]", ""))'),
    ("classes/Requirements.lua", 'return (text:gsub("\\226\\128.", ""):gsub("\\194.", ""):lower():gsub("[%s%p%c]", ""))', 'return (text:gsub("\\226\\128.", ""):gsub("\\194.", ""):gsub("[%s%p%c]", ""))'),
    ("classes/Requirements.lua", 'if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then', "if false then"),
    ("classes/Requirements.lua", 'if count == 0 then return "unknown" end', ""),
    ("classes/Requirements.lua", 'event.calendarType == "HOLIDAY" and', ""),
    ("classes/Requirements.lua", "(need.ids[event.eventID] or need.icons[event.iconTexture])", "need.icons[event.iconTexture]"),
    ("classes/Requirements.lua", "(need.ids[event.eventID] or need.icons[event.iconTexture])", "need.ids[event.eventID]"),
    ("classes/Requirements.lua", "stamp(event.startTime) <= stamp(now)", "stamp(event.startTime) < stamp(now)"),
    ("classes/Requirements.lua", "stamp(now) < stamp(event.endTime)", "stamp(now) <= stamp(event.endTime)"),
    ("classes/Requirements.lua", "* 10000 + t.hour * 100 + t.minute", "* 10000 + t.hour * 100"),
    ("classes/Requirements.lua", "local offset = (now.year - shown.year) * 12 + now.month - shown.month", "local offset = now.month - shown.month"),
    ("classes/Requirements.lua", "local offset = (now.year - shown.year) * 12 + now.month - shown.month", "local offset = 0"),
    ("classes/Requirements.lua", 'return ok and state or "unknown"', "return state"),
    ("classes/Requirements.lua", 'if item.holiday.state ~= "ok" and not item.reason then', 'if item.holiday.state == "low" and not item.reason then'),
    ("classes/Requirements.lua", 'item.reason = L.EVENT_VENDOR\n                if item.holiday.state == "unknown" then item.reason = item.reason .. " (" .. L.TIP_UNSURE .. ")" end', "item.reason = L.EVENT_VENDOR"),
    ("classes/SourceText.lua", "        if lines ~= pick.lines then\n", "        if true then\n"),
    ("classes/SourceText.lua", "                if need then offer.achievements[#offer.achievements + 1] = need end\n", ""),
    ("classes/SourceText.lua", 'if cost.kind == "currency" and cost.id == TIMEWALKING_BADGE then', "if cost.id == TIMEWALKING_BADGE then"),
    ("classes/SourceText.lua", 'elseif cost.kind == "item" and HOLIDAY_PRICES[cost.id] then', "elseif HOLIDAY_PRICES[cost.id] then"),
    ("classes/SourceText.lua", "offer.holiday = { ids = holiday.ids, icons = holiday.icons }", "offer.holiday = holiday"),
    ("classes/SourceText.lua", "[37829]  = { ids = { [372] = true },", "[37828]  = { ids = { [372] = true },"),
    ("classes/Scanner.lua", "        holiday      = offer.holiday,\n", ""),
    ("Core.lua", "    C_Calendar.OpenCalendar()", ""),
    ("classes/Requirements.lua", "if item.unchecked[1] and not item.reason then", "if false then"),
    ("classes/Requirements.lua", "need.state = Requirements.Achievement(need)", 'need.state = "ok"'),
    ("classes/Requirements.lua", 'item.reason = L.REASON_ACHIEVEMENT:format(need.name)\n                if need.state == "unknown" then item.reason = item.reason .. " (" .. L.TIP_UNSURE .. ")" end', "item.reason = L.REASON_ACHIEVEMENT:format(need.name)"),
    ("classes/Requirements.lua", 'if need.state ~= "ok" and not item.reason then\n                item.reason = L.REASON_ACHIEVEMENT', 'if need.state == "low" and not item.reason then\n                item.reason = L.REASON_ACHIEVEMENT'),
    ("classes/Scanner.lua", "        achievements = offer.achievements,\n", ""),
    ("classes/Scanner.lua", "        unchecked    = offer.unchecked,\n", ""),
    ("classes/Waypoint.lua", "    if ourTrack == decorID and C_ContentTracking.IsTracking(DECOR, decorID) then return end\n", ""),
    ("classes/Waypoint.lua", "        C_SuperTrack.SetSuperTrackedContent(DECOR, decorID)\n", ""),
    ("Core.lua", "            unsure = unsure + #item.unchecked\n", ""),
    ("Core.lua", "for _, needs in ipairs({ item.factions, item.achievements, { item.holiday } }) do", "for _, needs in ipairs({ item.factions, item.achievements }) do"),
    ("classes/SourceText.lua", "            offer.notices[#offer.notices + 1] = plain(lines[i])\n", "            offer.unchecked[#offer.unchecked + 1] = plain(lines[i])\n"),
    ("classes/SourceText.lua", "    if not offer.holiday then\n        for _, notice", "    if true then\n        for _, notice"),
    ("classes/SourceText.lua", "    if not offer.holiday then\n        for _, notice", "    if false then\n        for _, notice"),
    ("classes/SourceText.lua", ':gsub(" \\226\\128\\147 ", " - ")', ""),
    ("classes/SourceText.lua", ':gsub("\\194\\160", " ")', ""),
    ("classes/Requirements.lua", "for i = 1, (GetCategoryNumAchievements(categoryID) or 0) do", "for i = 1, (GetCategoryNumAchievements(categoryID, true) or 0) do"),
    ("classes/Requirements.lua", "walk(row, GetPreviousAchievement)", "walk(row, function() end)"),
    ("classes/Requirements.lua", "            seen[id] = true\n", ""),
    ("classes/Requirements.lua", "while id and not seen[id] do", "while id do"),
    ("classes/Requirements.lua", "walk(GetNextAchievement(row), GetNextAchievement)", "walk(nil, GetNextAchievement)"),
    ("classes/Requirements.lua", "    if exact[1] then ids = exact end\n", ""),
    ("classes/Requirements.lua", "{ id = id, name = name, category = title.folded, words = title.words }", "{ id = id, category = title.folded, words = title.words }"),
    ("classes/Requirements.lua", "titles[categoryID] = { folded = fold(title), words = words(title) }", "titles[categoryID] = { folded = title, words = words(title) }"),
    ("classes/Waypoint.lua", "        if refused then\n            dropTomTom()\n", "        if refused then\n"),
    ("classes/Waypoint.lua", "    if not x then\n        dropTomTom()\n", "    if not x then\n"),
    ("classes/Waypoint.lua", "    lastTomTom = nil\nend", "end"),
    ("classes/Waypoint.lua", "local function toTomTom(vendor, mapID, x, y)\n    dropTomTom()\n", "local function toTomTom(vendor, mapID, x, y)\n"),
    ("Core.lua", "for _, needs in ipairs({ item.factions, item.achievements, { item.holiday } }) do", "for _, needs in ipairs({ item.factions, { item.holiday } }) do"),
    # second review round
    ("classes/Requirements.lua", [   # a step gets its row's category, as before
        ("                local title = titles[GetAchievementCategory(id)] or {}\n", "                local title = rowTitle or {}\n"),
        ("                walk(row, GetPreviousAchievement)", "                rowTitle = titles[categoryID]\n                walk(row, GetPreviousAchievement)"),
    ], None),
    ("classes/Requirements.lua",   # back to the series' first step, then forward: a branch row is never reached
     "                walk(row, GetPreviousAchievement)                   -- the row and the steps before it\n"
     "                walk(GetNextAchievement(row), GetNextAchievement)   -- the steps after it\n",
     "                local first = row\n"
     "                while GetPreviousAchievement(first) and GetPreviousAchievement(first) ~= row do first = GetPreviousAchievement(first) end\n"
     "                walk(first, GetNextAchievement)\n"),
    ("classes/Requirements.lua", '    achievementsByName = nil\nend)', 'end)'),
    ("classes/Requirements.lua", 'earned:RegisterEvent("ACHIEVEMENT_EARNED")\n', ""),
    ("classes/Requirements.lua", 'return (name:gsub("\\194\\160", " "):lower())', "return (name:lower())"),
    ("classes/Requirements.lua", 'return (name:gsub("\\194\\160", " "):lower())', 'return (name:gsub("\\194\\160", " "))'),
    ("classes/Requirements.lua", 'if state and answer ~= state then return "unknown" end', ""),
    ("classes/Requirements.lua", "for _, id in ipairs(index[key] or index[withoutArticle(key) or key] or {}) do", "for _, id in ipairs({ (index[key] or index[withoutArticle(key) or key] or {})[1] }) do"),
    ("classes/Requirements.lua", 'return state or "unknown", current', 'return state or "ok", current'),
    ("classes/SourceText.lua", "elseif label and has(label, FACTION) then", "elseif false then"),
    ("classes/SourceText.lua", "\n            or has(label, L.BUILDING_LABEL) then", " then"),
    ("classes/Waypoint.lua", "    clicks = clicks + 1\n    letGo()", "    letGo()"),
    ("classes/Waypoint.lua", "    letGo()\n    dropTomTom()\nend", "    dropTomTom()\nend"),
    ("classes/Waypoint.lua", "    letGo()\n    dropTomTom()\nend", "    letGo()\nend"),
    ("classes/Waypoint.lua", "    letGo()\n    if C_ContentTracking.IsTracking(DECOR, decorID) then return end", "    if C_ContentTracking.IsTracking(DECOR, decorID) then return end"),
    ("views/VendorList.lua", "        ns.Waypoint.Stop()   -- no arrow may still lead where the chat says no\n", ""),
    # third review round
    ("classes/Waypoint.lua", "if kind ~= DECOR or id ~= decorID then ourGuide = decorID end", "ourGuide = decorID"),
    ("classes/Waypoint.lua", "if kind ~= DECOR or id ~= decorID then ourGuide = decorID end", ""),
    ("classes/Waypoint.lua", "    ourTrack, ourGuide = nil, nil\n", "    ourTrack = nil\n"),
    ("classes/Waypoint.lua", "id == ourGuide then C_SuperTrack.ClearSuperTrackedContent()", "id == ourTrack then C_SuperTrack.ClearSuperTrackedContent()"),
    ("classes/Waypoint.lua", [   # guidance ended only while the add-on's decor is still tracked, as before
        ("        C_ContentTracking.StopTracking(DECOR, ourTrack, Enum.ContentTrackingStopType.Manual)\n    end\n",
         "        C_ContentTracking.StopTracking(DECOR, ourTrack, Enum.ContentTrackingStopType.Manual)\n"),
        ("C_SuperTrack.ClearSuperTrackedContent() end\n", "C_SuperTrack.ClearSuperTrackedContent() end\n    end\n"),
    ], None),
    ("classes/Requirements.lua", "index[key] or index[withoutArticle(key) or key] or {}", "index[key] or {}"),
    ("classes/Requirements.lua", 'if first and (" " .. L.ARTICLES .. " "):find(" " .. first .. " ", 1, true) then return rest end', "if first then return rest end"),
    ("classes/Requirements.lua", [   # titles compared as folded letters again
        ("local said, same, near = words(need.category), {}, {}", "local said, same, near = category, {}, {}"),
        ("            local title = found.words\n", "            local title = found.category\n"),
    ], None),
    ("classes/Requirements.lua", 'return " " .. plain:match("^ *(.-) *$") .. " "', 'return " " .. plain .. " "'),
    ("classes/Requirements.lua", 'local plain = text:gsub("\\226\\128.", " "):gsub("\\194.", " ")', 'local plain = text:gsub("\\226\\128.", " ")'),
    ("classes/Requirements.lua", 'local plain = text:gsub("\\226\\128.", " "):gsub("\\194.", " ")', 'local plain = text:gsub("\\194.", " ")'),
    ("classes/Requirements.lua", ':lower():gsub("[%s%p%c]+", " ")', ':lower():gsub("%s+", " ")'),
    ("classes/Requirements.lua", "if title and (title:find(said, 1, true)", "if (title:find(said, 1, true)"),
    ("classes/Requirements.lua", "if found then achievementsByName, categoryTitles, achievementIDs = byName, known, ids end",
     "achievementsByName, categoryTitles, achievementIDs = byName, known, ids"),
    ("classes/Requirements.lua", [   # known titles from the indexed achievements, not from the list
        ("            known[titles[categoryID].folded] = true\n", ""),
        ("                local title = titles[GetAchievementCategory(id)] or {}\n",
         "                local title = titles[GetAchievementCategory(id)] or {}\n                if title.folded then known[title.folded] = true end\n"),
    ], None),
    ("classes/SourceText.lua", [   # an unsplit faction line blocks in every part
        ("    if factions then\n        local need = requirement(value)\n", "    local need = factions and requirement(value)\n    do\n"),
    ], None),
    ("lang/deDE.lua", 'BUILDING_LABEL   = "Geb\u00e4ude"', 'BUILDING_LABEL   = "Gebaeude"'),
    ("lang/frFR.lua", 'BUILDING_LABEL   = "B\u00e2timent"', 'BUILDING_LABEL   = "B\u00e2timent :"'),
    ("lang/esES.lua", 'BUILDING_LABEL   = "Edificio"', 'BUILDING_LABEL   = "Edificios"'),
    ("lang/itIT.lua", 'BUILDING_LABEL   = "Edificio"', 'BUILDING_LABEL   = "Edificios"'),
    # round 4: the guidance claim and its kinds, ourTrack forgotten, articles, words
    ("classes/Waypoint.lua", "if kind ~= DECOR or id ~= decorID then ourGuide = decorID end", "if kind ~= DECOR and id ~= decorID then ourGuide = decorID end"),
    ("classes/Waypoint.lua", "if kind ~= DECOR or id ~= decorID then ourGuide = decorID end", "if not kind then ourGuide = decorID end"),
    ("classes/Waypoint.lua", "if kind ~= DECOR or id ~= decorID then ourGuide = decorID end", "if id ~= decorID then ourGuide = decorID end"),
    ("classes/Waypoint.lua", "if kind ~= DECOR or id ~= decorID then ourGuide = decorID end", "if kind ~= DECOR or id ~= decorID then ourGuide = decorID else ourGuide = nil end"),
    ("classes/Waypoint.lua", [   # the guidance read before track(), which may end it
        ("        local refused = track(decorID)\n", "        local kind, id = C_SuperTrack.GetSuperTrackedContent()\n        local refused = track(decorID)\n"),
        ("        local DECOR = Enum.ContentTrackingType.Decor\n        local kind, id = C_SuperTrack.GetSuperTrackedContent()\n", "        local DECOR = Enum.ContentTrackingType.Decor\n"),
    ], None),
    ("classes/Waypoint.lua", "if ourGuide and kind == DECOR and id == ourGuide then", "if ourGuide and kind == DECOR then"),
    ("classes/Waypoint.lua", "if ourGuide and kind == DECOR and id == ourGuide then", "if ourGuide and id == ourGuide then"),
    ("classes/Waypoint.lua", "    ourTrack, ourGuide = nil, nil\n", "    ourGuide = nil\n"),
    ("classes/Requirements.lua", "index[key] or index[withoutArticle(key) or key] or {}", "index[withoutArticle(key) or key] or index[key] or {}"),
    ("classes/Requirements.lua", '(" " .. L.ARTICLES .. " "):find(" " .. first .. " ", 1, true)', 'L.ARTICLES:find(first, 1, true)'),
    ("classes/Requirements.lua", '(" " .. L.ARTICLES .. " "):find(" " .. first .. " ", 1, true)', '(L.ARTICLES .. " "):find(first .. " ", 1, true)'),
    ("classes/Requirements.lua", '(" " .. L.ARTICLES .. " "):find(" " .. first .. " ", 1, true)', '(" " .. L.ARTICLES):find(" " .. first, 1, true)'),
    ("classes/Requirements.lua", ':lower():gsub("[%s%p%c]+", " ")', ':lower():gsub("[%s%p%c]", " ")'),
    ("classes/Requirements.lua", "if found.category == category then", "if found.words == said then"),
    ("lang/enUS.lua", 'ARTICLES         = "the",', 'ARTICLES         = "",'),
    ("lang/frFR.lua", 'ARTICLES         = "le la les",', 'ARTICLES         = "la les",'),
    ("lang/frFR.lua", 'ARTICLES         = "le la les",', 'ARTICLES         = "le la",'),
    ("lang/esES.lua", 'ARTICLES         = "el la los las",', 'ARTICLES         = "la los las",'),
    ("lang/esES.lua", 'ARTICLES         = "el la los las",', 'ARTICLES         = "el la las",'),
    # round 5: pins the fifth review found missing
    ('classes/Scanner.lua', 'if try[2] == "byTarget" then unconfirmed = seller end', 'unconfirmed = unconfirmed or seller'),
    ('classes/Scanner.lua', 'if try[2] == "byTarget" then unconfirmed = seller end', 'if try[2] == "byDecor" then unconfirmed = seller end'),
    ('classes/Scanner.lua', '        if token ~= job then return end\n', ''),
    ('classes/Scanner.lua', '    if not listeners then return end\n', ''),
    ('classes/Scanner.lua', '    listeners = nil\n    job = job + 1\n', ''),
    ('classes/Scanner.lua', '    listeners = nil\n    job = job + 1\n', '    listeners = nil\n'),
    ('classes/Scanner.lua', 'if (info.totalNumStored or 0) + (info.remainingRedeemable or 0) + (info.totalNumPlaced or 0) > 0 then', 'if (info.totalNumStored or 0) > 0 then'),
    ('classes/Scanner.lua', ' + (info.remainingRedeemable or 0)', ''),
    ('classes/Scanner.lua', ' + (info.totalNumPlaced or 0)', ''),
    ('classes/Scanner.lua', 'ns.SourceText.Offer(info.sourceText, name, zone)', 'ns.SourceText.Offer(info.sourceText, name, "")'),
    ('classes/Scanner.lua', 'C_ContentTracking.GetCurrentTrackingTarget(DECOR, decorID)', 'C_ContentTracking.GetCurrentTrackingTarget(Enum.ContentTrackingType.Appearance, decorID)'),
    ('classes/Scanner.lua', '{ "SetUncollected", true }', '{ "SetUncollected", false }'),
    ('classes/Scanner.lua', '{ "SetUncollected", true }', '{ "SetUncollectedOnly", true }'),
    ('classes/Scanner.lua', '{ "SetStoredOnly", false }', '{ "SetStoredOnly", true }'),
    ('classes/Scanner.lua', '{ "SetCollected", false }', '{ "SetCollected", true }'),
    ('classes/Scanner.lua', 's:SetAllInFilterTagGroup(group.groupID, true)', 's:SetAllInFilterTagGroup(group.groupID, false)'),
    ('classes/Scanner.lua', 'local WAIT = 10 ', 'local WAIT = 1  '),
    ('classes/Waypoint.lua', 'local TRIES, DELAY = 6, 0.5', 'local TRIES, DELAY = 6, 5'),
    ('classes/Waypoint.lua', 'if ourTrack and C_ContentTracking.IsTracking(DECOR, ourTrack) then', 'if ourTrack and C_ContentTracking.IsTracking(Enum.ContentTrackingType.Appearance, ourTrack) then'),
    ('classes/Waypoint.lua', 'C_ContentTracking.StopTracking(DECOR, ourTrack,', 'C_ContentTracking.StopTracking(Enum.ContentTrackingType.Appearance, ourTrack,'),
    ('classes/Waypoint.lua', 'ourTrack == decorID and C_ContentTracking.IsTracking(DECOR, decorID)', 'ourTrack == decorID and C_ContentTracking.IsTracking(Enum.ContentTrackingType.Appearance, decorID)'),
    ('classes/Waypoint.lua', '    letGo()\n    if C_ContentTracking.IsTracking(DECOR, decorID) then return end', '    letGo()\n    if C_ContentTracking.IsTracking(Enum.ContentTrackingType.Appearance, decorID) then return end'),
    ('classes/Waypoint.lua', 'C_ContentTracking.GetBestMapForTrackable(DECOR, decorID, ignoreWaypoint)', 'C_ContentTracking.GetBestMapForTrackable(Enum.ContentTrackingType.Appearance, decorID, ignoreWaypoint)'),
    ('classes/Waypoint.lua', 'C_ContentTracking.GetTrackablesOnMap(DECOR, mapID)', 'C_ContentTracking.GetTrackablesOnMap(Enum.ContentTrackingType.Appearance, mapID)'),
    ('classes/Waypoint.lua', '        if refused then\n            dropTomTom()', '        if refused then\n            C_SuperTrack.ClearSuperTrackedContent()\n            dropTomTom()'),
    ('classes/Waypoint.lua', 'if vendor.zone == "" then return vendor.name end', 'if false then return vendor.name end'),
    ('classes/Requirements.lua', 'return "unknown"\n    end\n\n    local needed', 'return "ok"\n    end\n\n    local needed'),
    ('classes/Requirements.lua', 'if cost.have < cost.amount and not item.reason then', 'if cost.have <= cost.amount and not item.reason then'),
    ('classes/Requirements.lua', 'local _, side = UnitFactionGroup("player")', 'local side = UnitFactionGroup("player")'),
    ('classes/Requirements.lua', 'C_Calendar.GetDayEvent(offset, now.monthDay, i)', 'C_Calendar.GetDayEvent(0, now.monthDay, i)'),
    ('classes/Requirements.lua', 'C_Calendar.GetDayEvent(offset, now.monthDay, i)', 'C_Calendar.GetDayEvent(offset, 1, i)'),
    ('views/VendorList.lua', 'if vendor.buyable == 0 then', 'if vendor.reason then'),
    ('views/VendorList.lua', 'if not item.reason and not item.moved then', 'if not item.moved then'),
    ('Core.lua', 'SLASH_HOUSINGVENDORS1 = "/hv"', 'SLASH_HOUSINGVENDORS1 = "/hvx"'),
    ('Core.lua', 'SLASH_HOUSINGVENDORS2 = "/housingvendors"', 'SLASH_HOUSINGVENDORS2 = "/housingvendor"'),
    ('Core.lua', 'function HousingVendors_OnCompartmentClick()\n    ns.VendorList.Toggle()\nend', 'function HousingVendors_OnCompartmentClick()\nend'),
    ('Core.lua', 'function HousingVendors_OnCompartmentClick()', 'function HousingVendors_OnClick()'),
    ('housing-vendors.toc', '## AddonCompartmentFunc: HousingVendors_OnCompartmentClick', '## AddonCompartmentFunc: HousingVendors_OnClick'),
    ('Core.lua', 'tracking and L.EMPTY or L.EMPTY_TRACKING', 'tracking and L.EMPTY_TRACKING or L.EMPTY'),
    ('Core.lua', 'local text = stats.loading > 0', 'local text = stats.loading >= 0'),
    ('Core.lua', 'L.SEARCHING:format(math.floor(done * 100 / total))', 'L.SEARCHING:format(done)'),
    ('Core.lua', 'local RETRY = 2 ', 'local RETRY = 20'),
    # round 6: pins the sixth review found missing
    ('classes/Scanner.lua', '{ { targetID, "byTarget" }, { decorID, "byDecor" } }', '{ { decorID, "byDecor" }, { targetID, "byTarget" } }'),
    ('classes/Scanner.lua', 'if name and name ~= "" then', 'if name then'),
    ('classes/Scanner.lua', 'stats[how] = stats[how] + 1', 'stats.byTarget = stats.byTarget + 1'),
    ('classes/Scanner.lua', 'seller.zoneName or ""', 'seller.zoneName'),
    ('classes/Scanner.lua', 'if not info or info.entryType ~= Enum.HousingCatalogEntryType.Decor then return end', 'if not info then return end'),
    ('classes/Scanner.lua', '{ "SetCustomizableOnly", false }', '{ "SetCustomizableOnly", true }'),
    ('classes/Scanner.lua', '{ "SetAllowedIndoors", true }', '{ "SetAllowedIndoors", false }'),
    ('classes/Scanner.lua', '{ "SetAllowedOutdoors", true }', '{ "SetAllowedOutdoors", false }'),
    ('classes/Scanner.lua', '{ "SetFirstAcquisitionBonusOnly", false }', '{ "SetFirstAcquisitionBonusOnly", true }'),
    ('classes/Scanner.lua', '{ "SetBaseVariantOnly", true }', '{ "SetBaseVariantOnly", false }'),
    ('classes/Scanner.lua', 's:SetEditorModeContext(Enum.HouseEditorMode.BasicDecor)', 's:SetEditorModeContext(Enum.HouseEditorMode.Layout)'),
    ('classes/Requirements.lua', '(not data.isHeader or data.isHeaderWithRep)', 'not data.isHeader'),
    ('classes/Requirements.lua', 'ranks and (ranks.maxLevel or 0) > 0 and (ranks.currentLevel or 0) >= ranks.maxLevel', 'ranks and (ranks.currentLevel or 0) >= (ranks.maxLevel or 0)'),
    ('classes/Requirements.lua', 'need.state, need.current = Requirements.Faction(need)', 'need.state = Requirements.Faction(need)'),
    ('classes/Requirements.lua', '            if (a.reason == nil) ~= (b.reason == nil) then return a.reason == nil end\n', ''),
    ('classes/Requirements.lua', 'UnitSex("player") == 3 and _G[label .. "_FEMALE"] or _G[label]', '_G[label]'),
    ('classes/Requirements.lua', 'C_Calendar.GetMonthInfo(0)', 'C_Calendar.GetMonthInfo(1)'),
    ('classes/SourceText.lua', 'if vendorAt and not named then named', 'if vendorAt then named'),
    ('classes/SourceText.lua', 'if zoneAt and not zoned then zoned', 'if zoneAt then zoned'),
    ('classes/Waypoint.lua', 'persistent = false', 'persistent = true'),
    ('classes/Waypoint.lua', 'crazy = true', 'crazy = false'),
    ('classes/Waypoint.lua', 'title = vendor.name, from = L.TITLE,', 'title = vendor.name,'),
    ('classes/Waypoint.lua', 'minimap = true, world = true', 'minimap = false, world = false'),
    ('classes/Waypoint.lua', 'if found ~= result.Success or not mapID then return "none" end', 'if found ~= result.Success then return "none" end'),
    ('Core.lua', 'L.DEBUG_LOOKUP:format(s.byTarget or 0, s.byDecor or 0, s.unconfirmed or 0)', 'L.DEBUG_LOOKUP:format(s.byDecor or 0, s.byTarget or 0, s.unconfirmed or 0)'),
    ('Core.lua', 's.atVendor, s.other, s.loading, s.failed', 's.atVendor, s.loading, s.other, s.failed'),
    ('Core.lua', 'if not item.found then unread = unread + 1 end', 'if false then unread = unread + 1 end'),
    ('Core.lua', 'if stats.failed > 0 then text', 'if stats.failed > 1 then text'),
    ('Core.lua', 'if not ns.Scanner.IsAvailable() then', 'if false then'),
    ('views/VendorList.lua', 'if C_ContentTracking.IsTracking(Enum.ContentTrackingType.Decor, item.decorID) then', 'if false then'),
    ('views/VendorList.lua', 'pick = pick or item', 'pick = item'),
    # round 7: pins the seventh review found missing
    ('views/VendorList.lua',
     '        if not item.reason and not item.moved then\n'
     '            if C_ContentTracking.IsTracking(Enum.ContentTrackingType.Decor, item.decorID) then\n'
     '                pick = item\n'
     '                break\n'
     '            end\n'
     '            pick = pick or item\n'
     '        end\n',
     '        if C_ContentTracking.IsTracking(Enum.ContentTrackingType.Decor, item.decorID) then\n'
     '            pick = item\n'
     '            break\n'
     '        end\n'
     '        if not item.reason and not item.moved then\n'
     '            pick = pick or item\n'
     '        end\n'),
    ('classes/Requirements.lua', 'UnitSex("player") == 3', 'UnitSex("target") == 3'),
    ('classes/Requirements.lua', 'return current >= level and "ok" or "low", friend.reaction', 'return current >= level and "ok" or "low"'),
    ('classes/Requirements.lua', 'return side == need.name and "ok" or "low", side', 'return side == need.name and "ok" or "low"'),
    ('classes/Requirements.lua', 'return L.UNKNOWN_CURRENCY:format(cost.id), nil', 'return L.UNKNOWN_CURRENCY, nil'),
    ('classes/Requirements.lua', 'if info and info.name and info.name ~= "" then', 'if info and info.name then'),
    ('classes/Requirements.lua', 'return info.name, info.iconFileID end', 'return info.name, nil end'),
    ('classes/Requirements.lua', 'C_Item.GetItemIconByID(cost.id)', 'nil'),
    ('classes/Requirements.lua',
     '        for _, item in ipairs(vendor.items) do\n'
     '            if item.reason then\n'
     '                vendor.reason = item.reason\n'
     '                break\n'
     '            end\n'
     '        end\n', ''),
    ('classes/Requirements.lua', '                vendor.reason = item.reason\n                break\n', '                vendor.reason = item.reason\n'),
    ('classes/Scanner.lua', 'stats.missing = stats.missing + 1', 'stats.missing = stats.missing'),
    ('classes/Scanner.lua', 'name     = info.name,', 'name     = nil,'),
    ('classes/Scanner.lua', 'onProgress(done, #results)', 'onProgress(#results, #results)'),
    ('classes/Scanner.lua', 'local PER_FRAME = 100', 'local PER_FRAME = 10'),
    ('classes/Waypoint.lua', 'and (spot.waypointText or "") == ""', 'and not spot.waypointText'),
    ('classes/SourceText.lua',
     '        if hasPrice then\n'
     '            priced[#priced + 1] = lines\n'
     '            if vendorAt and not named then named = { lines = lines, from = vendorAt + 1 } end\n',
     '        if vendorAt and not named then named = { lines = lines, from = vendorAt + 1 } end\n'
     '        if hasPrice then\n'
     '            priced[#priced + 1] = lines\n'),
    ('Core.lua', 'ns.VendorList.SetVendors(vendors, tracking', 'ns.VendorList.SetVendors({}, tracking'),
    ('Core.lua',
     '    ns.Requirements.EvaluateAll(vendors)\n'
     '    local tracking = C_ContentTracking.GetCollectableSourceTrackingEnabled()\n'
     '    ns.VendorList.SetVendors(vendors, tracking and L.EMPTY or L.EMPTY_TRACKING)\n',
     '    local tracking = C_ContentTracking.GetCollectableSourceTrackingEnabled()\n'
     '    ns.VendorList.SetVendors(vendors, tracking and L.EMPTY or L.EMPTY_TRACKING)\n'
     '    ns.Requirements.EvaluateAll(vendors)\n'),
    ('Core.lua', '    ns.VendorList.SetStatus(L.SEARCHING:format(0))\n', ''),
    ('Core.lua', '    ns.Scanner.Stop()\n', ''),
    ('Core.lua', 'TomTom and L.YES or L.NO', 'L.NO'),
    ('Core.lua', 'if s.error then ns.Print', 'if false then ns.Print'),
    ('Core.lua', 'local tracking = ns.Scanner.IsAvailable() and C_ContentTracking.GetCollectableSourceTrackingEnabled()', 'local tracking = true'),
    # round 8: pins the eighth review found missing
    ('classes/Requirements.lua', 'vendor.reason = vendor.reason or item.reason', 'vendor.reason = item.reason'),
    ('classes/Requirements.lua', 'local _, side = UnitFactionGroup("player")', 'local _, side = UnitFactionGroup("target")'),
    ('classes/Requirements.lua', 'then return "ok", friend.reaction end', 'then return "ok" end'),
    ('classes/Requirements.lua', '        if C_CVar.GetCVarBool("calendarShowHolidays") == false then return "unknown" end\n', ''),
    ('classes/Requirements.lua', 'if C_CVar.GetCVarBool("calendarShowHolidays") == false then',
     'if not C_CVar.GetCVarBool("calendarShowHolidays") then'),
    ('classes/Scanner.lua', 'stats.error = stats.error or tostring(err)', 'stats.error = tostring(err)'),
    ('classes/Scanner.lua',
     '    stats.missing = stats.missing + 1\n'
     '\n'
     '    local DECOR, decorID = Enum.ContentTrackingType.Decor, info.recordID\n'
     '    if not C_ContentTracking.IsTrackable(DECOR, decorID) then\n'
     '        stats.other = stats.other + 1\n'
     '        return\n'
     '    end\n',
     '\n'
     '    local DECOR, decorID = Enum.ContentTrackingType.Decor, info.recordID\n'
     '    if not C_ContentTracking.IsTrackable(DECOR, decorID) then\n'
     '        stats.other = stats.other + 1\n'
     '        return\n'
     '    end\n'
     '    stats.missing = stats.missing + 1\n'),
    ('classes/Scanner.lua', [('    stats.missing = stats.missing + 1\n', ''),
                             ('    stats.atVendor = stats.atVendor + 1\n',
                              '    stats.atVendor = stats.atVendor + 1\n    stats.missing = stats.missing + 1\n')], None),
    ('classes/Waypoint.lua', 'if lastTomTom and TomTom and TomTom.RemoveWaypoint then', 'if lastTomTom and TomTom then'),
    ('classes/Waypoint.lua', 'if not (TomTom and TomTom.AddWaypoint) then', 'if not TomTom then'),
    ('classes/Waypoint.lua', 'if found ~= result.Success or not mapID then return "none" end', 'if not mapID then return "none" end'),
    ('Core.lua', '(HEADER_COLON or ":")', '":"'),
    ('housing-vendors.toc', '## Title-deDE: Dekorationshändler\n', ''),
    # round 9: stand-ins that answer per id, and pins the ninth review found missing
    ('classes/Requirements.lua', 'GetCurrentRenownLevel(id)', 'GetCurrentRenownLevel(0)'),
    ('classes/Requirements.lua', 'GetFriendshipReputationRanks(id)\n            local current',
     'GetFriendshipReputationRanks(0)\n            local current'),
    ('classes/Requirements.lua', 'GetFriendshipReputationRanks(id)\n        local top',
     'GetFriendshipReputationRanks(0)\n        local top'),
    ('classes/Requirements.lua', 'C_Item.GetItemIconByID(cost.id)', 'C_Item.GetItemIconByID(0)'),
    ('classes/Requirements.lua', 'then return "ok", friend.reaction end', 'then return "ok", need.standing end'),
    ('classes/Requirements.lua', '    vendor.buyable, vendor.reason = 0, nil\n', '    vendor.buyable = 0\n'),
    ('classes/Waypoint.lua', 'GetBestMapForTrackable(DECOR, decorID, ignoreWaypoint)',
     'GetBestMapForTrackable(DECOR, 0, ignoreWaypoint)'),
    ('Core.lua', 'ns.OnShow = ns.Rescan', 'ns.OnShow = search'),
    # round 10: a vendor row without a place, an earned achievement the index holds, and pins the tenth
    # review found missing
    ('classes/Scanner.lua', 'elseif foreign or zone == "" then', 'elseif foreign then'),
    ('classes/Scanner.lua', 'elseif foreign or zone == "" then', 'elseif true then'),
    ('classes/Scanner.lua', 'C_Timer.After(0, slice)', 'C_Timer.After(10, slice)'),
    ('classes/Requirements.lua', '    elseif achievementIDs and achievementIDs[id] then\n', '    elseif false then\n'),
    ('classes/Requirements.lua', 'earned:RegisterEvent("RECEIVED_ACHIEVEMENT_LIST")\n', ''),
    ('classes/Requirements.lua', '        self:UnregisterEvent(event)\n', ''),
    ('classes/Requirements.lua', '    if factionByName then return factionByName end\n', ''),
    ('classes/Requirements.lua', 'BreakUpLargeNumbers(n)', 'BreakUpLargeNumbers(1)'),
    ('classes/Requirements.lua', 'CreateFrame("Frame")', 'CreateFrame("Fram")'),
    ('classes/Requirements.lua', 'return a.zone < b.zone', 'return a.zone > b.zone'),
    ('views/VendorList.lua', 'ns.Waypoint.Go(vendor, pick.decorID)', 'ns.Waypoint.Go(nil, pick.decorID)'),
    # round 11: pins the eleventh review found missing
    ('classes/Requirements.lua', 'self:UnregisterEvent(event)', 'self:UnregisterAllEvents()'),
    ('classes/Requirements.lua', 'elseif achievementIDs and achievementIDs[id] then', 'elseif achievementIDs[id] then'),
    ('classes/Scanner.lua', 'if foreign or how == "unconfirmed" and not zoneSaid then',
     'if foreign or how ~= "byTarget" and not zoneSaid then'),
    ('classes/Scanner.lua', '{ "SetAutoUpdateOnParamChanges", false }', '{ "SetAutoUpdateOnParamChanges", true }'),
    ('classes/Scanner.lua', '    s:SetResultsUpdatedCallback(onResults)\n', ''),
    ('classes/Requirements.lua', 'return current >= level and "ok" or "low", L.RENOWN:format(current)',
     'return current >= level - 1 and "ok" or "low", L.RENOWN:format(current)'),
    ('classes/Requirements.lua', '(ranks.currentLevel or 0) >= ranks.maxLevel', '(ranks.currentLevel or 0) >= ranks.maxLevel - 1'),
    # round 12: pins the twelfth review found missing
    ('classes/Scanner.lua', [('    { "SetAutoUpdateOnParamChanges", false },\n', ''),
                             ('    { "SetAllowedOutdoors", true },\n}',
                              '    { "SetAllowedOutdoors", true },\n    { "SetAutoUpdateOnParamChanges", false },\n}')], None),
    ('classes/Scanner.lua', 'return C_HousingCatalog ~= nil and', 'return C_HousingCatalog == nil and'),
    ('classes/Scanner.lua', 'find(name, 1, true)', 'find(name, 1, false)'),
    ('classes/Scanner.lua', 'if not info or info.entryType', 'if info.entryType'),
    ('classes/Scanner.lua', '        stats.other = stats.other + 1\n        return\n    end\n    local targetType',
     '        stats.other = stats.other + 1\n    end\n    local targetType'),
    ('classes/Scanner.lua', '        stats.loading = stats.loading + 1\n        return\n    end\n    if targetType',
     '        stats.loading = stats.loading + 1\n    end\n    if targetType'),
    ('classes/Scanner.lua', '        stats.other = stats.other + 1\n        return\n    end\n    local seller',
     '        stats.other = stats.other + 1\n    end\n    local seller'),
    ('classes/Scanner.lua', 'missing = 0, atVendor = 0,', 'missing = 1, atVendor = 0,'),
    ('classes/Scanner.lua', 'other = 0, loading = 0, failed = 0,\n', 'other = 0, loading = 1, failed = 0,\n'),
    ('classes/Scanner.lua', '    job = job + 1\n    local asked = job\n', '    local asked = job\n'),
    ('classes/Scanner.lua', 'searcher = searcher or newSearcher()', 'searcher = newSearcher()'),
    ('classes/Requirements.lua', 'if need.state ~= "ok" and not item.reason then\n                item.reason = L.REASON_FACTION',
     'if need.state ~= "ok" or not item.reason then\n                item.reason = L.REASON_FACTION'),
    ('classes/Requirements.lua', 'for reaction = 1, 8 do', 'for reaction = 1, 7 do'),
    ('classes/Requirements.lua', 't.hour * 100 + t.minute', 't.hour / 100 + t.minute'),
    ('classes/Requirements.lua', '((t.year * 100 + t.month)', '((t.year * 100 - t.month)'),
    ('classes/Requirements.lua', '        if a.name ~= b.name then return a.name < b.name end\n', ''),
    ('classes/Requirements.lua', 'return (a.name or "") < (b.name or "")', 'return (a.name and "") < (b.name or "")'),
    ('classes/Waypoint.lua', 'function Waypoint.Stop()\n    clicks = clicks + 1\n', 'function Waypoint.Stop()\n    clicks = clicks - 1\n'),
    ('classes/Waypoint.lua', '        clicks = clicks + 1\n        click = clicks\n', '        clicks = clicks - 1\n        click = clicks\n'),
    ('classes/Waypoint.lua', 'if ourTrack == decorID and C_ContentTracking', 'if ourTrack == decorID or C_ContentTracking'),
    ('classes/SourceText.lua', '        if first then return plain(', '        if true then return plain('),
    ('classes/SourceText.lua', '[235461] = true, ', ''),
    ('classes/SourceText.lua', '{ [324] = true, [1405] = true }', '{ [1405] = true }'),
    ('Core.lua', 'if stats.loading > 0 and rescans < RESCANS then', 'if stats.loading > 1 and rescans < RESCANS then'),
    ('Core.lua', 'local text = stats.loading > 0', 'local text = stats.loading > 1'),
    ('Core.lua', 'if not item.found then unread = unread + 1 end', 'if true then unread = unread + 1 end'),
    ('Core.lua', 'local s = stats or { entries = 0,', 'local s = stats or { entries = 1,'),
    ('Core.lua', 'L.DEBUG_LOOKUP:format(s.byTarget or 0,', 'L.DEBUG_LOOKUP:format(s.byTarget or 1,'),
    ('Core.lua', [('            if timer then timer:Cancel() end   -- one search can answer twice; keep one waiting search\n',
                   '            rescans = rescans + 1\n'
                   '            if timer then timer:Cancel() end   -- one search can answer twice; keep one waiting search\n'),
                  ('                rescans = rescans + 1   -- a try counts when it runs: a search that answers twice is one try\n',
                   '')], None),
    # vendors of the player's own faction: which one is listed, and the way there
    ('classes/Scanner.lua', 'if foreign or how == "unconfirmed" and not zoneSaid then', 'if how == "unconfirmed" and not zoneSaid then'),
    ('classes/Scanner.lua', 'if foreign or how == "unconfirmed" and not zoneSaid then', 'if foreign or how == "unconfirmed" then'),
    ('classes/Scanner.lua', 'if foreign or how == "unconfirmed" and not zoneSaid then', 'if foreign then'),
    ('classes/Scanner.lua', 'elseif foreign or zone == "" then', 'elseif zone == "" then'),
    ('classes/Scanner.lua', 'name, zone, moved = ownName, ownZone, true', 'name, zone, moved = ownName, zone, true'),
    ('classes/Scanner.lua', 'name, zone, moved = ownName, ownZone, true', 'name, zone, moved = name, ownZone, true'),
    ('classes/Scanner.lua', 'name, zone, moved = ownName, ownZone, true', 'name, zone = ownName, ownZone'),
    ('classes/Scanner.lua', 'moved    = moved, ', 'moved    = false, '),
    ('classes/Scanner.lua', 'place.side ~= UnitFactionGroup("player")', 'place.side ~= UnitFactionGroup("target")'),
    ('classes/Scanner.lua', 'local side = UnitFactionGroup("player")', 'local side = UnitFactionGroup("target")'),
    ('classes/Scanner.lua', 'local zoneSaid = zone ~= "" and (info', 'local zoneSaid = (info'),
    ('classes/Scanner.lua', ':lower():find(zone:lower(), 1, true)', ':find(zone, 1, true)'),
    ('classes/Scanner.lua', 'find(zone:lower(), 1, true)', 'find(zone:lower(), 1, false)'),
    ('classes/Scanner.lua', 'places[name:lower()] = {', 'places[name] = {'),
    ('classes/Scanner.lua', 'return places[zone:lower()]', 'return places[zone]'),
    ('classes/Scanner.lua', 'if name then places', 'if true then places'),
    ('classes/Scanner.lua', 'place and place.side == side and place.name or nil', 'place and place.name or nil'),
    ('classes/Scanner.lua', 'place and place.side == side and place.name or nil', 'place and place.side == side and zone or nil'),
    ('classes/Scanner.lua', '    [15524] = "Horde",      -- Razorwind Shores\n', ''),
    ('classes/Scanner.lua', '[809]   = "Alliance",', '[809]   = "Horde",'),
    ('classes/Scanner.lua', 'ns.Requirements.Fold(name) .. "\\n" .. zone', 'name .. "\\n" .. zone'),
    ('classes/SourceText.lua', 'if not (first and has(first, LOOT_JOURNAL_LEGENDARIES_SOURCE_QUEST)) then   -- a quest', 'if true then   -- a quest'),
    ('classes/SourceText.lua', 'while above > 0 and parts(lines[above]) == label do above = above - 1 end\n', '\n'),
    ('classes/SourceText.lua', 'while above > 0 and parts', 'while parts'),
    ('classes/SourceText.lua', 'if above > 0 then\n', 'if true then\n'),
    ('classes/SourceText.lua', 'parts((lines[above]:gsub("^|T.-|t", "")))', 'parts(lines[above])'),
    ('classes/SourceText.lua', 'wanted(plain(value))', 'wanted(value)'),
    ('classes/SourceText.lua', 'return plain(vendor), zone', 'return vendor, zone'),
    ('classes/Waypoint.lua', 'if zone == vendor.zone and fold(name) == fold(vendor.name) then', 'if fold(name) == fold(vendor.name) then'),
    ('classes/Waypoint.lua', 'if zone == vendor.zone and fold(name) == fold(vendor.name) then', 'if zone == vendor.zone and name == vendor.name then'),
    ('classes/Waypoint.lua', 'if zone == vendor.zone and fold(name) == fold(vendor.name) then', 'if zone == vendor.zone then'),
    ('classes/Waypoint.lua', 'return spot[1], spot[2] / 100, spot[3] / 100', 'return spot[1], spot[2], spot[3]'),
    ('classes/Waypoint.lua', 'local info = spot and C_HousingCatalog', 'local info = C_HousingCatalog'),
    ('classes/Waypoint.lua', '        if info then\n            local name, zone', '        if true then\n            local name, zone'),
    ('classes/Waypoint.lua', 'local side = UnitFactionGroup("player")', 'local side = "Horde"'),
    ('classes/Waypoint.lua', '{ 81,    Horde = { 2351, 54.1, 59.1 }', '{ 81,    Horde = { 2352, 54.1, 59.1 }'),
    ('classes/Waypoint.lua', 'if x and map and map ~= mapID then', 'if false then'),
    ('classes/Waypoint.lua', 'if x and map and map ~= mapID then', 'if map and map ~= mapID then'),
    ('classes/Waypoint.lua', 'if x and map and map ~= mapID then', 'if x and map ~= mapID then'),
    ('classes/Waypoint.lua', 'if x and map and map ~= mapID then', 'if x and map then'),
    ('classes/Waypoint.lua', '    if not x then mapID, x, y = map, mapX, mapY end\n', ''),
    ('classes/Waypoint.lua', 'if not x then mapID, x, y = map, mapX, mapY end', 'if map then mapID, x, y = map, mapX, mapY end'),
    ('classes/Waypoint.lua', 'function Waypoint.GoToSpot(vendor)\n    Waypoint.Stop()\n', 'function Waypoint.GoToSpot(vendor)\n'),
    ('classes/Waypoint.lua', 'function Waypoint.GoToSpot(vendor)\n    Waypoint.Stop()\n',
     'function Waypoint.GoToSpot(vendor)\n    letGo()\n    dropTomTom()\n'),
    ('classes/Waypoint.lua', 'elseif TomTom and TomTom.AddWaypoint then', 'elseif TomTom then'),
    ('classes/Waypoint.lua', 'elseif TomTom and TomTom.AddWaypoint then', 'elseif TomTom.AddWaypoint then'),
    ('classes/Waypoint.lua', 'place(vendor), x * 100, y * 100', 'place(vendor), x, y'),
    ('classes/Waypoint.lua', 'ns.Print(L.NOT_SENT:format(place(vendor)))', 'ns.Print(L.GUIDE_SET:format(place(vendor)))'),
    ('views/VendorList.lua', 'if not item.reason and not item.moved then', 'if not item.reason then'),
    ('views/VendorList.lua', ' else ns.Waypoint.GoToSpot(vendor) end', ' end'),
    ('views/VendorList.lua', 'if pick then ns.Waypoint.Go(vendor, pick.decorID) else ns.Waypoint.GoToSpot(vendor) end',
     'ns.Waypoint.GoToSpot(vendor)'),
]


def run_tests(folder):
    """Runs the tests in folder: whether they are red, and their last line."""
    try:
        result = subprocess.run([sys.executable, str(folder / "tests" / "run.py")], capture_output=True,
                                text=True, encoding="utf-8", timeout=60)
    except subprocess.TimeoutExpired:   # a fault that loops forever is caught too
        return True, "timed out"
    last = result.stdout.strip().splitlines()[-1] if result.stdout.strip() else result.stderr.strip()[-200:]
    return result.returncode != 0, last


def main():
    source, work = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
    red, last = run_tests(source)
    if red:   # red before any fault, every fault would count as caught
        print(f"the tests are red before any fault is planted: {last}")
        return 2
    survivors = 0
    for number, (name, old, new) in enumerate(MUTANTS, 1):
        copy = work / "mutant"
        if copy.exists():
            shutil.rmtree(copy)
        shutil.copytree(source, copy)
        path = copy / name
        text = path.read_text(encoding="utf-8")
        for part_old, part_new in (old if isinstance(old, list) else [(old, new)]):
            assert text.count(part_old) == 1, f"mutant {number}: pattern not found once in {name}"
            text = text.replace(part_old, part_new)
        path.write_text(text, encoding="utf-8", newline="\n")
        red, last = run_tests(copy)
        survivors += not red
        print(f"{'red ' if red else 'GREEN'} {number:2} {name}: {last}")
    print(f"\n{len(MUTANTS) - survivors} of {len(MUTANTS)} mutants caught")
    return 1 if survivors else 0


if __name__ == "__main__":
    sys.exit(main())
