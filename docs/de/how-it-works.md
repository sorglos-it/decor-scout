# So funktioniert es

Was Euch fehlt, wer es verkauft und zu welchem Preis, erfährt das Addon beim Spielen vom Spiel selbst, in
Eurer Sprache. Was das Spiel einem Addon nicht verrät, steht in drei Listen, die das Addon mitbringt. Sie
stammen aus den Daten von 12.1.7: die Orte, an denen nur eine Fraktion einkauft (siehe 2.), wo die Händler
stehen und was sie sonst noch verkaufen (siehe 2. und 5.), und was sie über den Text der Dekoration hinaus
verlangen (siehe 4.). Ein Spieler hat die Liste, die Gründe gegen einen Kauf und den Weg zu einem Händler im
Spiel in Aktion gesehen, aber nicht bei jedem Händler und in jedem Fall, und bei keinem der Händler, die mit
0.1.1.0 dazukamen; diese Seite beschreibt, was der Code tut.

## 1. Fehlende Dekorationen finden

Wenn sich das Fenster öffnet, fragt das Addon den Dekorationskatalog des Spiels nach allen Dekorationen,
gesammelt oder nicht, wobei alle Filter des Katalogs eingeschaltet sind. Was in Eurem Lager liegt, aufgestellt
ist oder noch eingelöst werden kann, gilt als gesammelt, wie im Katalog des Spiels: Der Tooltip des Händlers
nennt es nur, und ein Händler, bei dem Euch nichts fehlt, bekommt keine Zeile, wird aber gezählt. Vielleicht
habt Ihr Dekorationen, die Ihr nie gekauft habt: Für viele Quests und Erfolge legt das Spiel von selbst ein
Stück in Euer Lager, auch wenn sie lange her sind. In 12.1.7 gilt das für 262 Dekorationen, und 260 davon
verkaufen auch Händler. Liegt eine Dekoration noch in Euren Taschen, gilt sie als fehlend, bis Ihr sie benutzt
und sie in Eurer Haustruhe ankommt.

Die Antwort wird in Portionen von 100 Einträgen je Bild (Frame) gelesen, damit das Spiel flüssig weiterläuft.
Die erste Suche einer Sitzung endet mit einem längeren Bild, weil das Addon dann die Liste der Erfolge liest.
Dasselbe passiert bei der ersten Prüfung, nachdem Ihr einen Erfolg verdient habt, den die Liste nicht zeigte,
und bei der ersten, nachdem das Spiel die Erfolgsliste Eures Accounts geschickt hat. Antwortet der Katalog
nicht innerhalb von 10 Sekunden, endet die Suche mit einer Meldung.

## 2. Die Händler finden

Zu jeder Dekoration gibt es im Katalog einen Text, der sagt, wie Ihr sie bekommt. Ein Abschnitt dieses Textes
mit einem Preis gehört zu einem Händler: Die Zeile über der Zone nennt ihn. Die Dekoration steht bei jedem
Händler, den ihr Text auf diese Weise nennt. Verkaufen also zwei Händler eine Dekoration, steht sie in zwei
Zeilen.

Die eigene Händlerliste des Addons (`VendorSpots.lua`) ergänzt, was die Texte weglassen: 16 Händler, die kein
Text nennt, zum Beispiel die des Winterhauchfests in Orgrimmar und Eisenschmiede, und etwa 200 Dekorationen,
die ein Händler verkauft, obwohl ihr Text ihn nicht nennt. Sie lässt auch Orte weg, die ein Text nennt, obwohl
der Händler woanders steht.

