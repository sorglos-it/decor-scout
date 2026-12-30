# Problemlösung

Im Spiel wurde noch nicht jeder Händler besucht. Wenn etwas nicht funktioniert oder ein Händler fehlt, gebt
`/decorscout debug` ein und schickt die ausgegebenen Zeilen zusammen mit einer Beschreibung als
[Issue](https://github.com/sorglos-it/decor-scout/issues).

## Eine Dekoration oder ein Händler steht nicht in der Liste

Schaut zuerst nach, ob Ihr die Dekoration schon habt. Ein Stück genügt, auch wenn Ihr es nie gekauft habt: Für
viele Quests und Erfolge schenkt Euch das Spiel eins, selbst wenn sie lange her sind.

- Fahrt mit der Maus über den Händler: `Ihr habt schon: ...` nennt die Dekorationen, bis zu 12 davon; der Rest
  wird nur gezählt.
- Der Händler hat gar keine Zeile: Vielleicht habt Ihr dort schon alles. Die Statuszeile zählt solche Händler,
  zum Beispiel `Händler, bei denen Ihr schon alles habt: 9.`
- Fahrt im Dekorationskatalog des Spiels mit der Maus über die Dekoration: Steht dort
  `Gesamtbesitz: 1 (Platziert: 0, Haustruhe: 1)` oder eine höhere Zahl, habt Ihr sie schon.

## Meldungen in der Statuszeile

| Meldung | Bedeutung | Was Ihr tun könnt |
| --- | --- | --- |
| `Katalog wird durchsucht ... 40 %` | die Suche läuft | warten |
| `Händler: 12, fehlende Dekorationen: 154.` | die Suche ist fertig | nichts |
| `..., lädt noch: 30.` | der Text von 30 Dekorationen nennt keinen Händler, und das Spiel hat noch nicht gesagt, woher sie kommen; das Addon sucht von selbst noch einmal, bis zu 3-mal | wartet oder klickt auf **Neu suchen**. Bleibt die Zahl stehen, lest in [So funktioniert es](how-it-works.md) unter „Bekannte Lücken“ den Punkt zur Händlersuche |
| `Händler, bei denen Ihr schon alles habt: 9.` | 9 Händler haben keine Zeile, weil Ihr alle Dekorationen habt, die das Addon von ihnen kennt | nichts |
| `Unlesbare Katalogeinträge: 2.` | 2 Katalogeinträge haben einen Fehler ausgelöst und wurden übersprungen. Weil sie bei jedem Händler fehlen könnten, sagt die Zeile dann nicht, wo Ihr schon alles habt | `/decorscout debug` zeigt den ersten Fehler; bitte meldet ihn |
| `Behausungen gibt es in dieser Spielversion nicht.` | dem Spiel fehlt der Dekorationskatalog oder die Verfolgung von Sammlungen | nutzt World of Warcraft Retail, Patch 12.0.5 oder neuer |
| `Der Dekorationskatalog hat nicht geantwortet. Versucht es gleich noch einmal.` | keine Antwort innerhalb von 10 Sekunden | klickt auf **Neu suchen** |

## Die Meldung in einer leeren Liste

| Meldung | Bedeutung | Was Ihr tun könnt |
| --- | --- | --- |
| `Hier erscheinen Händler, die Dekorationen verkaufen, die Euch fehlen.` | kein Händler gefunden | vielleicht habt Ihr schon alle Dekorationen, die Händler verkaufen; oder die Daten laden noch: Klickt auf **Neu suchen** |

## Meldungen im Chat

Jede Zeile beginnt mit `Decor Scout:` in Blau; in der Tabelle ist das weggelassen.

| Meldung | Bedeutung | Was Ihr tun könnt |
| --- | --- | --- |
| `Wegpunkt gesetzt: Jorid (Dornogal).` | TomTom hat den Wegpunkt, oder ohne TomTom hat die Karte des Spiels eine Markierung. Die Navigation des Spiels führt auch, wenn sie einen Weg kennt. Ausnahme: Mit TomTom und bei einem Händler, zu dem das Spiel keinen Weg kennt, führt TomTom allein. Kennt das Spiel keinen Weg, steht in seiner Questzielverfolgung `Route nicht verfügbar`. Den Pfeil von TomTom seht Ihr, solange Ihr auf dem Kontinent des Händlers und nicht in einer Instanz seid | folgt dem Pfeil von TomTom und dem des Spiels, wenn es einen zeigt |
| `Das Spiel führt Euch zu Jorid (Dornogal), wenn es den Weg kennt.` | TomTom ist nicht installiert, oder das Spiel hat keine Stelle für TomTom genannt; die Navigation des Spiels führt, wenn sie einen Weg kennt. Kennt sie keinen, steht in der Questzielverfolgung `Ort nicht verfügbar` oder `Route nicht verfügbar` | folgt dem Pfeil des Spiels. Ist TomTom installiert und kommt diese Meldung bei jedem Händler, meldet das bitte |
| `Hau'tot (Frostfeuergrat): Frostwall 51.4, 61.0` | TomTom ist nicht installiert, das Spiel selbst führt nicht zu diesem Händler und nimmt auf dieser Karte keine Markierung an. Deshalb nennt der Chat die Stelle: den Namen der Karte, dann Prozent von links und von oben | öffnet diese Karte und geht zu der Stelle, oder installiert TomTom und klickt noch einmal |
| `Benötigt Rat von Dornogal: Ruhmstufe 10` oder ein anderer Grund aus der nächsten Tabelle | soweit das Addon es erkennen kann, könnt Ihr bei dem angeklickten Händler nichts kaufen. Der Weg dorthin kommt trotzdem, in einer eigenen Zeile | siehe die nächste Tabelle |
| `Kein Wegpunkt. Cravitz Lorent (Mördergasse)` | das Spiel selbst führt nicht zu diesem Händler, und das Addon weiß nicht, wo er steht | sucht den Händler in dieser Zone, und meldet es bitte |
| `Kein Wegpunkt. Die Verfolgungsgrenze wurde erreicht` | Ihr verfolgt schon 15 Sammlungsstücke (Vorlagen und Dekorationen); Quests und Erfolge zählen nicht mit. Die Meldung kommt nur bei Händlern, deren Stelle das Addon nicht selbst kennt | beendet die Verfolgung eines Stücks in der Questzielverfolgung unter **Sammlungen** (mit gedrückter Umschalttaste anklicken) und klickt noch einmal |
| `Kein Wegpunkt. Dieser Gegenstand kann nicht verfolgt werden` | das Spiel verfolgt diese Dekoration nicht | sucht den Händler selbst |
| `/decorscout öffnet die Liste. /decorscout debug zeigt, was das Addon gefunden hat.` | Ihr habt einen unbekannten Befehl eingegeben | nehmt `/decorscout` oder `/decorscout debug` |

## Warum Ihr nicht kaufen könnt

Der erste Grund steht in Rot in der Zeile des Händlers und nach einem Klick im Chat.

| Grund | Bedeutung | Was Ihr tun könnt |
| --- | --- | --- |
| `Zu wenig Resonanzkristalle: 300 von 750` | Ihr habt zu wenig von dieser Währung oder diesem Gegenstand. Die Texte einiger Dekorationen nennen einen höheren Preis, als der Händler verlangt (siehe „Bekannte Lücken“ in [So funktioniert es](how-it-works.md)) | sammelt mehr davon, oder schaut beim Händler nach dem Preis |
| `Benötigt Rat von Dornogal: Ruhmstufe 10` | Euer Ruf ist zu niedrig | steigert ihn zuerst |
| `Benötigt Bauer Fung: Freundlich (nicht prüfbar)` | das Addon kann diese Rufbedingung nicht vergleichen | schaut in Eurem Ruffenster nach |
| `Benötigt Erfolg: Gerüstet zum Krieg` | Euer Account hat diesen Erfolg nicht | holt Euch zuerst den Erfolg |
| `Benötigt Erfolg: Gerüstet zum Krieg (nicht prüfbar)` | das Addon hat diesen Erfolg unter seinem Namen nicht in der Kategorie gefunden, die der Text nennt, zum Beispiel weil das Erfolgsfenster die Erfolge der anderen Fraktion nicht zeigt; oder es hat ihn mehrmals gefunden, und nur ein Teil davon ist erledigt | schaut im Erfolgsfenster nach |
| `Benötigt Quest: Die letzte Botschaft des Propheten` | der Händler verkauft diese Dekoration erst nach dieser Quest, und der Charakter, den Ihr spielt, hat sie nicht abgeschlossen | schließt zuerst die Quest ab |
| `Benötigt Quest: Die letzte Botschaft des Propheten (ein anderer Eurer Charaktere hat das erledigt)` | ein anderer Eurer Charaktere hat die Quest abgeschlossen, dieser nicht. Spieler berichten, dass Händler dann oft nicht verkaufen, obwohl die Quest im Spiel für den ganzen Account als abgeschlossen gilt | loggt Euch mit dem Charakter ein, der die Quest abgeschlossen hat, und kauft mit ihm |
| `Benötigt Erfolg: Bereit für eine Konfrontation (ein anderer Eurer Charaktere hat das erledigt)` | diesen Erfolg verdient jeder Charakter für sich, und dieser hat ihn nicht | loggt Euch mit dem Charakter ein, der ihn hat, oder holt ihn mit diesem |
| `Benötigt Schatz: Dreifach verriegelte Truhe` oder `Benötigt eine Mäzen-Urkunde` | der Händler verkauft diese Dekoration erst, wenn der Charakter, den Ihr spielt, diesen Schatz gefunden oder eine solche Urkunde benutzt hat | findet zuerst den Schatz oder besorgt Euch die Urkunde |
| `Nur für: Mönch` | nur ein Charakter dieser Klasse oder dieses Volkes kommt zu dem Händler oder darf dort kaufen, zum Beispiel in einer Ordenshalle | loggt Euch mit einem solchen Charakter ein. Bei `Dracthyr` genügt auch die Rufstufe Ehrfürchtig bei den Dunkelkrallen (Horde) oder den Obsidianwächtern (Allianz) |
| `Nur für Spieler, die schon eins besitzen` | diese Dekoration gab es bei einer Werbeaktion, und der Händler verkauft nur weitere Stücke | nichts: Ohne das erste Stück könnt Ihr sie nicht kaufen |
| `Nicht für: Schurke` | Spieler berichten, dass dieser Händler für Charaktere dieser Klasse verschwunden ist | loggt Euch mit einem Charakter einer anderen Klasse ein |
| `Der Händler verlangt noch etwas (nicht prüfbar)` | der Händler hat eine Bedingung, die ein Addon nicht sehen kann, zum Beispiel einen Durchlauf über den Dungeonbrowser | seht Euch die Dekoration beim Händler an, ihr Tooltip nennt die Bedingung |
| `Quest: ... (nicht prüfbar)` | diese Dekoration kam mit einem späteren Patch als 12.1.7. Ihr Text nennt eine Quest oder einen Ruhmrang (`Ruhmstufe: ...`), und das Addon weiß nicht, ob der Händler das verlangt | seht Euch die Dekoration beim Händler an |
| `Shop (nicht prüfbar)` | ein Händler verkauft diese Dekoration erst, nachdem Ihr sie aus dem Shop des Spiels oder einer Werbeaktion bekommen habt | habt Ihr sie von dort, kauft sie beim Händler |
| `Benötigt Gebäude: Handelsposten (nicht prüfbar)` oder `Gebäude: Verzauberungsatelier (nicht prüfbar)` | der Händler steht in einem Garnisonsgebäude, und das Addon schaut nicht in Eure Garnison | habt Ihr das Gebäude, geht hin |
| `Kurz vor den Schlotternächten zum Kauf erhältlich (nicht prüfbar)` | laut dem Text des Spiels gibt es diese Dekoration kurz vor einem Feiertag; der Kalender sagt nicht, wie lange vorher | geht kurz vor dem Feiertag hin |
| `Händler nur während seines Ereignisses da` | ein Feiertagshändler, und der Kalender des Spiels zeigt, dass sein Feiertag gerade nicht läuft | geht hin, solange der Feiertag läuft |
| `Händler nur während seines Ereignisses da (nicht prüfbar)` | ein Händler der Zeitwanderungen (Zeitverzerrte Abzeichen), ein Händler eines Unterfangens in der Nachbarschaft (Gemeinschaftscoupons), eine von drei Dekorationen der Feiertagshändler in den Nachbarschaftszonen, deren Text keinen Feiertag nennt, der Händler, der mit dem Traumsprung umherzieht, oder ein Feiertagshändler, während der Kalender noch nicht geladen ist, gesperrt ist (im Dungeon, im Schlachtzug, auf dem Schlachtfeld, in der Arena oder während eines Bosskampfs) oder sein Filter **Feiertage** aus ist | Zeitwanderung, Unterfangen: Geht hin, solange es läuft. Feiertag: Schaltet im Kalender des Spiels unter **Filter** die **Feiertage** ein und klickt dann außerhalb einer Instanz auf **Neu suchen** |
| `Preis nicht lesbar.` | das Addon hat den Preis nicht gefunden und kann ihn deshalb nicht prüfen | schaut im Katalog nach dem Preis |

## Zeichen im Tooltip

| Zeichen | Bedeutung |
| --- | --- |
| `Preis nicht lesbar.` | das Addon hat im Text der Dekoration keinen Preis für diesen Händler gefunden, deshalb zählt sie nicht als kaufbar |
| `(nicht prüfbar)` | eine Bedingung, die das Addon nicht vergleichen kann (Ruf, ein Erfolg, den es nicht oder mehrmals findet, eine Quest oder ein Ruhmrang, die nur im Text stehen, ein Garnisonsgebäude, eine Zeile zu einem Feiertag oder dem Shop, ein Händler der Zeitwanderungen oder eines Unterfangens, ein Kalender, den es nicht lesen kann oder der Feiertage ausblendet), deshalb zählt die Dekoration nicht als kaufbar |
| `(ein anderer Eurer Charaktere hat das erledigt)` | dieser Charakter hat die Quest nicht abgeschlossen oder den Erfolg nicht verdient, und der Händler verkauft sie ihm vielleicht nicht |
| rot `300/750` | Ihr habt 300 von den 750, die Ihr braucht |
| `Gegenstand 12345`, `Währung 3008` oder `Benötigt Quest: 37322` statt eines Namens | das Spiel hat den Namen noch nicht geschickt. Fahrt noch einmal mit der Maus über die Zeile; der rote Grund in der Liste ändert sich nach **Neu suchen** |

## Was `/decorscout debug` ausgibt

Zwei Zeilen und nach einem Fehler eine dritte, jede beginnt mit `Decor Scout:` wie jede Chatzeile des Addons.
Die Zahlen hier sind erfunden; sie zeigen nur die Form.

1. `Katalog 2088, fehlend 920, bei Händlern 640, anderswo 250, lädt 30, unlesbar 0. Händler 85, Preis unlesbar 4, ungeprüfte Bedingungen 2. Verfolgung ja, TomTom ja.`
   Wie viele Katalogeinträge zurückkamen, wie viele Euch fehlen, wie viele davon es bei Händlern gibt, wie
   viele von anderswo kommen und wie viele noch laden, wie viele Einträge einen Fehler hatten, die Zahl der
   Händler, wie viele Preise und Bedingungen nicht geprüft werden konnten, ob die Verfolgung von Sammlungen im
   Spiel an ist und ob TomTom geladen ist.
2. `Händlersuche: 320 über das Ziel, 320 über die Dekoration, 0 unbestätigt.` Bei wie vielen Eurer fehlenden
   Dekorationen die Verfolgung des Spiels einen Händler genannt hat und welche Art zu fragen funktioniert hat.
   Unbestätigt heißt: Der Text der Dekoration nennt diesen Händler nicht. Bitte meldet diese Zahlen: Sie
   entscheiden, welchen Weg die nächste Version behält.
3. Nur nach einem Fehler: `Erster Fehler: ...` mit dem Text des ersten Fehlers.
