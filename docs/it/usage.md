# Uso

## Aprire e chiudere

- Scrivi `/decorscout` nella chat, oppure fai clic su **Decor Scout** nel menu degli add-on accanto alla
  minimappa.
- Per chiudere premi `Esc`, fai clic sulla X nell'angolo o scrivi di nuovo `/decorscout`.
- Per spostare la finestra, trascinala dal bordo. Resta lì finché non ti disconnetti o scrivi `/reload`; poi
  si apre di nuovo al centro.

## La finestra

**Riga di stato** (in alto): durante la ricerca mostra `Ricerca nel catalogo... 40%`. Poi mostra quanti
mercanti sono stati trovati e quante decorazioni ti mancano lì, per esempio
`Mercanti: 12, decorazioni mancanti: 154.` Se il gioco non ha ancora detto da dove vengono alcune decorazioni,
aggiunge `ancora in caricamento: 30`. `Mercanti di cui hai già tutto: 9.` conta i mercanti che non hanno una
riga, perché lì non ti manca nulla.

**Elenco:** una riga per ogni mercante che vende decorazioni che non possiedi ancora. Una decorazione venduta
da più mercanti compare nella riga di ognuno; la riga di stato la conta una volta sola. I mercanti che servono
solo l'altra fazione sono esclusi: delle due zone degli alloggi, l'Orda vede i mercanti delle Sponde Brezza
Aguzza, l'Alleanza quelli di Punta della Fondazione.

Possiedi una decorazione appena ne hai un esemplare, anche se non l'hai mai comprata: il gioco te ne dà una
per molte missioni e imprese, anche per quelle fatte molto tempo fa. Una decorazione ancora nelle tue borse
come oggetto conta come non posseduta finché non la usi.

- A sinistra: l'immagine di una decorazione venduta da questo mercante.
- Prima riga: il nome del mercante. È grigio quando nessuna decorazione lì ha superato tutti i controlli.
- Seconda riga: la zona. Quando nessuna decorazione ha superato i controlli c'è invece il motivo, in rosso:
  quello della prima decorazione nella descrizione (il riquadro che compare quando passi il mouse sulla riga),
  per esempio `Non hai abbastanza Cristalli di Risonanza: 300 di 750`.
- A destra: quante ne puoi comprare adesso, per esempio `3 di 5 acquistabili`.

I mercanti da cui puoi comprare di più sono in cima. Quelli dove nessuna decorazione ha superato i controlli
sono in fondo.

**Cerca di nuovo** (in basso a destra): avvia una nuova ricerca.

## Cosa mostra la descrizione

Passa il mouse su una riga per vedere:

- il mercante e la sua zona,
- le decorazioni che ti mancano lì (fino a 12; le restanti sono contate come `e 8 altre`), prima quelle che
  puoi comprare,
- accanto a ogni decorazione il prezzo: `750` e l'icona della valuta. In rosso come `300/750` quando non ne
  hai abbastanza,
- sotto una decorazione i suoi requisiti: missioni, imprese, reputazione e classe in verde quando li soddisfi,
  in rosso quando non li soddisfi, in grigio con `(non verificabile)` quando l'add-on non può confrontarli;
  queste decorazioni non contano come acquistabili. Esempi:
  `Richiede la missione: L'ultimo messaggio del Profeta`, `Solo per: Monaco`,
  `Richiede Concilio di Dornogal: Fama 10 (tu: Fama 7)`, `Richiede l'impresa: Pronti per la guerra`. Quando
  solo un altro dei tuoi personaggi ha fatto una missione, la riga aggiunge
  `(un altro tuo personaggio l'ha completata)` e resta rossa: il mercante può rifiutarsi di vendere a questo
  personaggio. È sempre rosso `Solo per i giocatori che ne possiedono già una`: il mercante vende solo altre
  copie. Sono sempre in grigio le righe su edificio della guarnigione, festività e negozio, i mercanti dei
  Viaggi nel Tempo e delle Iniziative del Vicinato, e una missione o un grado di Fama indicati solo dal testo
  della decorazione. Un mercante delle festività è verde mentre la sua festività è in corso, rosso quando non
  lo è e grigio quando il calendario non può dirlo (vedi [Risoluzione dei problemi](troubleshooting.md)),
- `Prezzo non leggibile.` in grigio quando l'add-on non ha trovato il prezzo. Queste decorazioni non contano
  come acquistabili,
- in grigio le decorazioni di questo mercante che possiedi già, per esempio
  `Hai già: Reticolo Protettivo dei Maldraxxi` (fino a 12; le restanti sono contate),
- in fondo `Fai clic per impostare un punto di destinazione.`

