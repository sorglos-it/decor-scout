"""Runs the add-on's tests outside the game with Lua 5.1 (lupa).

    python apps/desktop/tests/run.py

First the static checks: TOC against the files on disk, TOC version
against VERSION, the five language files against each other and
against the texts the code uses; in each client language its garrison
building line, the faction names its texts write with an article, and
the add-on's name in the TOC; the function the TOC names for the
add-on button next to the minimap.
Then every case of every tests/test_*.lua, each in a fresh Lua state:
wow-stub.lua, the add-on files in TOC order, then the test file.
"""
import locale
import pathlib
import re
import sys

from lupa import lua51

# The game's Lua leaves every byte above 127 alone in lower(), %s, %p and %c, as the C locale
# does; Python starts in the system's locale, where Windows changes them (e.g. lower("\195")).
locale.setlocale(locale.LC_ALL, "C")

TESTS = pathlib.Path(__file__).resolve().parent
APP = TESTS.parent
ADDON = "decor-scout"
LOCALES = ["enUS", "deDE", "frFR", "itIT", "esES"]
# The garrison building line as the game writes it in each language (12.1.7, item 284602 = decor 28449,
# Ayada's Candillusions).
BUILDING_LINES = {
    "enUS": "|cFFFFD200Building: |rEnchanter's Study",
    "deDE": "|cFFFFD200Geb\u00e4ude: |rVerzauberungsatelier",
    "frFR": "|cFFFFD200B\u00e2timent\u00a0: |rcabinet d\u2019enchanteur",
    "itIT": "|cFFFFD200Edificio: |rStudio d'Incantamento",
    "esES": "|cFFFFD200Edificio: |rEstudio de Encantamiento",
}
# Faction names the game's texts write with an article their reputation list leaves out (12.1.7):
# as the text writes them, as the list does.
ARTICLE_NAMES = {
    "enUS": [("The Golden Lotus", "Golden Lotus")],
    "frFR": [("Les Souffrenuit", "Souffrenuit"), ("le Lotus dor\u00e9", "Lotus dor\u00e9")],
    "esES": [("El Loto Dorado", "Loto Dorado"), ("Los Defensores del Honor", "Defensores del Honor")],
}
# printf specifiers; "%%" is removed before matching
SPEC = re.compile(r"%[-+ #0]*\d*(?:\.\d+)?[sdifgxXqc]")

RUN_CHUNK = """function(code, name, ns)
    local chunk, err = loadstring(code, "@" .. name)
    if not chunk then error(err, 0) end
    return chunk("decor-scout", ns)
end"""
PCALL = "function(fn) local ok, err = pcall(fn) return ok, err ~= nil and tostring(err) or nil end"

failures = []


def check(condition, message):
    if not condition:
        failures.append(message)


def read(path):
    return path.read_text(encoding="utf-8")


def toc_files():
    toc = read(APP / f"{ADDON}.toc")
    lines = [line.strip() for line in toc.splitlines()]
    return toc, [line.replace("\\", "/") for line in lines if line and not line.startswith("#")]


def new_state(locale="enUS"):
    lua = lua51.LuaRuntime(unpack_returned_tuples=True)
    lua.execute(read(TESTS / "wow-stub.lua"))
    lua.execute(f'GetLocale = function() return "{locale}" end')
    return lua, lua.eval(RUN_CHUNK), lua.table()


def texts(lang_file, client_locale):
    """The texts a language file adds when the game runs in client_locale."""
    _, run, ns = new_state(client_locale)
    run(read(APP / "classes/Locale.lua"), "classes/Locale.lua", ns)
    run(read(APP / lang_file), lang_file, ns)
    return dict(ns.L.items())


def building_lines(files):
    """In each client language, its garrison building line is a need that cannot be checked."""
    for locale, line in BUILDING_LINES.items():
        _, run, ns = new_state(locale)
        for name in files:
            run(read(APP / name), name, ns)
        offer = ns.SourceText.Offer(line + "|n|cFFFFD200Cost: |r3|Hitem:119293|h|T1:0|t|h", "", "")
        check(len(offer.unchecked) == 1, f"{locale}: its building line is not read as a need ({len(offer.unchecked)})")


def article_names(files):
    """In each client language, a faction name its texts write with an article is found without it."""
    for locale, names in ARTICLE_NAMES.items():
        lua, run, ns = new_state(locale)
        for name in files:
            run(read(APP / name), name, ns)
        lua.globals().listed = lua.table_from([written for _, written in names])
        lua.execute(
            'FACTION_STANDING_LABEL6 = "Honored"\n'
            "C_GossipInfo = { GetFriendshipReputation = function() return { friendshipFactionID = 0 } end }\n"
            "C_Reputation = { GetFactionDataByID = function(id)\n"
            "    if listed[id] then return { factionID = id, name = listed[id], reaction = 8 } end\n"
            "end }"
        )
        for said, written in names:
            state = ns.Requirements.Faction(lua.table_from({"name": said, "standing": "Honored"}))[0]
            check(state == "ok", f"{locale}: {said} is not found as {written} ({state})")


