# Installation

## Was Ihr braucht

- World of Warcraft **Retail**, Patch 12.0.5 oder neuer (angegeben sind die Interface-Nummern 120005 bis
  120107).
- Wenn Ihr wollt: das Addon **TomTom**. Damit bekommt Ihr zusätzlich den Pfeil von TomTom zum Händler, solange
  Ihr auf dessen Kontinent und nicht in einer Instanz seid. Die Navigation des Spiels führt Euch auch ohne
  TomTom, wenn sie einen Weg kennt.

## Installieren

1. Öffnet die [neueste Version](https://github.com/sorglos-it/decor-scout/releases/latest) und ladet die Datei
   herunter, deren Name mit `decor-scout-v` beginnt, nicht **Source code**.
2. Klickt mit der rechten Maustaste auf die Datei, wählt **Alle extrahieren** und gebt als Ziel den
   Addon-Ordner des Spiels an, zum Beispiel
   `C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns`. Gibt es bei Euch noch keinen Ordner
   `Interface\AddOns`, legt ihn an.
3. Prüft das Ergebnis: Die Datei `decor-scout.toc` muss in `...\Interface\AddOns\decor-scout` liegen. Liegt
   sie einen Ordner tiefer, findet das Spiel das Addon nicht.
4. Startet das Spiel. Läuft es schon, beendet es und startet es neu: `/reload` findet kein neues Addon.

Ist das Addon nicht aktiv, schaltet es in der Charakterauswahl in der Liste der Addons ein.

## Aktualisieren

Löscht in `AddOns` den Ordner `decor-scout` und installiert die neue Version wie oben. Läuft das Spiel,
beendet es und startet es neu: `/reload` findet keine Dateien, die mit einer neuen Version dazukommen.

## Entfernen

Löscht den Ordner `...\Interface\AddOns\decor-scout`. An anderen Stellen speichert das Addon keine Dateien.
Dekorationen, die es verfolgt hat, verfolgt das Spiel weiter, bis Ihr das beendet: Klickt sie in der
Questzielverfolgung unter **Sammlungen** mit gedrückter Umschalttaste an.
