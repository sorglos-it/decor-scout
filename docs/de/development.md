# Entwicklung

## Ordner

| Pfad | Inhalt |
| --- | --- |
| `apps/desktop/decor-scout.toc` | was das Spiel lädt, in dieser Reihenfolge |
| `apps/desktop/VERSION` | die Versionsnummer, dieselbe wie `## Version` in der TOC |
| `apps/desktop/Core.lua` | Chatbefehl, wann gesucht wird |
| `apps/desktop/classes/Locale.lua` | Textzugriff; fehlt ein Text, gilt der englische |
| `apps/desktop/classes/SourceText.lua` | liest die Händler, ihre Preise und ihre Bedingungen aus dem Quellentext des Katalogs |
| `apps/desktop/classes/VendorNeeds.lua` | was Händler für eine Dekoration über deren Text hinaus verlangen; nur Daten, der Dateikopf erklärt sie |
| `apps/desktop/classes/VendorSpots.lua` | wo die Händler stehen und was die Texte nicht über sie sagen; nur Daten, der Dateikopf erklärt sie |
| `apps/desktop/classes/Requirements.lua` | Prüfung von Währung, Gegenstand, Quest, Ruf, Erfolg und Klasse, Reihenfolge der Liste |
| `apps/desktop/classes/Scanner.lua` | Katalogsuche, die Händler jeder Dekoration, die Orte, an denen nur eine Fraktion einkauft, Gruppierung nach Händler |
| `apps/desktop/classes/Waypoint.lua` | der Weg zu einem Händler: lässt eine Dekoration verfolgen und richtet die Navigation des Spiels auf sie, oder nimmt die Stelle aus `VendorSpots.lua`; dazu ein TomTom-Wegpunkt, wenn TomTom installiert ist |
| `apps/desktop/views/VendorList.lua` | das Fenster, die Zeilen und der Tooltip |
| `apps/desktop/views/TrackerEntry.lua` | der Eintrag unter der Questzielverfolgung des Spiels für einen Händler, zu dem das Spiel nicht führt |
| `apps/desktop/lang/` | Texte auf Englisch, Deutsch, Französisch, Italienisch und Spanisch |
| `apps/desktop/tests/` | Offline-Tests und `mutate.py`, das Fehler einbaut; wird nicht ins Spiel kopiert |
| `tools/install.ps1` | kopiert das Addon ins Spiel |
| `tools/icons/logo.py` | zeichnet `assets/logo.png`, das Bild der Projektseite (braucht `python -m pip install pillow`) |
| `docs/curseforge.md` | der Text der Projektseite auf CurseForge, auf Englisch und Deutsch |
| `.github/workflows/release.yml` | lädt eine Version zu CurseForge und GitHub hoch, sobald ihr Tag gepusht wird |
| `.pkgmeta` | was in die ZIP-Datei dieses Uploads kommt |

## Tests

Sie laufen ohne das Spiel, auf Lua 5.1 über Python. Einmalig:

```powershell
python -m pip install lupa
```

Danach aus dem Ordner des Repositorys:

```powershell
python apps\desktop\tests\run.py
```

`run.py` prüft zuerst die Dateien:

- jede Datei in der TOC gibt es, und jede Datei des Addons steht in der TOC,
- keine Datei beginnt mit einem Byte Order Mark,
- `## Version` in der TOC ist gleich `VERSION` und beginnt mit der neuesten Spielversion unter `## Interface`,
- alle fünf Sprachdateien haben dieselben Schlüssel und dieselben Platzhalter (`%d`, `%s`) in derselben
  Reihenfolge,
- jede Sprachdatei außer der englischen bleibt in einem englischen Client stumm; die spanische lädt auch bei
  `esMX`,
- jeden Text, den der Code benutzt, gibt es auf Englisch, und jeder englische Text wird benutzt; der Name
  einer verborgenen Quest (`QUEST_<number>`) gilt als benutzt, wenn `VendorNeeds.lua` ihre Nummer enthält, der
  Name eines Händlers, den kein Text nennt (`VENDOR_<number>`), wenn `VendorSpots.lua` sie enthält,
- in jeder Sprache des Clients macht das Gebäudewort der Sprachdatei aus der Zeile zum Garnisonsgebäude in
  dieser Sprache eine Bedingung, die nicht prüfbar ist,
