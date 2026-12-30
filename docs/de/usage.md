# Bedienung

## Öffnen und schließen

- Gebt `/decorscout` in den Chat ein oder klickt im Addon-Menü neben der Minikarte auf **Decor Scout**.
- Zum Schließen drückt Ihr `Esc`, klickt auf das X in der Ecke oder gebt noch einmal `/decorscout` ein.
- Zieht das Fenster am Rahmen, um es zu verschieben. Dort bleibt es, bis Ihr Euch ausloggt oder `/reload`
  eingebt; danach öffnet es sich wieder in der Mitte.

## Das Fenster

**Statuszeile** (oben): Während der Suche steht dort `Katalog wird durchsucht ... 40 %`. Danach seht Ihr, wie
viele Händler gefunden wurden und wie viele Dekorationen Euch dort fehlen, zum Beispiel
`Händler: 12, fehlende Dekorationen: 154.` Hat das Spiel bei manchen Dekorationen noch nicht gesagt, woher sie
kommen, steht dort zusätzlich `lädt noch: 30`. `Händler, bei denen Ihr schon alles habt: 9.` zählt die
Händler, die keine Zeile bekommen, weil Euch dort nichts fehlt.

**Liste:** eine Zeile für jeden Händler, der Dekorationen verkauft, die Ihr noch nicht habt. Verkaufen mehrere
Händler dieselbe Dekoration, steht sie bei jedem von ihnen; die Statuszeile zählt sie nur einmal. Händler, die
nur die andere Fraktion bedienen, fehlen in der Liste: Von den beiden Nachbarschaftszonen sieht die Horde die
Händler der Klingenschluchtküste, die Allianz die der Gründerspitze.

Eine Dekoration habt Ihr, sobald Ihr ein Stück davon besitzt, auch wenn Ihr sie nie gekauft habt: Für viele
Quests und Erfolge schenkt Euch das Spiel eins, selbst wenn sie lange her sind. Liegt eine Dekoration noch in
Euren Taschen, gilt sie als fehlend, bis Ihr sie benutzt.

- Links: das Bild einer Dekoration, die dieser Händler verkauft.
- Erste Zeile: der Name des Händlers. Er ist grau, wenn dort keine Dekoration alle Prüfungen bestanden hat.
- Zweite Zeile: die Zone. Hat keine Dekoration bestanden, steht dort stattdessen in Rot der Grund, und zwar
  der für die erste Dekoration im Tooltip, zum Beispiel `Zu wenig Resonanzkristalle: 300 von 750`.
- Rechts: wie viele der Dekorationen Ihr dort jetzt kaufen könnt, zum Beispiel `3 von 5 kaufbar`.

Ganz oben stehen die Händler, bei denen Ihr am meisten kaufen könnt. Ganz unten stehen die, bei denen keine
Dekoration bestanden hat.

**Neu suchen** (unten rechts): startet eine neue Suche.

## Was der Tooltip zeigt

Fahrt mit der Maus über eine Zeile. Dann seht Ihr:

- den Händler und seine Zone,
- die Dekorationen, die Euch dort fehlen (bis zu 12; der Rest wird nur gezählt: `und 8 weitere`), zuerst die,
  die Ihr kaufen könnt,
- neben jeder Dekoration den Preis: `750` und das Symbol der Währung. Habt Ihr zu wenig, steht dort in Rot
  `300/750`,
- unter einer Dekoration, was dafür nötig ist: Quests, Erfolge, Ruf und Klasse. Grün heißt erfüllt, Rot heißt
  nicht erfüllt, Grau mit `(nicht prüfbar)` heißt, dass das Addon es nicht vergleichen kann; eine solche
  Dekoration zählt nicht als kaufbar. Beispiele: `Benötigt Quest: Die letzte Botschaft des Propheten`,
  `Nur für: Mönch`, `Benötigt Rat von Dornogal: Ruhmstufe 10 (Ihr: Ruhmstufe 7)`,
  `Benötigt Erfolg: Gerüstet zum Krieg`. Hat nur ein anderer Eurer Charaktere eine Quest abgeschlossen, steht
  dahinter `(ein anderer Eurer Charaktere hat das erledigt)`, und die Zeile bleibt rot: Vielleicht verkauft
  der Händler sie diesem Charakter nicht. Immer rot ist `Nur für Spieler, die schon eins besitzen`: Der
  Händler verkauft nur weitere Stücke. Immer grau sind Zeilen zu Garnisonsgebäuden, Feiertagen und dem Shop,
  die Händler der Zeitwanderungen und der Unterfangen in den Nachbarschaften sowie eine Quest oder ein
  Ruhmrang, die nur im Text der Dekoration stehen. Ein Feiertagshändler ist grün, solange sein Feiertag läuft,
  rot, wenn er nicht läuft, und grau, wenn der Kalender es nicht sagen kann (siehe
  [Problemlösung](troubleshooting.md)),
- `Preis nicht lesbar.` in Grau, wenn das Addon den Preis nicht finden konnte. Eine solche Dekoration zählt
  nicht als kaufbar,
- in Grau die Dekorationen dieses Händlers, die Ihr schon habt, zum Beispiel
  `Ihr habt schon: Maldraxxi-Abschirmgitter` (bis zu 12; der Rest wird gezählt),
- ganz unten `Klicken setzt einen Wegpunkt.`

Gold wird nie geprüft und nie angezeigt.

