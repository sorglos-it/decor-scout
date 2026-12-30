# Come funziona

Cosa ti manca, chi lo vende e a quale prezzo lo dice il gioco mentre giochi, nella tua lingua. Ciò che il
gioco non dice a un add-on viene da tre elenchi che l'add-on porta con sé, ricavati dai dati della 12.1.7: i
luoghi dove compra una sola fazione (vedi il punto 2), dove si trovano i mercanti e cos'altro vendono (vedi i
punti 2 e 5) e cosa chiedono oltre a quanto dice il testo della decorazione (vedi il punto 4). Nel gioco un
giocatore ha visto all'opera l'elenco, i motivi che bloccano un acquisto e la strada verso un mercante, ma non
ogni mercante e non ogni caso, e nessuno dei mercanti aggiunti con la 0.1.1.0; questa pagina descrive cosa fa
il codice.

## 1. Trovare le decorazioni che ti mancano

Quando si apre la finestra, l'add-on chiede al Catalogo delle Decorazioni del gioco tutte le decorazioni,
ottenute o no, con tutti i filtri del catalogo attivi. Le decorazioni che sono nel tuo magazzino, sono
posizionate o si possono ancora riscattare contano come possedute, come nel catalogo del gioco: la descrizione
del loro mercante le nomina soltanto, e un mercante dove non ti manca nulla non ha una riga ma viene contato.
Puoi possedere decorazioni che non hai mai comprato: per molte missioni e imprese il gioco mette da solo un
esemplare nel tuo magazzino, anche per quelle di molto tempo fa. Nella 12.1.7 questo vale per 262 decorazioni,
e i mercanti ne vendono 260. Una decorazione ancora nelle tue borse come oggetto conta come mancante finché
non la usi e non arriva nel tuo Forziere della Casa.

La risposta viene letta a porzioni di 100 voci per fotogramma, così il gioco continua a girare. La prima
ricerca di una sessione finisce con un fotogramma più lungo, perché in quel momento l'add-on legge l'elenco
delle imprese; lo stesso vale per il primo controllo dopo che hai ottenuto un'impresa che l'elenco non
mostrava, e per il primo dopo che il gioco ha inviato l'elenco delle imprese del tuo account. Se il catalogo
non risponde entro 10 secondi, la ricerca finisce con un messaggio.

## 2. Trovare i mercanti

Ogni decorazione ha nel catalogo un testo che dice come ottenerla. Una parte di quel testo con un prezzo
appartiene a un mercante: la riga sopra la zona ne indica il nome. La decorazione viene elencata presso ogni
mercante che il suo testo nomina in questo modo, quindi una decorazione venduta da due mercanti sta in due
righe.

L'elenco dei mercanti proprio dell'add-on (`VendorSpots.lua`) aggiunge ciò che i testi omettono: 16 mercanti
che nessun testo nomina, per esempio quelli della Vigilia di Grande Inverno a Orgrimmar e Forgiardente, e
circa 200 decorazioni che un mercante vende anche se il loro testo non lo nomina. Esclude anche i luoghi che
un testo nomina mentre il mercante si trova altrove.

Per ogni decorazione l'add-on interroga anche il tracciamento della collezione del gioco, lo stesso sistema
che traccia una decorazione quando nel catalogo ci fai clic tenendo premuto Maiusc. Questo nomina al massimo
un mercante, e nessuno per 227 decorazioni il cui testo ne nomina uno. Perciò la sua risposta conta solo dove
il testo non nomina alcun mercante; nella 12.1.7 sono 69 decorazioni. Una risposta senza zona conta solo
quando il nome del mercante è nel testo, perché i dati del gioco assegnano ad alcune decorazioni un mercante
di prova che non si trova da nessuna parte. Una decorazione mancante senza alcun mercante conta come
«altrove», per esempio da missioni, imprese, bottini o professioni, oppure come «ancora in caricamento» finché
il gioco non ha risposto.