- auf Englisch, Französisch und Spanisch werden die Fraktionsnamen, die die Texte des Spiels mit einem Artikel
  schreiben, den die Rufliste weglässt, ohne ihn gefunden,
- die Funktion, die die TOC für den Addon-Knopf neben der Minikarte nennt, gibt es,
- die TOC nennt das Addon in jeder Sprache des Clients so wie sein Fenster (`## Title`, `## Title-deDE` und so
  weiter).

Danach führt es jeden Fall in `tests/test_*.lua` aus, jeden in einem frischen Lua-Zustand mit `wow-stub.lua`
(einem kleinen Ersatz für das Spiel), den Dateien des Addons in der Reihenfolge der TOC und der Testdatei;
eine Testdatei, die nicht einmal lädt, zählt als ein Fehlschlag und wird mit ihrem Fehler ausgegeben. Lua
läuft mit der C-Locale, wie im Spiel: Bytes über 127 sind keine Buchstaben, Leerzeichen oder Satzzeichen
(Windows würde sie in `lower()` und `%s` verändern). Beim Fenster wird offline getestet, was ein Klick bewirkt
und was der Tooltip einer Zeile sagt, nicht, wie es aussieht; beim Eintrag unter der Questzielverfolgung seine
Texte, woran er verankert ist, was ein Klick darauf bewirkt und wann er verschwindet, nicht, wie er aussieht.

In eine Kopie des Codes wurden Fehler eingebaut, immer einer auf einmal, und die Tests haben jeden gefunden.
Sie stehen in `tests/mutate.py`. Führt diese Datei aus einer lokalen Kopie von `apps/desktop` aus:
`python tests/mutate.py <that copy> <empty work folder>`. Zuerst laufen die Tests mit dieser Kopie, so wie sie
ist; sind sie rot, bricht das Skript ab. Dann baut es jeden Fehler in eine frische Kopie unter dem
Arbeitsordner ein und führt dort die Tests aus.

## Die zwei Datendateien

`VendorSpots.lua` sagt, wo die Händler stehen und was die Texte weglassen, `VendorNeeds.lua`, was die Händler
verlangen. Beides kann ein Addon im Spiel nicht auslesen, deshalb haben Skripte außerhalb dieses Repositorys
beide Dateien erstellt, und zwar aus:

- den eigenen Tabellen des Spiels von 12.1.7 (Build 71401), wie wago.tools sie zeigt: die Dekorationen und
  ihre Texte in fünf Sprachen, die Händler, die die Verfolgung kennt, und ihre Stellen
  (`CollectableSourceVendor`, `CollectableSourceVendorSparse`, mit `UiMapAssignment` in Kartenprozent
  umgerechnet) und die Bedingungen (`PlayerCondition`, `ModifierTree`, die Tabellen zu Ruhm und Freundschaft),
- Wowhead: den Seiten der Händler mit ihren Stellen, Waren, Bedingungen, Namen und den Kommentaren der Spieler
  sowie der Dekorationsgalerie,
- den Daten des Addons AllTheThings, zum Vergleichen und um Bedingungen zu finden, die in den anderen Quellen
  fehlen.

Eine Stelle ist die des Spiels, wenn dessen Tabelle eine hat (180 von 288 Stellen), sonst die von der Seite
des Händlers (65) oder aus der Galerie (12); 31 sind von Hand gesetzt, die meisten davon an Orten mit mehreren
Stockwerken und bei Händlern, die kein Text nennt. Wo sich die Stelle des Spiels mit der von der Seite
vergleichen lässt, liegen 132 von 134 höchstens 1 Prozent auseinander; von den anderen beiden Händlern läuft
einer auf und ab. Kein Händler wurde dafür besucht.

Geprüft mit einem Ersatz für das Spiel, mit den Daten von 12.1.7, in fünf Sprachen und für beide Fraktionen:
Die Listen sind gleich bis auf einen Händler auf Französisch (siehe „Bekannte Lücken“ in [So funktioniert
es](how-it-works.md)), niemand an einem Ort der anderen Fraktion steht in der Liste, zu jedem Händler außer
einem gibt es einen Weg, und 899 Dekorationen sind für einen Charakter gesperrt, der nichts erledigt hat, und
frei für einen, der alles erledigt hat.