Das Addon fragt für jede Dekoration auch die Sammlungsverfolgung des Spiels. Das ist dieselbe, die eine
Dekoration verfolgt, wenn Ihr sie im Katalog mit gedrückter Umschalttaste anklickt. Sie nennt höchstens einen
Händler, und bei 227 Dekorationen, deren Text einen nennt, gar keinen. Deshalb zählt ihre Antwort nur, wenn
der Text keinen Händler nennt; in 12.1.7 sind das 69 Dekorationen. Eine Antwort ohne Zone zählt nur, wenn der
Name des Händlers im Text steht, denn in den Daten des Spiels gehört zu manchen Dekorationen ein Testhändler,
der nirgends steht. Fehlende Dekorationen ganz ohne Händler zählen als „anderswo“, zum Beispiel aus Quests,
Erfolgen, Beute oder Berufen, oder als „lädt noch“, solange das Spiel nicht geantwortet hat.

In der Liste stehen nur Händler, die Eure Fraktion bedienen; Dekorationen, die nur Händler der anderen
Fraktion verkaufen, zählen als anderswo. An neun Orten kauft nur eine Fraktion ein:

- **Horde:** Klingenschluchtküste, Orgrimmar, Kriegsspeer, Zuldazar
- **Allianz:** Gründerspitze, Sturmwind, Sturmschild, Hafen von Boralus, Tore von Eisenschmiede

Bei Händlern an anderen Orten, die nur eine Fraktion bedienen, zum Beispiel Versorgerin Frauke im
Tiragardesund, steht das in der eigenen Liste des Addons. Alle übrigen gelten als offen für beide.

Dekorationen desselben Händlers am selben Ort bilden eine Zeile.

## 3. Preis und Bedingungen lesen

Nur ein Abschnitt des Textes mit einem Preis kann der Abschnitt des Händlers sein: Das Addon nimmt den ersten
solchen Abschnitt, der den Händler nennt; nennt ihn keiner, den ersten, der die Zone nennt; gibt es auch den
nicht, den ersten überhaupt, sofern alle denselben Preis verlangen. In diesem Abschnitt liest es:

- **Preis:** Währungen und Gegenstände mit ihrer Menge. Gold wird übersprungen. Die Tausendertrennzeichen
  aller Sprachen werden verstanden (`1.500`, `1,500`, `1 500`).
- **Ruf:** Zeilen der Form `Fraktion - Rufstufe` nach der Händlerzeile, zum Beispiel
  `Rat von Dornogal - Ruhmstufe 10`. Der Halbgeviertstrich der französischen Texte zählt auch, ebenso ein
  Strich ohne Leerzeichen davor, wie ihn ein spanischer Text schreibt.
- **Erfolg:** eine Zeile, in deren Bezeichnung das Wort des Spiels für Erfolg steht; die Zeile darunter nennt
  die Kategorie des Erfolgs.
- **Quest, Ruhmrang:** eine Questzeile und eine Zeile mit einem Ruhmrang wie `Ritualstätten Rang 3`. Beide
  enthalten keine Kennnummer, also lassen sie sich nicht prüfen. Sie zählen nur bei Dekorationen, die nicht in
  der eigenen Liste des Addons stehen (siehe 4.).
- **Nicht prüfbar:** eine Zeile zu einem Garnisonsgebäude wie `Gebäude: Verzauberungsatelier`, eine
  Fraktionszeile nach der Händlerzeile, die nicht die Form `Fraktion - Rufstufe` hat, zum Beispiel eine mit
  „huldigend“, und eine farbige Zeile ohne Wert wie `Kurz vor den Schlotternächten zum Kauf erhältlich` oder
  `Shop`. Bei einem Feiertagspreis bleibt eine solche Zeile (`Kann nur während des Braufests erworben werden`)
  dem Kalender überlassen.
- **Feiertagshändler:** ein Preis in Verzauberten Schneeflocken (Winterhauchfest), Braufestmarken (Braufest)
  oder Süßem Sauren (Schlotternächte). Nur Feiertagshändler nehmen sie an, und sie stehen nur da, solange ihr
  Feiertag läuft.
- **Händler der Zeitwanderungen, Händler der Unterfangen:** ein Preis in Zeitverzerrten Abzeichen oder
  Gemeinschaftscoupons. Diese Händler stehen nur da, solange die Zeitwanderung ihrer Erweiterung oder das
  Unterfangen ihrer Nachbarschaft läuft, und der Text sagt nicht, welche oder welches das ist.