Vengono elencati solo i mercanti che servono la tua fazione; le decorazioni vendute solo dai mercanti
dell'altra fazione contano come altrove. In nove luoghi compra una sola fazione:

- **Orda:** Sponde Brezza Aguzza, Orgrimmar, Lancia da Guerra, Zuldazar
- **Alleanza:** Punta della Fondazione, Roccavento, Scudo del Vento, Porto di Boralus, Cancelli di
  Forgiardente

Per i mercanti di altri luoghi che servono una sola fazione, come l'Approvvigionatrice Fray nella Baia di
Tiragarde, lo dice l'elenco proprio dell'add-on. Tutti gli altri contano come aperti a entrambe.

Le decorazioni dello stesso mercante nello stesso luogo formano una riga.

## 3. Leggere il prezzo e i requisiti

Solo una parte del testo della decorazione con un prezzo può essere quella del mercante: l'add-on prende la
prima di queste parti che nomina il mercante; se nessuna lo nomina, la prima che nomina la zona; se manca
anche questa, la prima di tutte, purché chiedano tutte lo stesso prezzo. In quella parte legge:

- **prezzo:** valute e oggetti con la loro quantità. L'oro viene saltato. I separatori delle migliaia di ogni
  lingua vengono riconosciuti (`1.500`, `1,500`, `1 500`).
- **reputazione:** righe della forma `fazione - livello` dopo la riga del mercante, per esempio
  `Concilio di Dornogal - Fama 10`. Vale anche il trattino medio dei testi francesi, e così pure un trattino
  senza spazio davanti, come lo scrive un testo spagnolo.
- **impresa:** una riga la cui etichetta contiene la parola del gioco per impresa; la riga sotto indica la
  categoria dell'impresa.
- **missione, grado di Fama:** una riga di missione e una riga con un grado di Fama come
  `Siti Rituali Grado 3`. Nessuna delle due dà un numero, quindi non si possono controllare. Contano solo per
  le decorazioni che non sono nell'elenco proprio dell'add-on (vedi il punto 4).
- **non verificabile:** una riga di edificio della guarnigione come `Edificio: Studio d'Incantamento`, una
  riga di fazione dopo la riga del mercante che non ha la forma `fazione - livello`, come una riga di
  Eccellenza, e una riga colorata senza valore come
  `Disponibile per l'acquisto subito prima della Veglia delle Ombre` o `Negozio`. Con un prezzo da festività,
  una riga di questo tipo (`Ottenibile solo durante la Festa della Birra`) è lasciata al calendario.
- **mercante delle festività:** un prezzo in Fiocchi di Neve Incantati (Vigilia di Grande Inverno), Gettoni
  della Festa della Birra (Festa della Birra) o Dolcetti (Veglia delle Ombre). Solo i mercanti delle festività
  li accettano, e ci sono solo mentre la loro festività è in corso.
- **mercante dei Viaggi nel Tempo, commerciante delle Iniziative:** un prezzo in Distintivi Fuoritempo o Buoni
  della Comunità. Questi mercanti ci sono solo mentre sono in corso i Viaggi nel Tempo della loro espansione o
  la loro Iniziativa del Vicinato, e il testo non dice quale.

Le missioni e le altre righe contano se stanno nella parte del mercante o nelle parti senza prezzo, che
valgono per la decorazione nel suo insieme. Un'impresa conta in qualunque parte del testo si trovi: appartiene
alla decorazione, e spesso solo il primo di più mercanti la nomina. Le etichette vengono riconosciute dalle
parole del gioco per impresa, categoria, missione, Fama e fazione, quindi si leggono allo stesso modo in ogni
lingua. Nessuna parola del gioco è l'etichetta dell'edificio della guarnigione in ogni lingua, perciò la
contengono i file di lingua dell'add-on; in una lingua del gioco che l'add-on non traduce, una riga di questo
tipo non viene letta.

Se nessuna parte è adatta, il prezzo resta non letto e la decorazione non conta come acquistabile.