Erstellt beide Dateien neu, wenn eine Spielversion Dekorationen mitbringt. Bis dahin liest das Addon solche
Dekorationen nur aus ihrem Text.

## Texte und Sprachen

Im Code steht kein Text. Jeder Text hat einen Schlüssel in `lang/enUS.lua` und denselben Schlüssel in den
anderen vier Dateien. Spielbegriffe richten sich in jeder Sprache nach Blizzards eigenen Wörtern (zum Beispiel
Decor, Dekoration, Adorno, Decorazione, Élément de décoration), ebenso die Anrede der Spieler: deutsch `Ihr`,
französisch `vous`, italienisch `tu`, spanisch `tú`. Fehlt ein Schlüssel oder passt ein Platzhalter nicht,
brechen die Tests ab.

## Versionsnummer

Vier Teile, zum Beispiel `12.1.7.2`. Die ersten drei sind die Version des Spiels, für die das Addon gemacht
ist, und zwar die neueste unter `## Interface` in der TOC. Nur der letzte Teil zählt die Versionen des Addons;
bei einer neuen Version des Spiels beginnt er wieder bei 0. `VERSION` und `## Version` in der TOC müssen
gleich sein. Die Tests prüfen beides. Bis 0.1.3.0 hatte das Addon eigene Nummern.

## Release

1. Zählt den letzten Teil der Version hoch, tragt sie in `CHANGELOG.md` ein und führt die Tests aus.
2. Erstellt die deutschen, spanischen, französischen und italienischen Seiten von `docs/` aus den englischen.
3. Committet und pusht, dann pusht aus dem Ordner des Repositorys den Tag der Version:

   ```powershell
   git tag "v$(Get-Content apps\desktop\VERSION)"
   git push origin "v$(Get-Content apps\desktop\VERSION)"
   ```