Quests und die übrigen Zeilen zählen aus dem Abschnitt des Händlers und aus den Abschnitten ohne Preis, denn
die gelten für die Dekoration als Ganzes. Ein Erfolg zählt aus jedem Abschnitt: Er gehört zur Dekoration, und
oft nennt ihn nur der erste von mehreren Händlern. Bezeichnungen erkennt das Addon an den Wörtern des Spiels
für Erfolg, Kategorie, Quest, Ruhm und Fraktion, deshalb klappt das in jeder Sprache gleich. Für
Garnisonsgebäude gibt es kein Wort des Spiels, das in jeder Sprache die Bezeichnung ist, deshalb steht es in
den Sprachdateien des Addons; in einer Spielsprache, in die das Addon nicht übersetzt ist, wird eine solche
Zeile nicht gelesen.

Passt kein Abschnitt, bleibt der Preis ungelesen, und die Dekoration zählt nicht als kaufbar.

## 4. Prüfen, ob Ihr kaufen könnt

| Bedingung | Verglichen mit |
| --- | --- |
| Währung | der Menge, die dieser Charakter hat |
| Gegenstand | Euren Taschen, Eurer Bank, Eurem Materiallager und Eurer Kriegsmeutenbank |
| Ruhm (`Ruhmstufe 10`) | Eurem Ruhm bei dieser Fraktion |
| Rufstufe (`Wohlwollend`) | Eurer Rufstufe bei dieser Fraktion |
| Freundschaftsrang | Eurem Rang bei dieser Person: nach der Nummer, oder nach dem Namen, wenn es Euer jetziger Rang ist oder Ihr den höchsten Rang habt |
| Allianz oder Horde | Eurer Fraktion. Kein Text in den Daten des Spiels (12.1.7) nennt eine; welche Fraktion ein Händler bedient, steht unter 2. |
| Erfolg | den Erfolgen Eures Accounts: gesucht nach dem Namen, verglichen nur nach Buchstaben und Ziffern, in der Kategorie, die der Text nennt; klappt das nicht, in einer Kategorie, deren Titel die Wörter der genannten enthält oder deren Wörter in der genannten stehen. Führt das Erfolgsfenster die Kategorie, die der Text nennt, steht der Erfolg aber weder dort noch in einer solchen ähnlichen Kategorie, ist er nicht prüfbar; führt das Fenster diese Kategorie nicht oder nennt der Text keine, zählt jeder Erfolg dieses Namens. Unter diesen kommt einer, der genau so geschrieben ist, zuerst. Jede Stufe einer Reihe zählt |
| Feiertagshändler | dem Kalender des Spiels: Der Feiertag muss heute eingetragen sein, und die jetzige Zeit muss zwischen seinem Anfang und seinem Ende liegen. Ist der Filter **Feiertage** im Kalender aus, ist der Feiertag nicht prüfbar |
| Quest, aus der Liste des Addons | den Quests, die dieser Charakter abgeschlossen hat. Hat sie nur ein anderer Eurer Charaktere abgeschlossen, zählt die Quest nicht, und der Grund sagt das. Eine Quest ist eine Ausnahme: Die, die den Ort öffnet, an dem Andu-falah-dor steht, zählt für alle Eure Charaktere |
| Klasse oder Volk, aus der Liste des Addons | der Klasse oder dem Volk Eures Charakters. Tethalash in Valdrakken bedient die Dracthyr und alle, die bei den Dunkelkrallen (Horde) oder den Obsidianwächtern (Allianz) Ehrfürchtig sind |
| Erfolg, Ruhm, Freundschaftsrang oder Rufstufe, aus der Liste des Addons | Euren eigenen, gesucht nach der Kennnummer. `Bereit für eine Konfrontation` (3 Dekorationen) verdient jeder Charakter für sich: Hat ihn nur ein anderer Eurer Charaktere, zählt er nicht, und der Grund sagt das |
| nur weitere Stücke, aus der Liste des Addons | nie erfüllt: Der Händler verkauft sie an Spieler, die schon eins besitzen, und das Addon prüft nur Dekorationen, die Ihr nicht habt |
| Garnisonsgebäude, Feiertagszeile, Shop-Zeile, Händler der Zeitwanderungen, Händler der Unterfangen, ein Feiertagshändler, den nur die Liste des Addons kennt, und eine Quest- oder Ruhmrangzeile von Dekorationen, die nicht in dieser Liste stehen | nicht prüfbar |