L'oro non viene mai controllato né mostrato.

## Impostare un punto di destinazione

Fai clic su una riga. In quel momento l'add-on ricontrolla valute, oggetti, missioni, reputazione, imprese e
festività e ti guida dal mercante, che tu possa comprare lì oppure no.

- La navigazione del gioco ti guida dal mercante, anche da un continente all'altro, dove il gioco conosce un
  percorso. Con TomTom hai anche la sua freccia, finché sei nel continente del mercante e fuori dalle istanze
  (`Punto di destinazione impostato: Jorid (Dornogal).`); senza TomTom la chat dice
  `Il gioco ti guida fino a Jorid (Dornogal), se conosce la strada.` Un nuovo punto di destinazione di questo
  add-on sostituisce il suo precedente.
- Se lì non puoi comprare nulla, la chat dice prima cosa lo impedisce, per esempio
  `Richiede Concilio di Dornogal: Fama 10`. Le decorazioni di cui l'add-on non può controllare il prezzo o un
  requisito non contano come acquistabili (vedi [Risoluzione dei problemi](troubleshooting.md)).
- La strada del gioco porta a un solo mercante per ogni decorazione. Per ogni altro mercante, circa uno su tre
  dell'elenco, l'add-on fornisce da sé la posizione e non traccia nulla: la riceve TomTom, e senza TomTom la
  mappa del gioco riceve un punto, che sostituisce quello messo da te. Dove quella mappa non accetta punti, la
  chat indica la posizione, per esempio `Kil'rip (Landa di Fuocogelo): Rocciafredda 51.4, 61.0`: sulla mappa
  di Rocciafredda, 51,4 per cento da sinistra e 61,0 per cento dall'alto.
- Per la navigazione del gioco l'add-on traccia una decorazione del mercante, come fa un clic con Maiusc nel
  Catalogo delle Decorazioni: una che tracci già, se c'è, perché non occupa un nuovo posto di tracciamento;
  altrimenti una che puoi comprare prima di una che non puoi. La vedi nel Tracciatore degli obiettivi del
  gioco. Se fai clic su un altro mercante, l'add-on smette di tracciarla; se il clic porta alla stessa
  decorazione, continua; una decorazione che tracciavi tu già prima del clic resta tracciata. Una decorazione
  tracciata dall'add-on resta sua, anche se disattivi e riattivi quel tracciamento: il prossimo clic che porta
  a un'altra decorazione mette fine al tracciamento (vedi [Come funziona](how-it-works.md)).
- Per un mercante a cui il gioco non ti guida, sotto il Tracciatore degli obiettivi c'è una voce propria
  dell'add-on, con il titolo **Decor Scout**: la prima decorazione della descrizione, il mercante e la zona.
  Fai clic sulla voce, o sul segnaposto accanto, e l'add-on ti guida lì ancora una volta, come con un clic sul
  mercante nella finestra. La voce lascia il posto al prossimo mercante su cui fai clic e sparisce quando
  quella decorazione arriva nel tuo Forziere della Casa. Per toglierla da te, fai clic con il pulsante destro
  e scegli **Non tracciare**; sparisce anche il suo punto di destinazione.
- Se il gioco non traccia la decorazione e nemmeno l'add-on conosce la posizione del mercante, non hai alcun
  punto di destinazione e l'add-on toglie il suo precedente. La chat dice perché, per esempio
  `Nessun punto di destinazione. Il limite di tracciamento è stato raggiunto`.

## Quando parte la ricerca

- ogni volta che apri la finestra,
- quando premi **Cerca di nuovo**,
- da sola, finché la riga di stato mostra `ancora in caricamento`: dopo 2 secondi, al massimo 3 volte dopo
  ogni apertura o ogni **Cerca di nuovo**.

Due secondi dopo l'ultima ricerca l'elenco viene ridisegnato ancora una volta, senza cercare: a quel punto il
gioco ha inviato i nomi delle missioni.

L'elenco non segue i cambiamenti mentre è aperto. Dopo aver comprato una decorazione o guadagnato valuta o
reputazione, riapri la finestra o premi **Cerca di nuovo**. Mentre la finestra è chiusa, l'add-on non cerca
nulla.

## Comandi della chat

| Comando | Cosa fa |
| --- | --- |
| `/decorscout` | apre o chiude la finestra |
| `/hv` | lo stesso, a meno che non lo usi un altro add-on, come Housing Vendor |
| `/decorscout debug` | mostra cosa ha trovato l'add-on, per le segnalazioni di errori (vedi [Risoluzione dei problemi](troubleshooting.md)) |
| `/decorscout` con qualsiasi altra cosa | mostra un breve aiuto |