## 4. Controllare se puoi comprarla

| Requisito | Confrontato con |
| --- | --- |
| valuta | la quantità che ha questo personaggio |
| oggetto | le tue borse, la banca, la banca dei reagenti e la Banca della Brigata |
| Fama (`Fama 10`) | la tua Fama presso quella fazione |
| livello di reputazione (`Onorato`) | il tuo livello di reputazione presso quella fazione |
| grado di amicizia | il tuo grado presso quella persona: per numero, oppure per nome quando è il tuo grado attuale o hai il grado massimo |
| Alleanza o Orda | la tua fazione. Nessun testo nei dati del gioco (12.1.7) ne nomina una; per la fazione servita da un mercante vedi il punto 2 |
| impresa | le imprese del tuo account: trovata con il suo nome, confrontato solo per lettere e cifre, nella categoria indicata dal testo; se lì non c'è, in una categoria il cui titolo contiene le parole di quella del testo, o le cui parole sono contenute in quella del testo. Quando la finestra delle imprese elenca la categoria indicata dal testo, ma l'impresa non è né lì né in una categoria simile di questo tipo, non si può controllare; quando la finestra non elenca quella categoria, o il testo non ne indica una, conta ogni impresa con quel nome. Tra queste viene prima una scritta esattamente così. Conta ogni passo di una serie |
| mercante delle festività | il calendario del gioco: oggi deve elencare la festività, e adesso deve essere tra il suo inizio e la sua fine. Con il filtro **Festività** del calendario disattivato, non si può controllare |
| missione, dall'elenco dell'add-on | le missioni che ha fatto questo personaggio. Quando l'ha fatta solo un altro dei tuoi personaggi, la missione non conta e il motivo lo dice. Una missione fa eccezione: quella che apre il luogo dove si trova Andu-falah-dor conta per tutti i tuoi personaggi |
| classe o razza, dall'elenco dell'add-on | quella del tuo personaggio. Tethalash a Valdrakken serve i Dracthyr e chi è Osannato presso gli Artigli Oscuri (Orda) o i Custodi d'Ossidiana (Alleanza) |
| impresa, Fama, grado di amicizia o livello di reputazione, dall'elenco dell'add-on | i tuoi, trovati con il loro numero. `Tutto pronto per lo scontro finale` (3 decorazioni) viene ottenuta da ogni personaggio per conto suo: quando ce l'ha solo un altro dei tuoi, non conta e il motivo lo dice |
| solo altre copie, dall'elenco dell'add-on | mai soddisfatto: il mercante le vende ai giocatori che ne possiedono già una, e l'add-on controlla solo le decorazioni che non possiedi |
| edificio della guarnigione, riga di festività, riga del negozio, mercante dei Viaggi nel Tempo, commerciante delle Iniziative, un mercante delle festività noto solo dall'elenco dell'add-on, e una riga di missione o di grado di Fama di una decorazione che quell'elenco non contiene | non si possono controllare |

**Cosa chiedono i mercanti oltre al testo.** Spesso i mercanti chiedono qualcosa che il testo della
decorazione omette: il Commerciante Caerel vende l'`Emblema della Benedizione dei Naaru` solo dopo la missione
`L'ultimo messaggio del Profeta`, e il suo testo non lo dice. Nessuna risposta del gioco indica a un add-on
una condizione di questo tipo. Perciò l'add-on ne porta con sé un elenco (`VendorNeeds.lua`), ricavato dai
dati della 12.1.7: 716 decorazioni con ciò che chiedono i loro mercanti. Per le decorazioni in questo elenco,
le righe di missione e di grado di Fama del testo non contano più. Altre 99 decorazioni sono nell'elenco senza
un requisito: il loro testo nomina `A caccia di decorazioni`, e i mercanti delle due zone degli alloggi le
vendono senza quella missione. Tre decorazioni, per esempio la `Sedia a Bullone`, richiedono una missione
presso un mercante e nessuna presso un altro; la missione conta allora solo presso il primo. Un livello di
reputazione dell'elenco o del testo vale come raggiunto anche quando il tuo account è già stato Osannato
presso quella fazione, per le 19 fazioni i cui mercanti accettano quell'impresa al suo posto.