**Was Händler über den Text hinaus verlangen.** Oft verlangen Händler etwas, das im Text der Dekoration fehlt:
Händler Caerel verkauft das `Emblem des Segens der Naaru` erst nach der Quest
`Die letzte Botschaft des Propheten`, und der Text sagt davon nichts. Keine Antwort des Spiels nennt einem
Addon eine solche Bedingung. Deshalb bringt das Addon eine Liste davon mit (`VendorNeeds.lua`), erstellt aus
den Daten von 12.1.7: 716 Dekorationen und was ihre Händler verlangen. Bei Dekorationen in dieser Liste zählen
die Quest- und Ruhmrangzeilen des Textes nicht mehr. Weitere 99 Dekorationen stehen ohne Bedingung darin: Ihr
Text nennt `Dekorationsjagd`, und die Händler der beiden Nachbarschaftszonen verkaufen sie auch ohne diese
Quest. Drei Dekorationen, zum Beispiel der `Bolzenstuhl`, brauchen bei einem Händler eine Quest und bei einem
anderen keine; die Quest zählt dann nur beim ersten. Eine Rufstufe aus der Liste oder dem Text gilt auch dann
als erfüllt, wenn Euer Account bei dieser Fraktion schon einmal Ehrfürchtig war. Das gilt für die 19
Fraktionen, deren Händler diesen Erfolg stattdessen annehmen.

Eine Dekoration ist kaufbar, wenn nichts davon fehlt. Eine Bedingung, die das Addon nicht vergleichen kann
(ein unbekannter Fraktionsname, eine Fraktionszeile, die es nicht lesen kann, ein mit Namen genannter
Freundschaftsrang, der nicht Euer jetziger ist, während Ihr unter dem höchsten Rang seid, ein Erfolg, den es
nicht findet oder mehrmals findet und von dem nur ein Teil erledigt ist, etwas aus der letzten Zeile der
Tabelle oben, zum Beispiel ein Garnisonsgebäude, oder ein Kalender, der nicht geladen ist, gesperrt ist oder
Feiertage ausblendet), oder ein Preis, den es nicht lesen kann, gilt als nicht erfüllt: Das Addon nennt nichts
kaufbar, was es nicht prüfen konnte. Die Zeile eines Händlers ist grau, wenn dort keine Dekoration alle
Prüfungen bestanden hat; sie nennt dann den Grund für die erste Dekoration im Tooltip.

Fraktionsnamen werden ohne Rücksicht auf Groß- und Kleinschreibung verglichen, ein geschütztes Leerzeichen
gilt als Leerzeichen. Einen Namen, den die Liste nicht kennt, versucht das Addon noch einmal ohne den Artikel
am Anfang, denn manche Texte schreiben `The Golden Lotus` oder `Les Souffrenuit`, wo die Liste `Golden Lotus`
oder `Souffrenuit` schreibt. Steht ein Name in der Rufliste für mehrere Fraktionen, zum Beispiel
`Bilgewasserkartell`, muss er bei jeder dieselbe Antwort geben; sonst ist er nicht prüfbar. Die Erfolge werden
bei der ersten Prüfung gelesen, noch einmal, nachdem Ihr einen verdient habt, den die Liste nicht zeigte, und
ein weiteres Mal, wenn das Spiel die Erfolgsliste Eures Accounts schickt.