## Einen Wegpunkt setzen

Klickt auf eine Zeile. Das Addon prüft in diesem Moment Eure Währungen, Gegenstände, Quests, Euren Ruf, Eure
Erfolge und die Feiertage noch einmal und führt Euch zum Händler, egal, ob Ihr dort etwas kaufen könnt oder
nicht.

- Die Navigation des Spiels führt Euch zum Händler, auch auf andere Kontinente, sofern das Spiel einen Weg
  kennt. Mit TomTom bekommt Ihr zusätzlich dessen Pfeil, solange Ihr auf dem Kontinent des Händlers und nicht
  in einer Instanz seid (`Wegpunkt gesetzt: Jorid (Dornogal).`). Ohne TomTom steht im Chat
  `Das Spiel führt Euch zu Jorid (Dornogal), wenn es den Weg kennt.` Ein neuer Wegpunkt des Addons ersetzt
  seinen vorigen.
- Könnt Ihr dort nichts kaufen, nennt der Chat zuerst den Grund, zum Beispiel
  `Benötigt Rat von Dornogal: Ruhmstufe 10`. Dekorationen, deren Preis oder Bedingung das Addon nicht prüfen
  kann, zählen nicht als kaufbar (siehe [Problemlösung](troubleshooting.md)).
- Das Spiel selbst führt für jede Dekoration nur zu einem Händler. Bei jedem anderen Händler, etwa jedem
  dritten in der Liste, bringt das Addon die Stelle selbst mit und lässt nichts verfolgen: TomTom bekommt die
  Stelle, und ohne TomTom bekommt die Karte des Spiels eine Markierung. Diese ersetzt eine Markierung, die Ihr
  selbst gesetzt habt. Nimmt die Karte dort keine Markierung an, steht die Stelle im Chat, zum Beispiel
  `Hau'tot (Frostfeuergrat): Frostwall 51.4, 61.0`: auf der Karte von Frostwall 51,4 Prozent von links und
  61,0 Prozent von oben.
- Damit das Spiel Euch führt, lässt das Addon eine Dekoration des Händlers verfolgen, so wie ein Klick mit
  gedrückter Umschalttaste im Dekorationskatalog: eine, die Ihr schon verfolgt, falls es eine gibt, denn das
  braucht keinen neuen Platz; sonst eher eine, die Ihr kaufen könnt, als eine andere. Ihr seht sie in der
  Questzielverfolgung des Spiels. Klickt Ihr auf einen anderen Händler, wird sie nicht mehr verfolgt; führt
  der Klick zur selben Dekoration, bleibt sie. Dekorationen, die Ihr schon vor dem Klick selbst verfolgt habt,
  werden weiter verfolgt. Eine Dekoration, die das Addon verfolgen ließ, behandelt es weiter als seine eigene,
  auch wenn Ihr die Verfolgung aus- und wieder einschaltet: Der nächste Klick, der zu einer anderen Dekoration
  führt, beendet die Verfolgung (siehe [So funktioniert es](how-it-works.md)).
- Führt das Spiel nicht zu einem Händler, steht unter der Questzielverfolgung ein eigener Eintrag des Addons
  mit der Überschrift **Decor Scout**: die erste Dekoration aus dem Tooltip, der Händler und die Zone. Klickt
  darauf oder auf die Markierung daneben, und das Addon führt Euch noch einmal hin, genau wie beim Klick auf
  den Händler im Fenster. Der Eintrag macht dem nächsten Händler Platz, den Ihr anklickt, und verschwindet,
  wenn die Dekoration in Eurer Haustruhe ankommt. Wollt Ihr ihn selbst loswerden, klickt ihn mit der rechten
  Maustaste an und wählt **Nicht mehr verfolgen**; sein Wegpunkt verschwindet dann auch.
- Verfolgt das Spiel die Dekoration nicht und kennt auch das Addon die Stelle des Händlers nicht, bekommt Ihr
  keinen Wegpunkt, und das Addon nimmt seinen vorigen weg. Der Chat sagt, warum, zum Beispiel
  `Kein Wegpunkt. Die Verfolgungsgrenze wurde erreicht`.

## Wann das Addon neu sucht

- jedes Mal, wenn Ihr das Fenster öffnet,
- wenn Ihr auf **Neu suchen** klickt,
- von selbst, solange in der Statuszeile `lädt noch` steht: nach 2 Sekunden, höchstens 3-mal nach jedem Öffnen
  oder **Neu suchen**.

Zwei Sekunden nach der letzten Suche wird die Liste noch einmal neu angezeigt, ohne neue Suche: Bis dahin hat
das Spiel die Namen der Quests geschickt.

Solange die Liste offen ist, ändert sie sich nicht von selbst. Habt Ihr Dekorationen gekauft oder Währung oder
Ruf verdient, öffnet das Fenster neu oder klickt auf **Neu suchen**. Ist das Fenster geschlossen, sucht das
Addon nichts.

## Chatbefehle

| Befehl | Was er tut |
| --- | --- |
| `/decorscout` | öffnet oder schließt das Fenster |
| `/hv` | dasselbe, außer ein anderes Addon benutzt den Befehl, zum Beispiel Housing Vendor |
| `/decorscout debug` | gibt aus, was das Addon gefunden hat, für Fehlerberichte (siehe [Problemlösung](troubleshooting.md)) |
| `/decorscout` mit etwas anderem dahinter | gibt eine kurze Hilfe aus |
