# Housing Vendors

Housing Vendors is an add-on for World of Warcraft Retail. It shows which vendors still sell decor
(furniture and other items for your house) that you do not own yet, and it points you to them.

Before it sends you to a vendor, it checks what the decor's catalog text names:
enough of the special currencies and items the decor costs, the reputation the vendor asks for and the
achievements the decor needs, and for holiday vendors that their holiday runs. Gold is not checked. What
it cannot check, such as a quest or a Timewalking vendor, gets no waypoint. A vendor may ask for more than
the text names; see the known gaps in [How it works](how-it-works.md).

| Page | What you find there |
| --- | --- |
| [Installation](installation.md) | what you need, installing, updating, removing |
| [Usage](usage.md) | opening the list, reading it, setting a waypoint, the slash commands |
| [How it works](how-it-works.md) | where the data comes from, what is checked, known gaps |
| [Troubleshooting](troubleshooting.md) | every message of the add-on, its cause and what to do |
| [Development](development.md) | folders, tests, languages, version number, decisions |

**Status:** version 0.0.1.0. In the game, only the list has been seen at work so far; the waypoints are not
confirmed there yet.
There are no settings, and the add-on saves no files.