Klickt Ihr auf einen Händler, läuft die Prüfung noch einmal mit Euren jetzigen Währungen, Gegenständen,
Quests, Eurem Ruf, Euren Erfolgen und den Feiertagen. Könnt Ihr dort dann nichts kaufen, nennt der Chat den
ersten Grund, und der Klick führt Euch trotzdem zum Händler.

## 5. Den Wegpunkt setzen

Die Kartenmarkierungen und die Questzielverfolgung von Blizzard fragen nur dann nach der Stelle eines
Händlers, wenn die Dekoration verfolgt wird. Deshalb lässt ein Klick eine Dekoration des Händlers verfolgen,
so wie ein Klick mit gedrückter Umschalttaste im Dekorationskatalog; sie erscheint dann in der
Questzielverfolgung des Spiels. Eine Dekoration des Händlers, die Ihr schon verfolgt, kommt zuerst: Sie
braucht keinen neuen Platz, und das Spiel verfolgt höchstens 15 Sammlungsstücke gleichzeitig. Sonst ist es die
erste im Tooltip, also eine, die Ihr kaufen könnt, vor einer, die Ihr nicht kaufen könnt. Der Klick richtet
auch die Navigation des Spiels auf sie. Diese führt über Kontinente und durch Portale, wenn das Spiel einen
Weg kennt; kennt es keinen, steht das in seiner Questzielverfolgung. Mit TomTom fragt das Addon nach der Karte
des Händlers und der Stelle der Dekoration darauf und gibt beides an TomTom. Ist die Antwort noch unterwegs,
fragt es bis zu 6-mal nach, jede halbe Sekunde. Eine Zwischenstation wie ein Portal bekommt TomTom nicht.
Klickt Ihr auf einen anderen Händler, beendet das Addon die Verfolgung der Dekoration, die es für den letzten
verfolgen ließ, und nimmt deren TomTom-Wegpunkt weg; führt der Klick zur selben Dekoration, bleibt beides.
Auch ein Klick, der keinen Wegpunkt setzt, beendet beides und dazu die Navigation des Spiels, die das Addon
eingeschaltet hat; eine Navigation, die Ihr selbst eingeschaltet habt, bleibt. Dekorationen, die Ihr selbst
verfolgt, werden weiter verfolgt. Eine Ausnahme: Das Addon merkt sich, was es bei Eurem letzten Klick
eingeschaltet hat, nicht, wer es zuletzt eingeschaltet hat. Schaltet Ihr diese Verfolgung oder Navigation aus
und wieder ein, beendet sie der nächste Klick im Addon, der zu einer anderen Dekoration führt oder keinen
Wegpunkt setzt.

Das Spiel selbst führt für jede Dekoration nur zu einem Händler. Deshalb nimmt ein Klick eine Dekoration, für
die das Spiel den angeklickten Händler nennt. Gibt es keine, bei etwa jedem dritten Händler, lässt das Addon
nichts verfolgen und nimmt die Stelle des Händlers aus seiner eigenen Liste: Es gibt sie an TomTom oder setzt
ohne TomTom eine Markierung auf die Karte des Spiels, zu der dann die Navigation des Spiels führt. Nimmt die
Karte dort keine Markierung an, zeigt der Chat die Stelle in Prozent von links und von oben, mit dem Namen der
Karte: `Hau'tot (Frostfeuergrat): Frostwall 51.4, 61.0`. Das Spiel kennt nur eine Markierung, deshalb ersetzt
die des Addons Eure. Der nächste Klick im Addon nimmt seine Markierung wieder weg, außer Ihr habt inzwischen
eine andere gesetzt.