Una decorazione si può comprare quando non manca nulla di quanto detto sopra. Contano come mancanti un
requisito che l'add-on non può confrontare (un nome di fazione sconosciuto, una riga di fazione che non può
leggere, un grado di amicizia dato per nome che non è il tuo grado attuale mentre sei sotto il grado massimo,
un'impresa che non trova o che trova più volte con solo alcune completate, ciò che elenca l'ultima riga della
tabella qui sopra, come un edificio della guarnigione, oppure un calendario che non è caricato, è bloccato o
nasconde le festività) e un prezzo che non può leggere: l'add-on non chiama acquistabile nulla che non abbia
potuto controllare. La riga di un mercante è grigia quando nessuna decorazione lì ha superato tutti i
controlli; indica allora il motivo della prima decorazione elencata nella sua descrizione.

I nomi delle fazioni vengono confrontati senza distinguere maiuscole e minuscole, e uno spazio unificatore
vale come uno spazio. Un nome che l'elenco non conosce viene provato ancora una volta senza l'articolo
iniziale, perché alcuni testi scrivono `The Golden Lotus` o `Les Souffrenuit` dove l'elenco scrive
`Golden Lotus` o `Souffrenuit`. Un nome che nell'elenco delle reputazioni sta per più fazioni, come
`Cartello degli Acqualorda`, deve dare la stessa risposta per ognuna; altrimenti non si può controllare. Le
imprese vengono lette al primo controllo, di nuovo dopo che ne hai ottenuta una che l'elenco non mostrava, e
ancora una volta quando il gioco invia l'elenco delle imprese del tuo account.

Quando fai clic su un mercante, il controllo viene ripetuto con le tue valute, i tuoi oggetti, le missioni, la
reputazione, le imprese e le festività di quel momento. Se lì non si può comprare nulla, la chat indica il
primo motivo, e il clic ti guida comunque dal mercante.

## 5. Impostare il punto di destinazione

I punti sulla mappa e il Tracciatore degli obiettivi di Blizzard chiedono la posizione di un mercante solo
mentre la decorazione è tracciata. Perciò un clic traccia una decorazione del mercante, come fa un clic con
Maiusc nel Catalogo delle Decorazioni; da quel momento compare nel Tracciatore degli obiettivi del gioco. Una
decorazione del mercante che tracci già viene per prima: non occupa un nuovo posto di tracciamento, e il gioco
traccia al massimo 15 elementi della collezione alla volta. Altrimenti è la prima elencata nella descrizione,
quindi una che puoi comprare viene prima di una che non puoi. Il clic rivolge a quella decorazione anche la
navigazione del gioco, che guida da un continente all'altro e attraverso i portali dove il gioco conosce un
percorso; dove non ne conosce, lo dice il suo Tracciatore degli obiettivi. Con TomTom, l'add-on chiede la
mappa del mercante e la posizione di quella decorazione su di essa, e le passa entrambe a TomTom. Se la
risposta non è ancora arrivata, chiede di nuovo fino a 6 volte, ogni mezzo secondo. Una posizione lungo la
strada, come un portale, non viene passata a TomTom. Con un clic su un altro mercante l'add-on smette di
tracciare la decorazione scelta per quello precedente e toglie il suo punto di destinazione di TomTom; un clic
che porta alla stessa decorazione la mantiene. Anche un clic che non imposta alcun punto di destinazione
toglie entrambi, e termina la navigazione del gioco attivata dall'add-on; la navigazione che hai attivato tu
resta. Le decorazioni che hai tracciato tu restano tracciate. Un'eccezione: l'add-on ricorda cosa ha attivato
con l'ultimo clic, non chi l'ha attivato per ultimo. Se disattivi e riattivi quel tracciamento o quella
navigazione, il prossimo clic nell'add-on che porta a un'altra decorazione, o che non imposta alcun punto di
destinazione, li termina.