Den Rest erledigt GitHub, wie es in `.github/workflows/release.yml` steht: Es führt die Tests aus, bricht ab,
wenn der Tag nicht die Version aus `VERSION` nennt, packt die ZIP-Datei mit dem [Packager von
BigWigs](https://github.com/BigWigsMods/packager), lädt sie zu CurseForge hoch und erstellt das GitHub-Release
mit derselben ZIP-Datei. CurseForge prüft jede Datei, bevor Spieler sie bekommen.

| Teil des Uploads | Kommt aus |
| --- | --- |
| die ZIP-Datei: der Ordner `decor-scout` mit dem Addon und der Lizenz | `.pkgmeta` |
| was neu ist | `CHANGELOG.md` |
| Spielversionen | `## Interface` in der TOC |
| TomTom als optionale Abhängigkeit | `.pkgmeta` |

Um es auszuprobieren, ohne etwas hochzuladen, wählt auf GitHub **Actions**, **Release**, **Run workflow**.

Der Upload braucht in den Einstellungen des Repositorys auf GitHub eine Umgebung (Environment) `curseforge`
mit zwei Secrets: `CF_API_TOKEN`, ein [API-Token](https://authors.curseforge.com/#/settings/api-tokens) des
Projektinhabers auf CurseForge, und `CF_PROJECT_ID`, die Nummer des Projekts dort.

Was auf der Projektseite steht, von Hand eingetragen:

| Feld | Wert |
| --- | --- |
| Name | Decor Scout |
| Kurzbeschreibung | Shows which vendors still have housing decor for you, what you need before they sell it, and how to get there. |
| Beschreibung | der ganze Inhalt von `docs/curseforge.md`, als Markdown |
| Klasse | Addons |
| Hauptkategorie, weitere Kategorie | Housing, Map & Minimap |
| Lizenz | MIT |
| Logo | `assets/logo.png` |

## Entscheidungen

| Entscheidung | Grund |
| --- | --- |
| wer eine Dekoration verkauft, wird im Spiel aus ihrem Text gelesen; die eigenen Listen des Addons enthalten nur, was das Spiel nicht sagt | die Texte gibt es in jeder Sprache, und sie sind immer aktuell |
| was ein Händler über den Text der Dekoration hinaus verlangt, kommt aus `VendorNeeds.lua` | von einem Spieler gemeldet: Die Liste schickte Spieler zu Händler Caerel wegen eines Emblems, das er erst nach einer Quest verkauft, und zu Caydori Sternenlicht, zu der nur Mönche kommen; beides steht in keinem der Texte, und keine Antwort des Spiels nennt die Bedingung eines Händlers. Was der Text der Dekoration selbst nennt und das Addon vergleichen kann, ist weggelassen. Nachteil: Dekorationen aus einem späteren Patch werden nur aus ihrem Text gelesen, bis die Datei neu erstellt ist |
| eine Quest zählt nur, wenn dieser Charakter sie abgeschlossen hat | von den 172 Questbedingungen, die die Tabellen des Spiels für Dekorationen enthalten, sind 147 als gültig für den ganzen Account gekennzeichnet, und `IsQuestFlaggedCompletedOnAccount` sagt dann Ja. Trotzdem berichten Spieler von Dezember 2025 bis Mai 2026, dass Händler nicht verkaufen, und Gamemaster nennen es einen Fehler; andere konnten kaufen. Umsonst hingeschickt zu werden ist genau das, worüber sich der Nutzer beschwert hat, deshalb nennt der Grund stattdessen den anderen Charakter. Nachteil: Wo der Händler verkaufen würde, sagt das Addon Nein. Eine Quest zählt für den Account (`account` in `VendorNeeds.lua`): Sie öffnet den Ort des Händlers, egal welcher Charakter sie abgeschlossen hat |
| ein Händler, der für eine Klasse verborgen ist, sperrt für diese Klasse | Val'zuun ist für Schurken verschwunden, wie Spieler von Dezember 2025 bis Dezember 2026 berichten; einer von ihnen sieht ihn noch mit einem von mehreren Schurken. `notclass` in `VendorNeeds.lua` |
| die Liste wird 2 Sekunden nach einer Suche noch einmal angezeigt | das Spiel schickt den Namen einer Quest erst, nachdem danach gefragt wurde; bis dahin zeigt der Grund die Nummer der Quest |
| Händler, die nur die andere Fraktion bedienen, werden weggelassen: neun Orte über ihre Gebietsnummer in `Scanner.lua`, einzelne Händler anderswo über `side` in `VendorSpots.lua`; Dekorationen, die nur sie verkaufen, zählen als anderswo | von einem Spieler gemeldet: Die Liste mischte die Händler der Klingenschluchtküste und der Gründerspitze. Das Spiel kann das dort nicht entscheiden: Seine Tabelle kennzeichnet fast alle Händler beider Zonen für beide Fraktionen. Die Namen der Orte kommen vom Spiel (`C_Map.GetAreaInfo`). `C_Housing.DoesFactionMatchNeighborhood` hilft nicht: Es fragt nach einer Nachbarschaft, nicht nach einem Händler oder einer Zone |
| eine Dekoration steht bei jedem Händler, den ihr Text nennt; die Verfolgung des Spiels zählt nur, wenn der Text niemanden nennt | von einem Spieler gemeldet: Es fehlten Händler. Die Liste nahm den einen Händler, den die Verfolgung für eine Dekoration nennt, und bei 227 Dekorationen, deren Text einen nennt, nennt sie keinen. Mit den Daten von 12.1.7 sieht ein Charakter ohne jede Dekoration jetzt 242 statt 170 Händler als Horde und 250 statt 182 als Allianz. Die Verfolgung nennt auch Besucher und Testhändler, zum Beispiel T.J. Klingeltasche in den Toren von Eisenschmiede, und für eine Dekoration ein Kind, das nichts verkauft. Gefragt wird sie trotzdem für jede Dekoration: Der Klick muss wissen, wohin das Spiel führt |
| Dekorationen, die der Spieler besitzt, bleiben mit Namen bei ihren Händlern, und die Statuszeile zählt die Händler, bei denen nichts fehlt | von einem Spieler gemeldet: Eine Dekoration, die Sammler Xorik verkauft, fehlte in der Liste. Höchstwahrscheinlich besaß der Spieler sie schon: Das Spiel gibt sie für eine Quest, auch für eine, die lange her ist. In 12.1.7 gilt das für 262 Dekorationen, und 260 davon verkaufen auch Händler; die Liste ließ sie weg, ohne ein Wort zu sagen. Für die Namen fragt die Suche nach dem ganzen Katalog, nicht mehr nur nach dem, was der Filter des Spiels nicht gesammelt nennt. Händler, bei denen nichts fehlt, bekommen keine Zeilen, denn die Liste ist zum Einkaufen da |
| der Weg zu einem Händler, zu dem das Spiel nicht führt, kommt aus `VendorSpots.lua`, ohne Verfolgung | eine Dekoration zu verfolgen führt zu dem einen Händler, den das Spiel für sie nennt. Eine Zeile der Datei enthält Dekorationen, keine Namen: `decor, n` ist der n-te Händler, den der Text dieser Dekoration nennt, und das gilt in jeder Sprache. Nachteil: Versetzt ein Patch einen solchen Händler oder bringt er einen neuen, braucht es eine neue Datei |
| ein solcher Händler bekommt einen eigenen Eintrag des Addons unter der Questzielverfolgung des Spiels | von einem Spieler gemeldet: Nach einem solchen Klick stand nichts mehr unter den Quests. Eine Dekoration des Händlers zu verfolgen ist kein Ausweg: Mit den Daten von 12.1.7 würde die Questzielverfolgung bei 26 Händlern als Horde und 35 als Allianz einen anderen Händler, einen anderen Ort oder keinen nennen, und bei 56 und 55 kennt sie überhaupt keine Dekoration. Der Eintrag ist kein Modul der Questzielverfolgung: Das Spiel aktualisiert ihre Module in einem Durchlauf mit den Quests, und Code eines Addons in diesem Durchlauf kann im Kampf die Knöpfe für Questgegenstände sperren. Deshalb folgt er ihr nur, über ihren Hintergrund und über Hooks auf `OnShow`, `OnHide`, `SetCollapsed` und `UpdateSystem`. Ist sie leer, übernimmt der Eintrag stattdessen den Anker der rechten Spalte des Spiels: Das Spiel platziert die Questzielverfolgung erst, wenn sie sich füllt, und eine leere Spalte hat keine Breite, an der man etwas aufhängen könnte. Nachteil: Unter einer Questzielverfolgung, die die Höhe des Bildschirms füllt, ist er nicht zu sehen |
| ein Klick auf diesen Eintrag ist ein Klick auf seinen Händler im Fenster | von einem Spieler gemeldet: Der Eintrag ließ sich nicht anklicken. In der Liste des Spiels öffnet der Name die Karte, und die Markierung daneben führt hin; hier führen beide hin, denn eine zweite Bedeutung müsste man erklären |
| ohne TomTom wird eine solche Stelle zu einer Markierung auf der Karte des Spiels; der Chat nennt sie nur, wenn die Karte keine Markierung annimmt | die Navigation des Spiels führt zu seiner Markierung. Nachteil: Das Spiel kennt nur eine Markierung, deshalb ersetzt die des Addons die des Spielers; dass das Spiel dorthin führt, ist nicht getestet |
| Händler, die kein Text nennt, haben ihre Namen in den Sprachdateien (`VENDOR_<number>`) | keine Antwort des Spiels gibt einem Addon den Namen einer Kreatur, der es noch nicht begegnet ist |
| das Addon heißt Decor Scout und öffnet sich mit `/decorscout`; sein Ordner und dieses Repository heißen `decor-scout` | auf CurseForge gibt es schon ein Housing Vendor, das sich mit `/hv` öffnet, und ein Decor Vendor, dessen Name vollständig im früheren Namen dieses Addons steckte, Missing Decor Vendors. CurseForge will Namen, die sich unterscheiden, und bei zwei Addons mit demselben Befehl nimmt das Spiel irgendeines. Der Name ist in jeder Sprache gleich, im Fenster wie auf der Projektseite; bis 0.1.2.1 hatten die anderen vier Sprachen eigene Titel. `/hv`, der erste Befehl, funktioniert noch, aber jedes andere Addon, das ihn hat, bekommt ihn: `Core.lua` setzt ihn in `hash_SlashCmdList` des Spiels, wo die anderen ihn überschreiben. Der Ordner folgt dem Namen, weil die Fehlermeldungen des Spiels den Ordner zeigen; bis 0.1.2.0 hieß er `housing-vendors` |
| Gold wird nicht geprüft | Wunsch des Nutzers; an Gold scheitert es selten |
| eine Bedingung oder ein Preis, der nicht prüfbar ist, gilt als nicht erfüllt | im Zweifel die sichere Seite: Die Liste sagt Nein, und der Spieler kann trotzdem hingehen und nachsehen |
| ein Klick führt zu jedem Händler der Liste, auch wenn man dort nichts kaufen kann; der Chat nennt dann den ersten Grund | Wunsch des Nutzers, der auch keinen Satz wollte, der das sagt; die Zeile und der Tooltip nennen schon vor dem Klick, was fehlt |
| ein Klick prüft noch einmal | Währungen, Gegenstände, Ruf, Erfolge und Feiertage können sich nach der Suche ändern |
| gesucht wird nur, solange das Fenster offen ist | keine Last für das Spiel, wenn niemand hinsieht |
| keine laufende Aktualisierung bei offenem Fenster, keine gespeicherte Fensterposition | nicht verlangt; das Fenster öffnen oder **Neu suchen** zeigt den aktuellen Stand |
| fehlende Händlerdaten werden mit einem Timer noch einmal abgefragt (2 Sekunden, 3-mal) | funktioniert, ohne zu wissen, welches Spielereignis die Daten meldet; im Spiel nicht getestet |
| TomTom ist optional, die Navigation des Spiels wird bei jedem Klick auf einen Händler eingeschaltet, zu dem das Spiel führt | die Navigation des Spiels funktioniert ohne TomTom und führt über Kontinente, was der Pfeil von TomTom nicht kann |
| eine Stelle mit einem Wegpunkttext bekommt TomTom nicht | sie ist eine Zwischenstation, zum Beispiel ein Portal |
| Bezeichnungen werden mit den Wörtern des Spiels verglichen, ohne Rücksicht auf Groß- und Kleinschreibung | in jeder Sprache gleich; auch deutsche Zusammensetzungen wie `Weltquest` zählen |
| Erfolge werden nach dem Namen in der Kategorie gesucht, die der Text nennt, dann in einer Kategorie, deren Titel die Wörter der genannten enthält oder deren Wörter in der genannten stehen; eine Kategorie, die das Fenster ohne einen solchen Erfolg führt, sperrt, eine, die es nicht führt, lässt jeden Erfolg dieses Namens zählen | der Text nennt keine Erfolgsnummer. Das Fenster lässt die Erfolge der anderen Fraktion und verborgene weg, deshalb darf ein Namensvetter in einer anderen Kategorie nicht entscheiden: Das spanische `¡A la mar!` steht für die eine Fraktion in Battle for Azeroth und für die andere in der Garnison. Manche Texte schreiben eine Kategorie auf ihre eigene Art (`The War Within` statt `War Within`, `Dungeons von Legion`); verglichen werden ganze Wörter, damit das deutsche `Berufe` nicht `Ruf` enthält. Geprüft mit den Daten von 12.1.7 in fünf Sprachen, für beide Fraktionen: kein falscher Treffer bei Bedingungen, deren Erfolg in den Daten nur einmal in seiner Kategorie steht. Fünf Bedingungen bei Händlern der Horde in Zuldazar nennen einen Erfolg, den die Allianz unter demselben Namen in derselben Kategorie hat; das Addon könnte die beiden nicht unterscheiden, aber bei einem Charakter der Allianz stehen diese Händler nicht in der Liste |
| Namen von Erfolgen werden nur nach Buchstaben und Ziffern verglichen | französische Texte schreiben einen Strich, wo die Erfolgsliste einen Doppelpunkt schreibt. Nur mit Kleinschreibung wurden 62 von 242 französischen Namen nicht gefunden; mit Buchstaben und Ziffern sind es je Sprache 1 bis 8 von 254 Angeboten |
| Erfolge werden aus den Zeilen gelesen, die das Erfolgsfenster zeigt, dazu jede Stufe jeder Reihe | das Fenster zeigt eine Reihe als eine Zeile, jede Stufe davon kann eine Bedingung sein, und der Index hinter diesen Zeilen ist nicht dokumentiert |
| unter den Erfolgen, die nach der Kategorie übrig bleiben, kommt einer, der genau so geschrieben ist, zuerst; nur nach Buchstaben und Ziffern geht es, wenn keiner so geschrieben ist | auf Italienisch gibt es zwei Erfolge, deren Namen sich nur in der Groß- und Kleinschreibung unterscheiden |
| die Erfolge werden noch einmal gelesen, nachdem man einen verdient hat, der nicht darin steht, und einmal, wenn die Erfolgsliste des Accounts ankommt | ein Klick direkt nach dem Verdienen eines verborgenen Erfolgs muss ihn sehen. Das Lesen kostet ein langes Bild (80 bis 130 ms Lua mit den Daten von 12.1.7, offline gemessen), deshalb löst ein Erfolg, der schon darin steht, kein neues Lesen aus. Die Liste kann nach der ersten Prüfung ankommen |
| Fraktionsnamen werden ohne Rücksicht auf Groß- und Kleinschreibung und geschützte Leerzeichen verglichen; ein Name, den die Liste nicht kennt, wird noch einmal ohne einen Artikel am Anfang aus den Sprachdateien versucht; ein Name, der zweimal in der Rufliste steht, muss für beide dieselbe Antwort geben | französische Texte schreiben manche Namen klein (`concordat de Valdrakken`); deutsche Texte schreiben ein geschütztes Leerzeichen, wo die Liste ein Leerzeichen schreibt (`Schwarzmeer AG`), und die französische Liste schreibt manche Namen mit einem. Manche Texte setzen einen Artikel vor einen Namen, den die Liste ohne ihn schreibt (`The Golden Lotus`, `Les Souffrenuit`, `Los Defensores del Honor`): 15 Angebote in 12.1.7. `Bilgewasserkartell` steht zweimal in der Liste |
| ein Klick, der keinen Wegpunkt setzt, weil keine Stelle bekannt ist, nimmt den letzten des Addons weg | kein Pfeil darf zu einem anderen Händler führen als dem zuletzt angeklickten |
| das Addon beendet die Navigation des Spiels, die es eingeschaltet hat, auch wenn sie zu einer Dekoration führte, die Ihr verfolgt; es merkt sich, was es beim letzten Klick eingeschaltet hat, nicht, wer es zuletzt eingeschaltet hat | ein Klick kann zu einer Dekoration führen, die Ihr schon verfolgt; ihr Pfeil muss trotzdem mit dem nächsten Klick enden, der woandershin führt. Um zu erkennen, wer sie zuletzt eingeschaltet hat, bräuchte es die Navigationsereignisse des Spiels, die im Spiel nicht getestet sind, und bei einem Fehler dort bliebe der Pfeil des Addons an. Nachteil: Eine Verfolgung oder Navigation, die das Addon eingeschaltet hat und die Ihr aus- und wieder einschaltet, endet mit seinem nächsten Klick, der zu einer anderen Dekoration führt oder keinen Wegpunkt setzt |
| eine Zeile zu einem Garnisonsgebäude sperrt; ihr Wort steht in den Sprachdateien | der Händler steht nur in diesem Gebäude, und das Addon schaut nicht in die Garnison; kein Text des Spiels ist in jeder Sprache das Wort der Bezeichnung |
| bei einem Feiertagspreis bleibt die Feiertagszeile des Textes dem Kalender überlassen | Texte zum Braufest sagen `Kann nur während des Braufests erworben werden`, und genau das prüft der Kalender; die Zeile allein würde die Dekoration das ganze Jahr sperren |
| ein Erfolg zählt für jeden Händler seiner Dekoration | er gehört zur Dekoration; in 10 Texten nennt ihn nur der erste von mehreren Händlern |
| Quest- und Ruhmrangzeilen zählen nur bei Dekorationen, die nicht in `VendorNeeds.lua` stehen, und sperren dann | ein Addon kann eine Quest nicht am Namen erkennen. Ist die Bedingung des Händlers bekannt, bringt die Zeile nichts Neues: Bei 99 Dekorationen nennt sie eine Dekorationsjagd, die die Händler nicht verlangen. Nachteil: Dekorationen aus einem späteren Patch mit einer solchen Zeile zählen nicht als kaufbar, auch wenn die Quest nur eine weitere Quelle ist |
| ein Eintrag in `VendorNeeds.lua` gilt für jeden Händler seiner Dekoration, außer für die, deren Zeile in `VendorSpots.lua` sie als `free` führt | bekannt sind drei Dekorationen, deren Händler Verschiedenes verlangen; dafür lohnt sich kein Händlername in jedem Eintrag |
| Feiertags- und Shop-Zeilen, Händler der Zeitwanderungen und Händler der Unterfangen sperren | ein Addon kann nicht sehen, wie lange „kurz vor“ einem Feiertag ist, was Ihr im Shop gekauft habt oder welche Zeitwanderung oder welches Unterfangen läuft; die sichere Seite |
| Feiertagshändler werden an ihrem Preis erkannt und mit dem Kalender geprüft | nur Feiertagshändler nehmen Verzauberte Schneeflocken, Braufestmarken und Süßes Saures. Der Feiertag wird an seiner Nummer und seinen Kalendersymbolen erkannt, die auch seine regionalen Kopien haben. Nachteil: Der Kalender lädt erst auf Anfrage, deshalb kann die erste Suche nach dem Einloggen sie als nicht prüfbar zeigen |
| Händler der Zeitwanderungen werden am Zeitverzerrten Abzeichen erkannt, Händler der Unterfangen am Gemeinschaftscoupon | nur sie nehmen es |
| ein Klick lässt eine Dekoration des Händlers verfolgen, zuerst eine, die der Spieler schon verfolgt | die Kartenmarkierungen und die Questzielverfolgung von Blizzard fragen nur bei verfolgten Inhalten nach der Stelle eines Händlers; ob das Spiel auch bei nicht verfolgten Dekorationen antwortet, ist nicht getestet. Eine schon verfolgte Dekoration belegt keinen neuen der 15 Plätze, die das Spiel erlaubt |
| der Chat sagt, dass das Spiel führt, „wenn es den Weg kennt“ | das Addon fragt das Spiel nicht, ob es einen Weg kennt: `C_ContentTracking.IsNavigable` ist im Spiel nicht getestet. Kennt es keinen, steht das in der Questzielverfolgung des Spiels |
| eine Antwort der Verfolgung ohne Zone zählt nur, wenn der Name des Händlers im Text steht | in 12.1.7 führen die Daten fünf Händler ohne Zone für 83 Dekorationen, bei 19 davon einen Testhändler (`Decor Z. Tauren`) als einzigen; in der Liste würden sie dorthin führen, wo niemand steht |
| eine Suche liest 100 Katalogeinträge je Bild (Frame); die Erfolgsliste wird in einem Bild gelesen | offline mit den Daten von 12.1.7 gemessen, der Ersatz für das Spiel eingerechnet: 15 bis 24 ms je Bild über etwa 30 Bilder, und einmal je Sitzung etwa 20 ms mehr für die Händlerliste und 80 bis 130 ms für die Erfolgsliste. Die Liste auf mehrere Bilder zu verteilen, bräuchte einen zweiten Durchlauf neben dem des Katalogs; ein bekanntes langes Bild ist das kleinere Risiko |
| die Händlersuche versucht zwei Nummern; nennt der Text der Dekoration keinen der beiden Händler, zählt nur die Antwort auf die Nummer der Verfolgung | das Spiel dokumentiert nicht, welche es erwartet; der Text der Dekoration entscheidet. Die Nummer der Dekoration selbst kann zu einem anderen Sammlungsstück gehören, dessen Händler die Liste dann zeigen würde. Die andere fliegt raus, sobald `/decorscout debug` im Spiel die Antwort zeigt |

## Im Spiel ausprobieren

Führt das in PowerShell aus dem Ordner des Repositorys aus. Ändert den Pfad, wenn Euer Spiel woanders
installiert ist.

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\install.ps1 -AddOns "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns"
```

Das Skript kopiert `apps\desktop` nach `...\Interface\AddOns\decor-scout`, ohne den Ordner `tests` und die
Datei `VERSION`, und entfernt aus diesem Ordner Dateien, die nicht mehr zum Addon gehören. Sonst wird in
`AddOns` nichts angefasst. Gibt es den Ordner `AddOns` nicht, bricht es mit einer Meldung ab. Für geänderte
Dateien genügt `/reload`; eine neue Datei oder eine geänderte TOC braucht einen Neustart des Spiels.

`/decorscout debug` gibt die Zähler der letzten Suche aus; siehe [Problemlösung](troubleshooting.md).