def compartment(toc, files):
    """The function the TOC names for the add-on button next to the minimap exists once loaded."""
    found = re.search(r"^## AddonCompartmentFunc: *(\S+) *$", toc, re.M)
    lua, run, ns = new_state()
    for name in files:
        run(read(APP / name), name, ns)
    kind = lua.eval("function(name) return type(_G[name]) end")(found.group(1)) if found else None
    check(kind == "function", f"TOC AddonCompartmentFunc {found and found.group(1)}: {kind}, not a function")


def titles(toc):
    """In each client language, the TOC names the add-on as its window and its chat lines do."""
    english = texts("lang/enUS.lua", "enUS")["TITLE"]
    base = re.search(r"^## Title: *(.+?) *$", toc, re.M)
    base = base and base.group(1)
    check(base == english, f"TOC Title {base!r} differs from TITLE {english!r}")
    for locale in LOCALES[1:] + ["esMX"]:
        own = texts(f"lang/{'esES' if locale == 'esMX' else locale}.lua", locale).get("TITLE", english)
        found = re.search(rf"^## Title-{locale}: *(.+?) *$", toc, re.M)
        shown = found.group(1) if found else base
        check(shown == own, f"TOC Title-{locale} {shown!r} differs from its TITLE {own!r}")


def static_checks(toc, files):
    for name in files:
        check((APP / name).is_file(), f"TOC lists a missing file: {name}")
    on_disk = [p.relative_to(APP).as_posix() for folder in ("classes", "views", "lang") for p in (APP / folder).glob("*.lua")]
    for name in on_disk + ["Core.lua"]:
        check(name in files, f"file not loaded by the TOC: {name}")
    for name in files + [f"{ADDON}.toc"]:
        check(not (APP / name).read_bytes().startswith(b"\xef\xbb\xbf"), f"byte order mark in {name}")

    version = read(APP / "VERSION").strip()
    found = re.search(r"^## Version: *(.+?) *$", toc, re.M)
    check(found and found.group(1) == version, f"TOC version {found and found.group(1)} differs from VERSION {version}")
    game = int(re.search(r"^## Interface: *(\d+)", toc, re.M).group(1))   # the newest one comes first
    game = f"{game // 10000}.{game // 100 % 100}.{game % 100}."
    check(version.startswith(game), f"VERSION {version} does not start with the version of the game, {game}")

    english = texts("lang/enUS.lua", "enUS")
    check(len(english) > 0, "lang/enUS.lua added no texts")
    for locale in LOCALES[1:]:
        own = texts(f"lang/{locale}.lua", locale)
        check(set(own) == set(english), f"{locale}: keys differ, missing {sorted(set(english) - set(own))}, extra {sorted(set(own) - set(english))}")
        for key in set(own) & set(english):
            want, got = SPEC.findall(english[key].replace("%%", "")), SPEC.findall(own[key].replace("%%", ""))
            check(want == got, f"{locale}.{key}: placeholders {got} instead of {want}")
        check(not texts(f"lang/{locale}.lua", "enUS"), f"{locale}: loads in an English client")
    check(texts("lang/esES.lua", "esMX"), "esES: does not load in a Mexican Spanish client")
    building_lines(files)
    article_names(files)
    compartment(toc, files)
    titles(toc)

    used = set()
    for name in files:
        if not name.startswith("lang/"):
            used |= set(re.findall(r"\bL\.([A-Z_]+)", read(APP / name)))
    # the words for a hidden quest are looked up by its number
    hidden = re.findall(r'"quest", ([\d, ]+)', read(APP / "classes/VendorNeeds.lua"))
    used |= {f"QUEST_{number}" for numbers in hidden for number in re.findall(r"\d+", numbers)} & set(english)
    # and the name of a vendor no text names by the vendor's
    used |= {f"VENDOR_{number}" for number in re.findall(r"\bnpc = (\d+)", read(APP / "classes/VendorSpots.lua"))}
    check(not used - set(english), f"texts used but not in enUS: {sorted(used - set(english))}")
    check(not set(english) - used, f"texts in enUS nobody uses: {sorted(set(english) - used)}")


def run_cases(files):
    passed = 0
    for test_file in sorted(TESTS.glob("test_*.lua")):
        label = test_file.relative_to(APP).as_posix()

        def fresh():
            lua, run, ns = new_state()
            for name in files:
                run(read(APP / name), name, ns)
            run(read(test_file), label, ns)
            return lua

        try:
            count = len(fresh().globals().cases)
        except Exception as error:  # a test file that does not even load
            failures.append(f"{label}: {error}")
            print(f"FAIL  {label}: {error}")
            continue
        for index in range(1, count + 1):
            lua = fresh()
            case = lua.globals().cases[index]
            success, error = lua.eval(PCALL)(case.fn)
            if success:
                passed += 1
                print(f"ok    {label}: {case.name}")
            else:
                failures.append(f"{label}: {case.name}: {error}")
                print(f"FAIL  {label}: {case.name}: {error}")
    return passed


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    toc, files = toc_files()
    static_checks(toc, files)
    static_failures = len(failures)
    passed = run_cases(files)
    for failure in failures[:static_failures]:
        print(f"FAIL  {failure}")
    print(f"\n{passed} passed, {len(failures)} failed")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