Die Questzielverfolgung kann einen solchen Händler nicht zeigen: Sie nennt den, zu dem das Spiel führt, oder
kennt die Dekoration gar nicht. Deshalb zeichnet das Addon darunter einen eigenen Eintrag, mit dem Aussehen
und den Worten, die sie für verfolgte Dekorationen hat: die erste Dekoration aus dem Tooltip, der Händler und
die Zone. Ist die Questzielverfolgung leer, steht der Eintrag an ihrer Stelle, und solange Ihr sie eingeklappt
habt, ist er ausgeblendet. Ein Klick auf den Eintrag ist dasselbe wie ein Klick auf seinen Händler im Fenster.
Er verschwindet mit dem nächsten Händler, den Ihr anklickt, wenn seine Dekoration in Eurer Haustruhe ankommt,
wenn Ihr ihn mit der rechten Maustaste anklickt und **Nicht mehr verfolgen** wählt, und bei `/reload` und beim
Ausloggen.

Die Stelle aus der Liste springt auch ein, wenn das Spiel TomTom keine Stelle nennt, und, zusammen mit einem
solchen Eintrag, wenn das Spiel die Dekoration nicht verfolgt.

## Bekannte Lücken

- Das Spiel dokumentiert nicht, welche Nummer seine Händlersuche erwartet. Das Addon versucht zwei, die Nummer
  aus der Verfolgung des Spiels und die der Dekoration selbst, und behält die Antwort, deren Händlername im
  Text der Dekoration steht. Nennt der Text keinen der beiden Händler, behält es die Antwort der Verfolgung,
  und `/decorscout debug` zählt sie als unbestätigt. Der Nummer der Dekoration allein vertraut das Addon
  nicht, denn ein anderes Sammlungsstück kann dieselbe Nummer haben: Ohne die Antwort der Verfolgung zählen
  Dekorationen, deren Text keinen Händler nennt, als „lädt noch“.
- Quests, die ein anderer Charakter abgeschlossen hat: Das Spiel kennzeichnet die meisten dieser Quests als
  abgeschlossen für den ganzen Account, und sein Questfenster sagt dann `Kriegsmeute vervollständigt`. Spieler
  berichten von Händlern, die trotzdem nicht verkaufen, und Gamemaster raten, mit dem Charakter zu kaufen, der
  die Quest abgeschlossen hat. Deshalb zählen nur die Quests dieses Charakters. Manche Händler verkaufen Euch
  vielleicht auch ohne sie; das Addon sagt dann Nein, obwohl Ihr kaufen könntet.
- Händler der Zeitwanderungen und der Unterfangen: Das Addon kann nicht sehen, welche Zeitwanderung oder
  welches Unterfangen einer Nachbarschaft läuft, deshalb zählen ihre Dekorationen nicht als kaufbar. Ob einige
  dieser Händler das ganze Jahr dastehen, ist nicht bekannt.
- Dekorationen mit einer Zeile `Shop` (40) verkauft ein Händler erst, nachdem Ihr sie im Shop des Spiels
  gekauft oder bei einer Werbeaktion bekommen habt. Das kann das Addon nicht sehen, deshalb zählen sie nicht
  als kaufbar. Weitere 65 Dekorationen gab es bei Werbeaktionen, ein Schachspiel und Kuscheltiere; ihre
  Händler verkaufen nur weitere Stücke, deshalb zählen sie auch nicht.
- Die Feiertagshändler der Nachbarschaftszonen, Holly Hellfunke und Jolli Großknall, haben drei Dekorationen,
  deren Text keinen Feiertag nennt, zum Beispiel `Traditioneller Braufestkrug`. Wann sie verkauft werden, ist
  nicht bekannt, deshalb zählen sie nicht als kaufbar. Das gilt auch für das `Mondklammersäckchen` von
  Celestine Erntedank, die mit dem Traumsprung umherzieht.