La strada del gioco porta a un solo mercante per ogni decorazione. Perciò un clic usa una decorazione per la
quale il gioco nomina il mercante su cui hai fatto clic. Dove non ce n'è, per circa un mercante su tre,
l'add-on non traccia nulla e fornisce la posizione del mercante dal proprio elenco: a TomTom, o senza TomTom
come punto sulla mappa del gioco, verso il quale guida poi la navigazione del gioco. Dove quella mappa non
accetta punti, la chat mostra la posizione, in percentuale da sinistra e dall'alto, con il nome della mappa:
`Kil'rip (Landa di Fuocogelo): Rocciafredda 51.4, 61.0`. Il gioco tiene un solo punto, quindi quello
dell'add-on sostituisce il tuo. Il prossimo clic nell'add-on toglie il punto dell'add-on, a meno che nel
frattempo tu non ne abbia messo un altro.

Il Tracciatore degli obiettivi non può mostrare un mercante di questo tipo: nomina quello a cui guida il
gioco, oppure non conosce affatto la decorazione. Perciò l'add-on disegna sotto il tracciatore una voce
propria, con l'aspetto e le parole che il tracciatore usa per le decorazioni tracciate: la prima decorazione
della descrizione, il mercante e la zona. Mentre il tracciatore è vuoto la voce ne prende il posto, e mentre
lo tieni ridotto è nascosta. Un clic sulla voce è come un clic sul suo mercante nella finestra. La voce
sparisce con il prossimo mercante su cui fai clic, quando la sua decorazione arriva nel tuo Forziere della
Casa, quando ci fai clic con il pulsante destro e scegli **Non tracciare**, e con `/reload` e la
disconnessione.

La posizione dell'elenco interviene anche quando il gioco non dà a TomTom alcuna posizione e, insieme a una
voce di questo tipo, quando il gioco non traccia la decorazione.

## Limiti noti

- Il gioco non documenta quale numero si aspetta la sua ricerca dei mercanti. L'add-on ne prova due, il numero
  dato dal tracciamento del gioco e quello proprio della decorazione, e tiene la risposta il cui nome di
  mercante compare nel testo della decorazione. Se il testo non nomina nessuno dei due mercanti, tiene la
  risposta del tracciamento, e `/decorscout debug` la conta come non confermata. Del solo numero della
  decorazione non si fida, perché un altro elemento della collezione può avere lo stesso numero: senza la
  risposta del tracciamento, una decorazione il cui testo non nomina alcun mercante conta come ancora in
  caricamento.
- Missioni fatte da un altro personaggio: il gioco segna la maggior parte di queste missioni come completate
  per tutto l'account, e la sua finestra delle missioni dice allora `Brigata completata`. I giocatori
  riferiscono che alcuni mercanti si rifiutano comunque di vendere, e i game master consigliano di comprare
  con il personaggio che ha fatto la missione. Perciò contano solo le missioni di questo personaggio. Alcuni
  mercanti forse ti vendono anche senza; l'add-on dice allora di no anche se potresti comprare.
- Mercanti dei Viaggi nel Tempo e commercianti delle Iniziative: l'add-on non può vedere quali Viaggi nel
  Tempo o quale Iniziativa del Vicinato sono in corso, quindi le loro decorazioni non contano come
  acquistabili. Non si sa se alcuni dei commercianti sono lì tutto l'anno.
- Le decorazioni con una riga `Negozio` (40) vengono vendute da un mercante solo dopo che le hai comprate nel
  negozio del gioco o avute da una promozione. L'add-on non può vederlo, quindi non contano come acquistabili.
  Altre 65 decorazioni sono arrivate con promozioni, un set di scacchi e peluche; i loro mercanti vendono solo
  altre copie, quindi nemmeno queste contano.
