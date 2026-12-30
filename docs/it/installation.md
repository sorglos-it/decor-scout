# Installazione

## Cosa ti serve

- World of Warcraft **Retail**, patch 12.0.5 o successiva (sono dichiarati i numeri di interfaccia da 120005 a
  120107).
- Facoltativo: l'add-on **TomTom**. Con TomTom hai anche la sua freccia verso il mercante, finché sei nel suo
  continente e fuori dalle istanze. La navigazione del gioco ti guida anche senza, dove conosce un percorso.

## Installare

1. Apri l'[ultima versione](https://github.com/sorglos-it/decor-scout/releases/latest) e scarica il file il
   cui nome inizia con `decor-scout-v`, non **Source code**.
2. Fai clic con il pulsante destro sul file, scegli **Estrai tutto** e indica come destinazione la cartella
   del gioco per gli add-on, per esempio `C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns`.
   Se il tuo gioco non ha ancora una cartella `Interface\AddOns`, creala.
3. Controlla il risultato: il file `decor-scout.toc` deve trovarsi in `...\Interface\AddOns\decor-scout`. Se
   si trova una cartella più in basso, il gioco non trova l'add-on.
4. Avvia il gioco. Se è già aperto, chiudilo e riavvialo: `/reload` non trova un add-on nuovo.

Se l'add-on non è attivo, attivalo nell'elenco degli add-on nella schermata di selezione del personaggio.

## Aggiornare

Elimina la cartella `decor-scout` in `AddOns` e installa la nuova versione come descritto sopra. Se il gioco è
aperto, chiudilo e riavvialo: `/reload` non trova i file aggiunti da una nuova versione.

## Rimuovere

Elimina la cartella `...\Interface\AddOns\decor-scout`; l'add-on non salva file altrove. Le decorazioni che ha
tracciato restano tracciate dal gioco finché non smetti di tracciarle: fai clic su di esse tenendo premuto
Maiusc, sotto **Collezioni** nel Tracciatore degli obiettivi.