- Feiertagshändler werden mit dem Kalender des Spiels geprüft. Er lädt, wenn sich das Fenster öffnet, deshalb
  steht bei ihnen direkt nach dem Einloggen vielleicht `nicht prüfbar`, bis Ihr auf **Neu suchen** klickt. In
  Dungeons, Schlachtzügen, auf Schlachtfeldern, in Arenen und während Bosskämpfen ist der Kalender gesperrt,
  und sie lassen sich dort nicht prüfen. Ist der Filter **Feiertage** im Kalender aus, zeigt der Kalender
  keinen Feiertag, und sie lassen sich auch nicht prüfen: Schaltet ihn im Kalender unter **Filter** ein. Eine
  Zeile wie `Kurz vor den Schlotternächten zum Kauf erhältlich` ist nicht prüfbar: Der Kalender sagt nicht,
  wie lange vorher. Eine neue Feiertagswährung kennt das Addon nicht.
- Ob ein Händler gerade dasteht (Phasen, Questreihen, Auftauchen), weiß nur der Spielserver.
- Die Liste des Addons, was Händler verlangen, ist auf dem Stand von 12.1.7; sie stammt aus Daten über das
  Spiel, nicht aus Besuchen bei jedem Händler. Dekorationen aus einem späteren Patch liest das Addon bis zu
  einer neuen Version nur aus ihrem Text, deshalb nennt es sie vielleicht kaufbar, bevor Ihr sie kaufen könnt.
  Verkauft Euch ein Händler eine solche Dekoration nicht, meldet das bitte. Vier Dekorationen verlangen etwas,
  das ein Addon nicht sehen kann, zum Beispiel `Grauenhafter Kopf des Reiters`: Dafür müsst Ihr den kopflosen
  Reiter über den Dungeonbrowser besiegt haben; sie zählen nicht als kaufbar.
- Manche Texte nennen einen höheren Preis, als der Händler verlangt. In den Daten des Spiels (12.1.7) betrifft
  das die Ehre bei Riica und Joruh, die Kriegsressourcen bei Caspian und die Echos aus Ny'alotha bei MUTTER.
  Das Addon sagt dann, dass Euch etwas fehlt, obwohl Ihr dort kaufen könntet.
- Die Händler und Stellen in der eigenen Liste des Addons sind die von 12.1.7. Versetzt ein Patch einen
  solchen Händler, führt der Wegpunkt zur alten Stelle. Ein Händler, der mit einem Patch dazukommt, steht in
  der Liste, sobald der Text einer Dekoration ihn nennt; führt das Spiel nicht dorthin, steht im Chat
  `Kein Wegpunkt.` mit dem Namen und der Zone des Händlers. Bitte meldet beides. In 12.1.7 hat nur Cravitz
  Lorent (Mördergasse) keine Stelle.
- Bei 20 Dekorationen der Nachbarschaftszonen nennt der Text den Händler `Verfluchtes Andenken` und zeigt den
  Preis als Bild. Der letzte Architekt verkauft sie, und bei ihm stehen sie in der Liste. Weitere 24
  Dekorationen haben einen Text ohne Preis, zum Beispiel die von Flammenschürer Zab'ni. Der Preis aller 44
  bleibt ungelesen, deshalb zählen sie nicht als kaufbar.
- T.J. Klingeltasche und Max Kupferzwick haben in den Daten des Spiels keinen übersetzten Namen, Fay
  Starkhammer und Dizzy Bräuschlux keinen auf Spanisch und Italienisch. Das Addon setzt diese Namen aus den
  Namen zusammen, die das Spiel ihren Verwandten gibt, deshalb schreibt das Spiel sie vielleicht anders.
- Auf Französisch heißen Cendvin und Zinnobra auf der Insel von Dorn beide Cendvin. Die Liste zeigt sie als
  einen Händler, und der Wegpunkt für `Dekorativer Gluthonigtopf` führt zu Zinnobra.
- Val'zuun in der Kanalisation von Dalaran zählt für Schurken nicht: Spieler berichten, dass er für Schurken
  verschwunden ist, wahrscheinlich sobald ihre Klassenquests weit genug sind. Auch einem Schurken, der ihn
  noch sieht, sagt das Addon Nein.