- I mercanti delle festività nelle zone degli alloggi, Holly De Brillis e Jolli Maxibum, hanno tre decorazioni
  il cui testo non nomina alcuna festività, per esempio il `Boccale della Festa della Birra Tradizionale`. Non
  si sa quando vengono vendute, quindi non contano come acquistabili. Lo stesso vale per la
  `Borsa con Fibbia Lunare` di Celestine del Raccolto, che si sposta con il Sovronirico.
- I mercanti delle festività vengono controllati con il calendario del gioco. Si carica quando si apre la
  finestra, quindi subito dopo l'accesso possono comparire come `non verificabile` finché non fai clic su
  **Cerca di nuovo**. In spedizioni, incursioni, campi di battaglia e arene, e durante gli scontri con i boss,
  il calendario è bloccato, e lì non si possono controllare. Con il filtro **Festività** del calendario
  disattivato, il calendario non elenca alcuna festività, quindi nemmeno allora si possono controllare:
  attivalo sotto **Filtri** nel calendario. Una riga come
  `Disponibile per l'acquisto subito prima della Veglia delle Ombre` non si può controllare: il calendario non
  dice quanto prima. L'add-on non conosce una nuova valuta delle festività.
- Se un mercante è lì in questo momento (fasi, serie di missioni, comparsa dei PNG) lo sa solo il server del
  gioco.
- L'elenco dell'add-on con ciò che chiedono i mercanti è quello della 12.1.7; viene da dati sul gioco, non da
  una visita a ogni mercante. Le decorazioni portate da una patch successiva vengono lette solo dal loro testo
  finché non esce una nuova versione dell'add-on; fino ad allora l'add-on può chiamare acquistabile una
  decorazione prima che tu possa comprarla. Se un mercante ti rifiuta una decorazione di questo tipo,
  segnalalo, per favore. Quattro decorazioni chiedono qualcosa che un add-on non può vedere, per esempio la
  `Testa del Cavaliere Raccapricciante`, per la quale bisogna sconfiggere il Cavaliere Senza Testa tramite la
  Ricerca gruppi; non contano come acquistabili.
- Alcuni testi indicano un prezzo più alto di quello chiesto dal mercante. Nei dati del gioco (12.1.7) sono
  l'Onore presso Riica e Joruh, le Risorse di Guerra presso Caspio e gli Echi di Ny'alotha presso M.A.D.R.E.
  L'add-on dice allora che non ne hai abbastanza, anche se lì potresti comprare.
- I mercanti e le posizioni nell'elenco proprio dell'add-on sono quelli della 12.1.7. Se una patch sposta uno
  di questi mercanti, il punto di destinazione porta alla vecchia posizione. Un mercante portato da una patch
  viene elencato appena il testo di una decorazione lo nomina; se il gioco non guida fin lì, la chat dice
  `Nessun punto di destinazione.` con il nome e la zona del mercante. Segnala entrambi i casi, per favore.
  Nella 12.1.7 solo Cravitz Lorent (Traversa degli Intrighi) non ha una posizione.
- Per 20 decorazioni delle zone degli alloggi il testo chiama il mercante `Pegno Maledetto` e mostra il prezzo
  come immagine. Le vende l'Ultimo Architetto, e sono elencate lì. Altre 24 decorazioni hanno un testo senza
  prezzo, per esempio quelle di Curafiamma Zab'ni. Il prezzo di tutte le 44 resta non letto, quindi non
  contano come acquistabili.
- T.J. Taschepiene e Max Pinzarame non hanno un nome tradotto nei dati del gioco, Fay Scurmartello e Dizzy
  Birchux non ce l'hanno in spagnolo e in italiano. L'add-on compone questi nomi da quelli che il gioco dà ai
  loro parenti, quindi il gioco potrebbe scriverli in un altro modo.
