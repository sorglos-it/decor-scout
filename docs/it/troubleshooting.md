# Risoluzione dei problemi

Nel gioco non tutti i mercanti sono ancora stati visitati. Se qualcosa non funziona o manca un mercante,
scrivi `/decorscout debug` e invia le righe che compaiono, insieme a una descrizione, come
[segnalazione](https://github.com/sorglos-it/decor-scout/issues).

## Una decorazione o un mercante non è nell'elenco

Guarda prima se possiedi già la decorazione. Basta un esemplare, anche se non l'hai mai comprato: il gioco te
ne dà uno per molte missioni e imprese, anche per quelle fatte molto tempo fa.

- Passa il mouse sul mercante: `Hai già: ...` indica le decorazioni, fino a 12; le restanti sono solo contate.
- Il mercante non ha alcuna riga: forse possiedi già tutto quello che vende. La riga di stato conta questi
  mercanti, per esempio `Mercanti di cui hai già tutto: 9.`
- Nel Catalogo delle Decorazioni del gioco, passa il mouse sulla decorazione: con
  `Totale in possesso: 1 (Posizionate: 0, Magazzino: 1)`, o un numero più alto, la possiedi.

## Messaggi nella riga di stato

| Messaggio | Significato | Cosa fare |
| --- | --- | --- |
| `Ricerca nel catalogo... 40%` | la ricerca è in corso | aspetta |
| `Mercanti: 12, decorazioni mancanti: 154.` | la ricerca è finita | nulla |
| `..., ancora in caricamento: 30.` | il testo di 30 decorazioni non nomina alcun mercante, e il gioco non ha ancora detto da dove vengono; l'add-on cerca di nuovo da solo, fino a 3 volte | aspetta, o premi **Cerca di nuovo**. Se il numero resta, vedi la ricerca dei mercanti in [Come funziona](how-it-works.md), Limiti noti |
| `Mercanti di cui hai già tutto: 9.` | 9 mercanti non hanno una riga, perché possiedi tutte le loro decorazioni che l'add-on conosce | nulla |
| `Voci del catalogo illeggibili: 2.` | 2 voci del catalogo hanno causato un errore e sono state saltate. Dato che possono mancare presso qualsiasi mercante, in questo caso la riga non dice di quali hai già tutto | `/decorscout debug` mostra il primo errore; segnalalo, per favore |
| `Gli alloggi non sono disponibili in questa versione del gioco.` | al gioco manca il Catalogo delle Decorazioni o il tracciamento della collezione | usa World of Warcraft Retail, patch 12.0.5 o successiva |
| `Il Catalogo delle Decorazioni non ha risposto. Riprova tra un momento.` | nessuna risposta entro 10 secondi | premi **Cerca di nuovo** |

## Il messaggio in un elenco vuoto

| Messaggio | Significato | Cosa fare |
| --- | --- | --- |
| `Qui compaiono i mercanti che vendono decorazioni che ti mancano.` | nessun mercante trovato | forse possiedi già tutte le decorazioni vendute dai mercanti; oppure i dati sono ancora in caricamento: premi **Cerca di nuovo** |

## Messaggi nella chat

Ogni riga inizia con `Decor Scout:` in blu; la tabella lo omette.

| Messaggio | Significato | Cosa fare |
| --- | --- | --- |
| `Punto di destinazione impostato: Jorid (Dornogal).` | TomTom ha il punto di destinazione, oppure, senza TomTom, la mappa del gioco ha un punto. Ti guida anche la navigazione del gioco, dove conosce un percorso, tranne che con TomTom verso un mercante per cui il gioco non conosce la strada: lì guida solo TomTom. Dove il gioco non conosce un percorso, il suo Tracciatore degli obiettivi dice `Percorso non disponibile`. La freccia di TomTom si vede finché sei nel continente del mercante e fuori dalle istanze | segui la freccia di TomTom, e quella del gioco quando ne mostra una |
| `Il gioco ti guida fino a Jorid (Dornogal), se conosce la strada.` | TomTom non è installato, oppure il gioco non ha dato una posizione per TomTom; la navigazione del gioco ti guida dove conosce un percorso. Dove non ne conosce, il suo Tracciatore degli obiettivi dice `Posizione non disponibile` o `Percorso non disponibile` | segui la freccia del gioco. Se TomTom è installato e questo messaggio compare per ogni mercante, segnalalo, per favore |
| `Kil'rip (Landa di Fuocogelo): Rocciafredda 51.4, 61.0` | TomTom non è installato, la strada del gioco non porta a questo mercante e il gioco non accetta punti su quella mappa. Perciò la chat indica la posizione: il nome della mappa, poi la percentuale da sinistra e dall'alto | apri quella mappa e vai in quel punto, oppure installa TomTom e fai di nuovo clic |
| `Richiede Concilio di Dornogal: Fama 10`, o un altro motivo della prossima tabella | per quanto può capire l'add-on, non puoi comprare nulla dal mercante su cui hai fatto clic. La strada per arrivarci compare comunque, in una riga a parte | vedi la prossima tabella |
| `Nessun punto di destinazione. Cravitz Lorent (Traversa degli Intrighi)` | la strada del gioco non porta a questo mercante, e l'add-on non sa dove si trova | cerca il mercante in quella zona e segnalalo, per favore |
| `Nessun punto di destinazione. Il limite di tracciamento è stato raggiunto` | tracci già 15 elementi della collezione (aspetti e decorazioni); missioni e imprese non contano. Compare solo per i mercanti di cui nemmeno l'add-on conosce la posizione | smetti di tracciarne uno nella parte **Collezioni** del Tracciatore degli obiettivi (clic con Maiusc) e fai di nuovo clic |
| `Nessun punto di destinazione. Questo oggetto non può essere tracciato` | il gioco non traccia questa decorazione | cerca tu il mercante |
| `/decorscout apre l'elenco. /decorscout debug mostra cosa ha trovato l'add-on.` | hai scritto un comando sconosciuto | usa `/decorscout` o `/decorscout debug` |

## Perché non puoi comprare

Il primo motivo è in rosso nella riga del mercante e, dopo un clic, nella chat.

| Motivo | Significato | Cosa fare |
| --- | --- | --- |
| `Non hai abbastanza Cristalli di Risonanza: 300 di 750` | hai troppo poco di quella valuta o di quell'oggetto. I testi di alcune decorazioni indicano un prezzo più alto di quello chiesto dal mercante (vedi Limiti noti in [Come funziona](how-it-works.md)) | raccogline ancora, o guarda il prezzo dal mercante |
| `Richiede Concilio di Dornogal: Fama 10` | la tua reputazione è troppo bassa | prima aumentala |
| `Richiede Contadino Fung: Amichevole (non verificabile)` | l'add-on non può confrontare questo requisito di reputazione | controllalo nella finestra della reputazione |
| `Richiede l'impresa: Pronti per la guerra` | il tuo account non ha questa impresa | prima ottienila |
| `Richiede l'impresa: Pronti per la guerra (non verificabile)` | l'add-on non ha trovato questa impresa con il suo nome nella categoria indicata dal testo, per esempio perché la finestra delle imprese non mostra quelle dell'altra fazione, oppure l'ha trovata più volte e solo alcune sono completate | cercala nella finestra delle imprese |
| `Richiede la missione: L'ultimo messaggio del Profeta` | il mercante vende questa decorazione solo dopo questa missione, e il personaggio con cui giochi non l'ha fatta | prima fai la missione |
| `Richiede la missione: L'ultimo messaggio del Profeta (un altro tuo personaggio l'ha completata)` | un altro dei tuoi personaggi ha fatto la missione, questo no. I giocatori riferiscono che in questo caso i mercanti spesso si rifiutano di vendere, anche se per il gioco la missione è completata per tutto l'account | accedi con il personaggio che ha fatto la missione e compra con quello |
| `Richiede l'impresa: Tutto pronto per lo scontro finale (un altro tuo personaggio l'ha completata)` | ogni personaggio ottiene questa impresa per conto suo, e questo non l'ha ottenuta | accedi con il personaggio che ce l'ha, o ottienila con questo |
| `Richiede il tesoro: Cassetta di Sicurezza con Serratura Tripla` o `Richiede un Atto di Patronato` | il mercante vende questa decorazione solo dopo che il personaggio con cui giochi ha trovato questo tesoro o usato un atto di questo tipo | prima trova il tesoro o procurati l'atto |
| `Solo per: Monaco` | solo un personaggio di questa classe o razza raggiunge il mercante o può comprare lì, per esempio in un'Enclave di Classe | accedi con un personaggio adatto. Per `Dracthyr` va bene anche chi è Osannato presso gli Artigli Oscuri (Orda) o i Custodi d'Ossidiana (Alleanza) |
| `Solo per i giocatori che ne possiedono già una` | questa decorazione è arrivata con una promozione, e il mercante vende solo altre copie | nulla: senza la prima non puoi comprarla |
| `Non per: Ladro` | i giocatori riferiscono che questo mercante è sparito per i personaggi di questa classe | accedi con un personaggio di un'altra classe |
| `Il mercante chiede altro (non verificabile)` | il mercante ha una condizione che un add-on non può vedere, per esempio una spedizione fatta tramite la Ricerca gruppi | guarda la decorazione dal mercante: la sua descrizione indica la condizione |
| `Missione: ... (non verificabile)` | questa decorazione è arrivata con una patch successiva alla 12.1.7. Il suo testo nomina una missione, o un grado di Fama (`Fama: ...`), e l'add-on non sa se il mercante lo chiede | guarda la decorazione dal mercante |
| `Negozio (non verificabile)` | un mercante vende questa decorazione solo dopo che l'hai ottenuta dal negozio del gioco o da una promozione | se l'hai avuta da lì, comprala dal mercante |
| `Richiede l'edificio: Emporio (non verificabile)` o `Edificio: Studio d'Incantamento (non verificabile)` | il mercante sta in un edificio della guarnigione, e l'add-on non guarda nella tua guarnigione | se hai quell'edificio, vai lì |
| `Disponibile per l'acquisto subito prima della Veglia delle Ombre (non verificabile)` | secondo il testo del gioco questa decorazione è in vendita poco prima di una festività; il calendario non dice quanto prima | vai lì poco prima della festività |
| `Mercante presente solo durante il suo evento` | è un mercante delle festività, e il calendario del gioco mostra che la sua festività ora non è in corso | vai lì mentre la festività è in corso |
| `Mercante presente solo durante il suo evento (non verificabile)` | un mercante dei Viaggi nel Tempo (Distintivi Fuoritempo), un commerciante di un'Iniziativa del Vicinato (Buoni della Comunità), una delle tre decorazioni dei mercanti delle festività nelle zone degli alloggi il cui testo non nomina alcuna festività, il mercante che si sposta con il Sovronirico, oppure un mercante delle festività mentre il calendario non è caricato, è bloccato (in una spedizione, un'incursione, un campo di battaglia o un'arena, o durante lo scontro con un boss) o ha il filtro **Festività** disattivato | Viaggi nel Tempo, Iniziativa: vai lì mentre sono in corso. Festività: attiva **Festività** sotto **Filtri** nel calendario del gioco, poi fai clic su **Cerca di nuovo** fuori da un'istanza |
| `Prezzo non leggibile.` | l'add-on non ha trovato il prezzo, quindi non può controllarlo | guarda il prezzo nel catalogo |

## Segni nella descrizione

| Segno | Significato |
| --- | --- |
| `Prezzo non leggibile.` | l'add-on non ha trovato il prezzo di questo mercante nel testo della decorazione, quindi la decorazione non conta come acquistabile |
| `(non verificabile)` | un requisito che l'add-on non può confrontare (reputazione, un'impresa che non trova o trova più volte, una missione o un grado di Fama indicati solo dal testo, un edificio della guarnigione, una riga su festività o negozio, un mercante dei Viaggi nel Tempo o di un'Iniziativa, un calendario che non può leggere o che nasconde le festività), quindi la decorazione non conta come acquistabile |
| `(un altro tuo personaggio l'ha completata)` | questo personaggio non ha fatto la missione o ottenuto l'impresa, e il mercante può rifiutarsi di vendergli la decorazione |
| `300/750` in rosso | hai 300 dei 750 necessari |
| `Oggetto 12345`, `Valuta 3008` o `Richiede la missione: 37322` al posto di un nome | il gioco non ha ancora inviato il nome. Passa di nuovo il mouse sulla riga; il motivo in rosso nell'elenco si aggiorna dopo **Cerca di nuovo** |

## Cosa mostra `/decorscout debug`

Due righe, e una terza dopo un errore, ognuna dopo `Decor Scout:` come ogni riga dell'add-on nella chat. I
numeri qui sotto sono inventati; mostrano solo la forma.

1. `Catalogo 2088, mancanti 920, presso mercanti 640, altrove 250, in caricamento 30, illeggibili 0. Mercanti 85, prezzo illeggibile 4, requisiti non verificati 2. Tracciamento sì, TomTom sì.`
   Quante voci del catalogo sono arrivate, quante te ne mancano, quante di queste sono vendute da mercanti,
   vengono da altrove o sono ancora in caricamento, quante voci hanno dato errore, il numero dei mercanti,
   quanti prezzi e requisiti non è stato possibile controllare, se il tracciamento della collezione del gioco
   è attivo e se TomTom è caricato.
2. `Ricerca mercanti: 320 tramite obiettivo, 320 tramite decorazione, 0 non confermati.` Per quante delle
   decorazioni che ti mancano il tracciamento del gioco ha nominato un mercante, e quale modo di chiedere ha
   funzionato. Non confermato: il testo della decorazione non nomina quel mercante. Segnala questi numeri, per
   favore: decidono quale modo terrà la prossima versione.
3. Solo dopo un errore: `Primo errore: ...` con il testo del primo errore.