- Ein Erfolg, den das Addon nicht unter seinem Namen findet, ist nicht prüfbar. In den Daten des Spiels
  (12.1.7) ist das 1 von 254 Händlerangeboten mit einem Erfolg auf Englisch, 8 auf Deutsch, 3 auf Französisch,
  2 auf Spanisch und 1 auf Italienisch. Das Erfolgsfenster lässt die Erfolge der anderen Fraktion weg und die,
  die verborgen sind, bis man sie verdient; bei einem neuen Account sind es dadurch bis zu 9 auf Englisch, 16
  auf Deutsch, 11 auf Französisch, 10 auf Spanisch und 9 auf Italienisch. Ein Erfolg, den das Addon mehrmals
  findet und von dem nur ein Teil erledigt ist, ist auch nicht prüfbar, zum Beispiel ein Name, den auch ein
  Remix-Erfolg trägt.
- Ein Fraktionsname, den der Text in einer anderen Form schreibt als die Rufliste, ist nicht prüfbar, zum
  Beispiel im Deutschen `Der Goldene Lotus` statt `Goldener Lotus` (1 Dekoration), wo der Artikel das Wort
  danach verändert. Einen Artikel am Anfang aus der Liste der Sprachdatei mit einem Leerzeichen dahinter
  (`The`, `Les`, `Los`) versteht das Addon; einen verkürzten wie das französische `l'` nicht. Auch eine
  Rufstufe, die als Satzteil oder mit einem falschen Wort geschrieben ist, ist nicht prüfbar, zum Beispiel im
  Französischen `relation honorée` statt `Honoré` oder `Gilnéas - Région` statt `Révéré` (je 1 Dekoration).
- Ein nötiges Garnisonsgebäude ist nicht prüfbar: Das Addon schaut nicht in Eure Garnison, deshalb zählen
  solche Dekorationen nicht als kaufbar, auch wenn Ihr das Gebäude habt. In den Daten des Spiels sind das 13
  Dekorationen.
- Welche Dekoration das Addon verfolgen ließ, vergisst es bei `/reload` und beim Ausloggen, ebenso seine
  Markierung auf der Karte: Die Dekoration bleibt in der Questzielverfolgung, bis Ihr die Verfolgung beendet,
  die Markierung, bis Ihr sie entfernt, und ein Klick, der keinen Wegpunkt setzt, beendet die Navigation des
  Spiels dorthin nicht. Auch der Kauf der Dekoration beendet die Verfolgung nicht; das Spiel beendet sie, wenn
  die Dekoration in Eurer Haustruhe ankommt.
- Der Eintrag des Addons steht unter der letzten Zeile der Questzielverfolgung. Füllt diese die ganze Höhe des
  Bildschirms, ist der Eintrag nicht zu sehen; klappt einen Teil von ihr ein, um ihn zu sehen. Ist sie leer,
  kann der Eintrag verdecken, was das Spiel sonst unter der Minikarte zeigt: die Rüstungsfigur, Bossfenster,
  die Sitze eines Fahrzeugs oder die Anzeigen einer Zone. Der Eintrag wurde im Spiel gesehen; seine Markierung
  und ein Klick, der zum Händler führt, wurden dort noch nicht ausprobiert.
- Währungen: Es zählt nur, was der jetzige Charakter hat, nicht, was andere Charaktere übertragen könnten.
- Gegenstände in der Bank zählen mit. Vielleicht müsst Ihr sie vor dem Kauf holen.
- Dass das Spiel die Stelle des Händlers nennt, sobald die Dekoration verfolgt wird, ist aus dem Code von
  Blizzard abgeleitet. Im Spiel hat ein Klick zum Händler geführt, aber ob der Pfeil von TomTom oder die
  Navigation des Spiels geführt hat, ist nicht bekannt. Bekommt TomTom nie einen Wegpunkt und steht im Chat
  immer `Das Spiel führt Euch zu ..., wenn es den Weg kennt.`, meldet das bitte. Noch niemand hat ausprobiert,
  ob das Spiel zu einer Markierung des Addons führt.