- In francese, Cendvin e Cinabra sull'Isola di Dorn si chiamano entrambi Cendvin. L'elenco li mostra come un
  solo mercante, e il punto di destinazione per il `Vaso di Miele Cinereo Decorativo` porta a Cinabra.
- Val'zuun nelle Fogne di Dalaran non conta per un ladro: i giocatori riferiscono che per i ladri è
  sparito, probabilmente una volta che le missioni della loro classe sono abbastanza avanti. Anche a un ladro
  che lo vede ancora l'add-on dice di no.
- Un'impresa che l'add-on non trova con il suo nome non si può controllare. Nei dati del gioco (12.1.7) questo
  riguarda 1 delle 254 offerte dei mercanti con un'impresa in inglese, 8 in tedesco, 3 in francese, 2 in
  spagnolo e 1 in italiano. La finestra delle imprese omette quelle dell'altra fazione e quelle nascoste
  finché non le ottieni; per un account nuovo si arriva così fino a 9 in inglese, 16 in tedesco, 11 in
  francese, 10 in spagnolo e 9 in italiano. Non si può controllare nemmeno un'impresa trovata più volte, con
  solo alcune completate, per esempio un nome condiviso con un'impresa di Remix.
- Un nome di fazione che il testo scrive in una forma diversa da quella dell'elenco delle reputazioni non si
  può controllare, per esempio in tedesco `Der Goldene Lotus` rispetto a `Goldener Lotus` (1 decorazione),
  dove l'articolo cambia la parola che lo segue. Un articolo iniziale presente nell'elenco del file di lingua
  e seguito da uno spazio (`The`, `Les`, `Los`) viene riconosciuto; uno abbreviato come il francese `l'` no.
  Non si può controllare nemmeno un livello di reputazione scritto come frase o con una parola sbagliata, per
  esempio in francese `relation honorée` per `Honoré`, o `Gilnéas - Région` per `Révéré` (1 decorazione
  ciascuno).
- Un requisito di edificio della guarnigione non si può controllare: l'add-on non guarda nella tua
  guarnigione, quindi una decorazione di questo tipo non conta come acquistabile anche quando hai l'edificio.
  Nei dati del gioco sono 13 decorazioni.
- La decorazione tracciata dall'add-on viene dimenticata con `/reload` e la disconnessione, e così il suo
  punto sulla mappa: la decorazione resta nel Tracciatore degli obiettivi finché non smetti di tracciarla, il
  punto finché non lo rimuovi, e un clic che non imposta alcun punto di destinazione non termina la
  navigazione del gioco verso di loro. Nemmeno comprare la decorazione termina il tracciamento; lo termina il
  gioco quando la decorazione arriva nel tuo Forziere della Casa.
- La voce dell'add-on sta sotto l'ultima riga del Tracciatore degli obiettivi. Quando il tracciatore occupa
  tutta l'altezza dello schermo, la voce non si vede; riduci una parte del tracciatore per vederla. Mentre il
  tracciatore è vuoto, la voce può sovrapporsi a ciò che il gioco mostra sotto la minimappa: la figura
  dell'armatura, i riquadri dei boss, i sedili di un veicolo o gli indicatori di una zona. La voce è stata
  vista nel gioco; il suo segnaposto, e un clic che guida dal mercante, lì non sono ancora stati provati.
- Valute: conta solo ciò che ha il personaggio attuale, non ciò che altri personaggi potrebbero trasferire.
- Gli oggetti in banca contano come posseduti. Forse devi andare a prenderli prima di comprare.
- Che il gioco dia la posizione del mercante una volta tracciata la decorazione risulta dal codice di
  Blizzard. Nel gioco un clic ha davvero guidato dal mercante, ma non si sa se guidava la freccia di TomTom o
  la navigazione del gioco. Se TomTom non riceve mai un punto di destinazione e la chat dice sempre
  `Il gioco ti guida fino a ..., se conosce la strada.`, segnalalo, per favore. Nessuno ha ancora provato se
  il gioco guida verso un punto dell'add-on.
