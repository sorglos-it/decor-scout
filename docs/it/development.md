# Sviluppo

## Cartelle

| Percorso | Contenuto |
| --- | --- |
| `apps/desktop/decor-scout.toc` | cosa carica il gioco, in quest'ordine |
| `apps/desktop/VERSION` | il numero di versione, lo stesso di `## Version` nel TOC |
| `apps/desktop/Core.lua` | comando della chat, quando cercare |
| `apps/desktop/classes/Locale.lua` | ricerca dei testi; l'inglese è la riserva |
| `apps/desktop/classes/SourceText.lua` | legge i mercanti, i loro prezzi e i loro requisiti dal testo di origine del catalogo |
| `apps/desktop/classes/VendorNeeds.lua` | cosa chiedono i mercanti per una decorazione oltre al suo testo; solo dati, l'intestazione li spiega |
| `apps/desktop/classes/VendorSpots.lua` | dove si trovano i mercanti, e cosa i testi non dicono di loro; solo dati, l'intestazione li spiega |
| `apps/desktop/classes/Requirements.lua` | controlli di valuta, oggetto, missione, reputazione, impresa e classe, ordine dell'elenco |
| `apps/desktop/classes/Scanner.lua` | ricerca nel catalogo, i mercanti di ogni decorazione, i luoghi dove compra una sola fazione, raggruppamento per mercante |
| `apps/desktop/classes/Waypoint.lua` | la strada verso un mercante: traccia una decorazione e rivolge a essa la navigazione del gioco, oppure prende la posizione da `VendorSpots.lua`; in più un punto di destinazione di TomTom quando TomTom è installato |
| `apps/desktop/views/VendorList.lua` | la finestra, le righe e la descrizione |
| `apps/desktop/views/TrackerEntry.lua` | la voce sotto il Tracciatore degli obiettivi del gioco per un mercante a cui il gioco non guida |
| `apps/desktop/lang/` | testi in inglese, tedesco, francese, italiano e spagnolo |
| `apps/desktop/tests/` | test offline e `mutate.py`, che inserisce errori; non vengono copiati nel gioco |
| `tools/install.ps1` | copia l'add-on nel gioco |
| `tools/icons/logo.py` | disegna `assets/logo.png`, l'immagine della pagina del progetto (richiede `python -m pip install pillow`) |
| `docs/curseforge.md` | il testo della pagina del progetto su CurseForge, in inglese e tedesco |
| `.github/workflows/release.yml` | carica una versione su CurseForge e GitHub quando viene inviato il suo tag |
| `.pkgmeta` | cosa entra nello ZIP di quel caricamento |

## Test

Girano senza il gioco, su Lua 5.1 tramite Python. Una volta sola:

```powershell
python -m pip install lupa
```

Poi, dalla cartella del repository:

```powershell
python apps\desktop\tests\run.py
```

`run.py` controlla prima i file:

- ogni file nel TOC esiste e ogni file dell'add-on è nel TOC,
- nessun file inizia con un byte order mark,
- `## Version` nel TOC è uguale a `VERSION` e inizia con la versione del gioco più recente sotto
  `## Interface`,
- tutti e cinque i file di lingua hanno le stesse chiavi e gli stessi segnaposto (`%d`, `%s`) nello stesso
  ordine,
- ogni file di lingua tranne l'inglese resta muto in un client inglese; lo spagnolo si carica anche per
  `esMX`,
- ogni testo usato dal codice esiste in inglese, e ogni testo inglese è usato; il nome di una missione
  nascosta (`QUEST_<number>`) è usato quando `VendorNeeds.lua` contiene il suo numero, il nome di un mercante
  che nessun testo nomina (`VENDOR_<number>`) quando lo contiene `VendorSpots.lua`,
- in ogni lingua del client, la parola per edificio del file di lingua trasforma la riga di edificio della
  guarnigione di quella lingua in un requisito che non si può controllare,
- in inglese, francese e spagnolo, i nomi di fazione che i testi del gioco scrivono con un articolo omesso
  dall'elenco delle reputazioni vengono trovati senza di esso,
- la funzione che il TOC indica per il pulsante degli add-on accanto alla minimappa esiste,
- in ogni lingua del client il TOC dà all'add-on lo stesso nome della sua finestra (`## Title`,
  `## Title-deDE` e così via).

Poi esegue ogni caso in `tests/test_*.lua`, ciascuno in un nuovo stato Lua con `wow-stub.lua` (un piccolo
sostituto del gioco), i file dell'add-on nell'ordine del TOC e il file di test; un file di test che non si
carica nemmeno conta come un errore e viene mostrato con il suo messaggio. Lua gira con il locale C, come nel
gioco: i byte oltre 127 non sono lettere, spazi o punteggiatura (Windows li cambierebbe in `lower()` e `%s`).
Della finestra viene testato offline cosa fa un clic e cosa dice la descrizione di una riga, non che aspetto
ha; della voce sotto il Tracciatore degli obiettivi, i suoi testi, a cosa è ancorata, cosa fa un clic su di
essa e quando sparisce, non che aspetto ha.

In una copia del codice sono stati inseriti errori, uno alla volta, e i test li hanno scoperti tutti. Li
contiene `tests/mutate.py`. Eseguilo da una copia locale di `apps/desktop`:
`python tests/mutate.py <that copy> <empty work folder>`. Prima esegue i test su quella copia così com'è e si
ferma se sono rossi; poi inserisce ogni errore in una nuova copia sotto la cartella di lavoro e lì esegue i
test.

## I due file di dati

`VendorSpots.lua` dice dove si trovano i mercanti e cosa omettono i testi, `VendorNeeds.lua` cosa chiedono i
mercanti. Un add-on non può leggere nessuna delle due cose nel gioco, quindi entrambi sono stati creati da
script esterni a questo repository, a partire da:

- le tabelle del gioco della 12.1.7 (build 71401), come le mostra wago.tools: le decorazioni e i loro testi in
  cinque lingue, i mercanti che il tracciamento conosce e le loro posizioni (`CollectableSourceVendor`,
  `CollectableSourceVendorSparse`, convertite in percentuali della mappa con `UiMapAssignment`), e le
  condizioni (`PlayerCondition`, `ModifierTree`, le tabelle di Fama e amicizia),
- Wowhead: le pagine dei mercanti con posizioni, merci, condizioni, nomi e commenti dei giocatori, e la
  galleria delle decorazioni,
- i dati dell'add-on AllTheThings, per confrontare e per trovare condizioni che gli altri omettono.

Una posizione è quella del gioco dove la sua tabella ne ha una (180 di 288 posizioni), altrimenti quella della
pagina del mercante (65) o della galleria (12); 31 sono impostate a mano, la maggior parte in luoghi a più
piani e per mercanti che nessun testo nomina. Dove la posizione del gioco si può confrontare con quella della
pagina, 132 di 134 distano al massimo l'1 per cento; degli altri due mercanti uno cammina avanti e indietro.
Nessun mercante è stato visitato per ottenere questi dati.

Controllato con un sostituto del gioco, sui dati della 12.1.7, in cinque lingue e per entrambe le fazioni: gli
elenchi sono uguali tranne che per un mercante in francese (vedi Limiti noti in
[Come funziona](how-it-works.md)), non è elencato nessuno in un luogo dell'altra fazione, ogni mercante tranne
uno ha una strada, e 899 decorazioni sono bloccate per un personaggio che non ha fatto nulla e libere per uno
che ha fatto tutto.

Ricrea entrambi i file quando una versione del gioco porta nuove decorazioni. Fino ad allora l'add-on legge
quelle decorazioni solo dal loro testo.

## Testi e lingue

Nel codice non è scritto alcun testo. Ogni testo ha una chiave in `lang/enUS.lua` e la stessa chiave negli
altri quattro file. I termini del gioco seguono le parole di Blizzard in ogni lingua (per esempio Decor,
Dekoration, Adorno, Decorazione, Élément de décoration), e così il modo in cui un testo si rivolge al
giocatore: tedesco `Ihr`, francese `vous`, italiano `tu`, spagnolo `tú`. I test si fermano se manca una chiave
o se i segnaposto non corrispondono.

## Numero di versione

Quattro parti, per esempio `12.1.7.2`. Le prime tre sono la versione del gioco per cui è fatto l'add-on, la
più recente sotto `## Interface` nel TOC. Solo l'ultima parte conta le versioni dell'add-on; per una nuova
versione del gioco riparte da 0. `VERSION` e `## Version` nel TOC devono essere uguali. I test controllano
entrambe le cose. Fino alla 0.1.3.0 l'add-on aveva numeri propri.

## Release

1. Aumenta di uno l'ultima parte della versione, scrivi la versione in `CHANGELOG.md` ed esegui i test.
2. Crea le pagine tedesche, spagnole, francesi e italiane di `docs/` da quelle inglesi.
3. Fai commit e push, poi invia il tag della versione dalla cartella del repository:

   ```powershell
   git tag "v$(Get-Content apps\desktop\VERSION)"
   git push origin "v$(Get-Content apps\desktop\VERSION)"
   ```

Il resto lo fa GitHub, come dice `.github/workflows/release.yml`: esegue i test, si ferma se il tag non indica
la versione in `VERSION`, crea lo ZIP con il [packager di BigWigs](https://github.com/BigWigsMods/packager),
lo carica su CurseForge e crea la release su GitHub con lo stesso ZIP. CurseForge controlla ogni file prima
che arrivi ai giocatori.

| Parte del caricamento | Viene da |
| --- | --- |
| lo ZIP: la cartella `decor-scout` con l'add-on e la licenza | `.pkgmeta` |
| le novità | `CHANGELOG.md` |
| versioni del gioco | `## Interface` nel TOC |
| TomTom come dipendenza facoltativa | `.pkgmeta` |

Per provarlo senza caricare nulla, scegli **Actions**, **Release**, **Run workflow** su GitHub.

Il caricamento richiede un ambiente `curseforge` nelle impostazioni del repository su GitHub, con due segreti:
`CF_API_TOKEN`, un [token API](https://authors.curseforge.com/#/settings/api-tokens) del proprietario del
progetto su CurseForge, e `CF_PROJECT_ID`, il numero del progetto lì.

Cosa contiene la pagina del progetto, compilata a mano:

| Campo | Valore |
| --- | --- |
| Nome | Decor Scout |
| Riassunto | Shows which vendors still have housing decor for you, what you need before they sell it, and how to get there. |
| Descrizione | tutto `docs/curseforge.md`, come Markdown |
| Classe | Addons |
| Categoria principale, altra categoria | Housing, Map & Minimap |
| Licenza | MIT |
| Logo | `assets/logo.png` |

## Decisioni

| Decisione | Motivo |
| --- | --- |
| chi vende una decorazione viene letto dal suo testo nel gioco; gli elenchi propri dell'add-on contengono solo ciò che il gioco non dice | i testi ci sono in ogni lingua e sono sempre aggiornati |
| ciò che un mercante chiede oltre al testo della decorazione viene da `VendorNeeds.lua` | segnalato da un giocatore: l'elenco mandava i giocatori dal Commerciante Caerel per un emblema che vende solo dopo una missione, e da Caydori Chiarastella, che solo i monaci raggiungono; nessuno dei due testi lo dice, e nessuna risposta del gioco indica la condizione di un mercante. Ciò che il testo della decorazione indica già e l'add-on può confrontare è omesso. Svantaggio: le decorazioni portate da una patch successiva vengono lette solo dal loro testo finché il file non viene ricreato |
| una missione conta solo quando l'ha fatta questo personaggio | delle 172 condizioni di missione che le tabelle del gioco contengono per le decorazioni, 147 sono segnate come valide per tutto l'account, e `IsQuestFlaggedCompletedOnAccount` dice allora di sì. Eppure da dicembre 2025 a maggio 2026 i giocatori riferiscono che i mercanti rifiutano, e i game master lo chiamano un bug; altri hanno potuto comprare. Essere mandati lì invano è ciò di cui si è lamentato l'utente, perciò il motivo nomina invece l'altro personaggio. Svantaggio: dove il mercante venderebbe, l'add-on dice di no. Una missione conta per l'account (`account` in `VendorNeeds.lua`): apre il luogo del mercante, qualunque personaggio l'abbia fatta |
| un mercante nascosto a una classe blocca per quella classe | Val'zuun è sparito per i ladri, come riferiscono i giocatori da dicembre 2025 a dicembre 2026; uno di loro lo vede ancora con un ladro su diversi. `notclass` in `VendorNeeds.lua` |
| l'elenco viene mostrato ancora una volta 2 secondi dopo una ricerca | il gioco invia il nome di una missione solo dopo che è stato chiesto; fino ad allora il motivo mostra il numero della missione |
| i mercanti che servono solo l'altra fazione sono esclusi: nove luoghi per id dell'area in `Scanner.lua`, singoli mercanti altrove con `side` in `VendorSpots.lua`; le decorazioni che vendono solo loro contano come altrove | segnalato da un giocatore: l'elenco mescolava i mercanti delle Sponde Brezza Aguzza e di Punta della Fondazione. Lì il gioco non può decidere: la sua tabella segna quasi tutti i mercanti di entrambe le zone per entrambe le fazioni. I nomi dei luoghi vengono dal gioco (`C_Map.GetAreaInfo`). `C_Housing.DoesFactionMatchNeighborhood` non aiuta: chiede di un Vicinato, non di un mercante o di una zona |
| una decorazione sta presso ogni mercante che il suo testo nomina; il tracciamento del gioco conta solo dove il testo non nomina nessuno | segnalato da un giocatore: mancavano mercanti. L'elenco prendeva l'unico mercante che il tracciamento nomina per una decorazione, e questo non ne nomina alcuno per 227 decorazioni il cui testo ne nomina uno. Sui dati della 12.1.7 un personaggio senza alcuna decorazione ora vede 242 mercanti invece di 170 come Orda e 250 invece di 182 come Alleanza. Il tracciamento nomina anche visitatori e mercanti di prova, come T.J. Taschepiene ai Cancelli di Forgiardente, e per una decorazione un bambino che non vende nulla. Viene comunque interrogato per ogni decorazione: il clic deve sapere dove guida il gioco |
| le decorazioni che il giocatore possiede restano presso i loro mercanti per nome, e la riga di stato conta i mercanti dove non manca nulla | segnalato da un giocatore: nell'elenco mancava una decorazione venduta dal Collezionista Xorik. Molto probabilmente il giocatore la possedeva: il gioco la dà per una missione, anche per una di molto tempo fa. Nella 12.1.7 questo vale per 262 decorazioni, e i mercanti ne vendono 260; l'elenco le ometteva senza dire nulla. Per i nomi la ricerca chiede l'intero catalogo, non più solo ciò che il filtro del gioco chiama non ottenuto. I mercanti dove non manca nulla non hanno righe, perché l'elenco serve per fare acquisti |
| la strada verso un mercante a cui il gioco non guida viene da `VendorSpots.lua`, senza tracciamento | tracciare una decorazione porta all'unico mercante che il gioco nomina per essa. Una riga del file contiene decorazioni, non nomi: `decor, n` è l'n-esimo mercante nominato dal testo di quella decorazione, il che vale in ogni lingua. Svantaggio: una patch che sposta un mercante di questo tipo o ne porta uno nuovo richiede un nuovo file |
| un mercante di questo tipo ha una voce propria dell'add-on sotto il Tracciatore degli obiettivi del gioco | segnalato da un giocatore: un clic di questo tipo non metteva più nulla sotto le missioni. Tracciare una decorazione del mercante non è una soluzione: sui dati della 12.1.7 il tracciatore nominerebbe un altro mercante, un altro luogo o nessuno per 26 mercanti come Orda e 35 come Alleanza, e di 56 e 55 non conosce alcuna decorazione. La voce non è un modulo del tracciatore: il gioco aggiorna i suoi moduli in un solo passaggio insieme alle missioni, e il codice di un add-on in quel passaggio può bloccare in combattimento i pulsanti degli oggetti di missione. Perciò segue soltanto il tracciatore, tramite il suo sfondo e con hook su `OnShow`, `OnHide`, `SetCollapsed` e `UpdateSystem`. Mentre il tracciatore è vuoto, la voce prende invece l'ancora della colonna del gioco a destra: il gioco posiziona il tracciatore solo quando si riempie, e una colonna vuota non ha una larghezza a cui appendere qualcosa. Svantaggio: sotto un tracciatore che riempie l'altezza dello schermo non si vede |
| un clic su quella voce è un clic sul suo mercante nella finestra | segnalato da un giocatore: non si poteva fare clic sulla voce. Nell'elenco del gioco il nome apre la mappa e il segnaposto accanto guida; qui guidano entrambi, perché un secondo significato andrebbe spiegato |
| senza TomTom una posizione di questo tipo diventa un punto sulla mappa del gioco; la chat la indica solo dove la mappa non accetta punti | la navigazione del gioco guida verso il suo punto. Svantaggio: il gioco tiene un solo punto, quindi quello dell'add-on sostituisce quello del giocatore; che il gioco guidi fin lì non è testato |
| i mercanti che nessun testo nomina hanno il loro nome nei file di lingua (`VENDOR_<number>`) | nessuna risposta del gioco dà a un add-on il nome di una creatura che non ha incontrato |
| l'add-on si chiama Decor Scout e si apre con `/decorscout`; la sua cartella e questo repository sono `decor-scout` | CurseForge ha già un Housing Vendor, che si apre con `/hv`, e un Decor Vendor, contenuto per intero nel nome precedente a questo, Missing Decor Vendors. CurseForge vuole nomi che si distinguano, e con due add-on su un comando il gioco ne sceglie uno qualsiasi. Il nome è lo stesso in ogni lingua, nella finestra come nella pagina del progetto; fino alla 0.1.2.1 le altre quattro avevano titoli propri. `/hv`, il primo comando, funziona ancora, ma lo ottiene qualsiasi altro add-on che lo usi: `Core.lua` lo imposta in `hash_SlashCmdList` del gioco, dove gli altri lo sovrascrivono. La cartella segue il nome, perché i messaggi di errore del gioco mostrano la cartella; fino alla 0.1.2.0 era `housing-vendors` |
| l'oro non viene controllato | richiesta dell'utente; l'oro è raramente il limite |
| un requisito o un prezzo che non si può controllare conta come mancante | nel dubbio, la scelta più sicura: l'elenco dice di no, e il giocatore può comunque andare a vedere |
| un clic guida a ogni mercante dell'elenco, anche dove non si può comprare nulla; la chat indica allora il primo motivo | richiesta dell'utente, che inoltre non voleva una frase che lo dicesse; la riga e la descrizione indicano cosa manca prima del clic |
| un clic controlla di nuovo | valute, oggetti, reputazione, imprese e festività possono cambiare dopo la ricerca |
| ricerca solo mentre la finestra è aperta | nessun carico sul gioco quando nessuno guarda |
| nessun aggiornamento dal vivo mentre la finestra è aperta, nessuna posizione della finestra salvata | non richiesto; aprire la finestra o premere **Cerca di nuovo** mostra lo stato attuale |
| i dati dei mercanti mancanti vengono richiesti di nuovo con un timer (2 secondi, 3 volte) | funziona senza sapere quale evento del gioco comunica i dati; non testato nel gioco |
| TomTom facoltativo, la navigazione del gioco attivata con ogni clic su un mercante a cui il gioco guida | la navigazione del gioco funziona senza TomTom e guida da un continente all'altro, dove la freccia di TomTom non può |
| una posizione con un testo di tappa non viene passata a TomTom | è una sosta lungo la strada, come un portale |
| le etichette vengono confrontate con le parole del gioco, in maiuscolo o minuscolo | lo stesso in ogni lingua; contano anche i composti tedeschi come `Weltquest` |
| le imprese vengono trovate per nome nella categoria indicata dal testo, poi in una categoria il cui titolo contiene le sue parole, o viceversa; una categoria che la finestra elenca senza un'impresa di questo tipo blocca, una che non elenca lascia contare ogni impresa con quel nome | il testo non dà alcun numero di impresa. La finestra omette le imprese dell'altra fazione e quelle nascoste, quindi un'omonima in un'altra categoria non deve decidere: in spagnolo `¡A la mar!` sta in Battle for Azeroth per una fazione e nella guarnigione per l'altra. Alcuni testi scrivono una categoria a modo loro (`The War Within` per `War Within`, `Dungeons von Legion`); parole intere, perché il tedesco `Berufe` non contenga `Ruf`. Controllato con i dati della 12.1.7 in cinque lingue, per entrambe le fazioni: nessuna corrispondenza sbagliata tra i requisiti la cui impresa compare nei dati una sola volta nella sua categoria. Cinque requisiti presso mercanti dell'Orda a Zuldazar nominano un'impresa che l'Alleanza ha con lo stesso nome nella stessa categoria, che l'add-on non potrebbe distinguere; a un personaggio dell'Alleanza questi mercanti non vengono elencati |
| i nomi delle imprese vengono confrontati solo per lettere e cifre | i testi francesi scrivono un trattino dove l'elenco delle imprese scrive due punti. Con il solo passaggio al minuscolo non si trovavano 62 nomi francesi su 242; con lettere e cifre non si trovano da 1 a 8 offerte su 254 per lingua |
| le imprese vengono lette dalle righe che mostra la finestra delle imprese, più ogni passo di ogni serie | la finestra mostra una serie come una riga, qualsiasi suo passo può essere un requisito, e l'indice oltre quelle righe non è documentato |
| tra le imprese che restano dopo la scelta della categoria, viene prima una scritta esattamente così; lettere e cifre solo quando non ce n'è nessuna | l'italiano ha due imprese i cui nomi differiscono solo per maiuscole e minuscole |
| le imprese vengono lette di nuovo dopo che ne ottieni una che lì manca ancora, e una volta quando arriva l'elenco delle imprese dell'account | un clic subito dopo averne ottenuta una nascosta deve vederla. Leggerle costa un fotogramma lungo (da 80 a 130 ms di Lua sui dati della 12.1.7, misurati offline), quindi un'impresa già presente non le fa rileggere. L'elenco può arrivare dopo il primo controllo |
| i nomi delle fazioni vengono confrontati senza maiuscole e minuscole e senza spazi unificatori; un nome che l'elenco non conosce viene provato ancora una volta senza un articolo iniziale dai file di lingua; un nome che l'elenco delle reputazioni contiene due volte deve dare la stessa risposta per entrambi | i testi francesi scrivono alcuni nomi in minuscolo (`concordat de Valdrakken`); i testi tedeschi scrivono uno spazio unificatore dove l'elenco scrive uno spazio (`Schwarzmeer AG`), e l'elenco francese ne usa uno in alcuni nomi. Alcuni testi mettono un articolo davanti a un nome che l'elenco scrive senza (`The Golden Lotus`, `Les Souffrenuit`, `Los Defensores del Honor`): 15 offerte nella 12.1.7. `Cartello degli Acqualorda` sta due volte nell'elenco |
| un clic che non imposta alcun punto di destinazione, perché non è nota alcuna posizione, toglie l'ultimo dell'add-on | nessuna freccia può guidare a un mercante diverso da quello dell'ultimo clic |
| l'add-on termina la navigazione del gioco che ha attivato, anche quando guidava a decorazioni che tracci tu; ricorda cosa ha attivato con l'ultimo clic, non chi l'ha attivato per ultimo | un clic può guidare a una decorazione che tracci già; la sua freccia deve comunque finire con il prossimo clic che guida altrove. Per sapere chi l'ha attivata per ultimo servirebbero gli eventi di guida del gioco, non testati nel gioco, e un errore lì lascerebbe accesa la freccia dell'add-on. Svantaggio: un tracciamento o una navigazione attivati dall'add-on, che disattivi e riattivi, finiscono con il prossimo clic nell'add-on che guida a un'altra decorazione o non imposta alcun punto di destinazione |
| una riga di edificio della guarnigione blocca; la sua parola è nei file di lingua | il mercante sta solo in quell'edificio, e l'add-on non guarda nella guarnigione; nessuna stringa del gioco è la parola dell'etichetta in ogni lingua |
| con un prezzo da festività, la riga di festività del testo è lasciata al calendario | i testi della Festa della Birra dicono `Ottenibile solo durante la Festa della Birra`, proprio ciò che controlla il calendario; la riga da sola bloccherebbe la decorazione tutto l'anno |
| un'impresa conta per ogni mercante della sua decorazione | appartiene alla decorazione; in 10 testi solo il primo di più mercanti la nomina |
| le righe di missione e di grado di Fama contano solo per le decorazioni che `VendorNeeds.lua` non contiene, e allora bloccano | un add-on non può vedere una missione dal suo nome. Dove la condizione del mercante è nota, la riga non aggiunge nulla: per 99 decorazioni nomina una caccia alle decorazioni che i mercanti non chiedono. Svantaggio: una decorazione di una patch successiva con una riga di questo tipo non conta come acquistabile, anche quando la missione è solo un'altra fonte |
| una voce di `VendorNeeds.lua` vale per ogni mercante della sua decorazione, tranne quelli la cui riga in `VendorSpots.lua` la ha come `free` | sono note tre decorazioni i cui mercanti chiedono cose diverse; non vale la pena mettere il nome di un mercante in ogni voce |
| le righe di festività e del negozio, i mercanti dei Viaggi nel Tempo e i commercianti delle Iniziative bloccano | un add-on non può vedere quanto dura «subito prima» di una festività, cosa hai comprato nel negozio, o quali Viaggi nel Tempo o quale Iniziativa sono in corso; la scelta più sicura |
| i mercanti delle festività si riconoscono dal loro prezzo e vengono controllati con il calendario | solo i mercanti delle festività accettano Fiocchi di Neve Incantati, Gettoni della Festa della Birra e Dolcetti. La festività viene riconosciuta dal suo id e dalle sue icone nel calendario, che le sue copie regionali condividono. Svantaggio: il calendario si carica su richiesta, quindi la prima ricerca dopo l'accesso può mostrarli come non verificabili |
| i mercanti dei Viaggi nel Tempo si riconoscono dal Distintivo Fuoritempo, i commercianti delle Iniziative dal Buono della Comunità | solo loro lo accettano |
| un clic traccia una decorazione del mercante, prima una che il giocatore traccia già | i punti sulla mappa e il Tracciatore degli obiettivi di Blizzard chiedono la posizione di un mercante solo per contenuti tracciati; non è testato se il gioco risponde per decorazioni non tracciate. Una decorazione già tracciata non occupa un nuovo posto dei 15 che il gioco consente |
| la chat dice che il gioco guida «se conosce la strada» | l'add-on non chiede al gioco se conosce un percorso: `C_ContentTracking.IsNavigable` non è testato nel gioco. Dove non ne conosce, lo dice il Tracciatore degli obiettivi del gioco |
| una risposta del tracciamento senza zona conta solo quando il testo contiene il nome del mercante | nella 12.1.7 i dati elencano cinque mercanti senza zona per 83 decorazioni, con un mercante di prova (`Decor Z. Tauren`) come unico per 19 di esse; se elencati, guiderebbero dove non c'è nessuno |
| una ricerca legge 100 voci del catalogo per fotogramma; l'elenco delle imprese viene letto in un fotogramma | misurato offline sui dati della 12.1.7, sostituto del gioco compreso: da 15 a 24 ms per fotogramma per circa 30 fotogrammi, e una volta per sessione circa 20 ms in più per l'elenco dei mercanti e da 80 a 130 ms per l'elenco delle imprese. Distribuire l'elenco su più fotogrammi richiederebbe un secondo percorso accanto a quello del catalogo; un solo fotogramma lungo e noto è il rischio minore |
| la ricerca dei mercanti prova due numeri; quando il testo della decorazione non nomina nessuno dei due mercanti, conta solo la risposta al numero del tracciamento | il gioco non documenta quale si aspetta; decide il testo della decorazione. Il numero proprio della decorazione può appartenere a un altro elemento della collezione, il cui mercante verrebbe mostrato nell'elenco. Elimina l'altro numero appena `/decorscout debug` mostra la risposta nel gioco |

## Provarlo nel gioco

Esegui questo in PowerShell dalla cartella del repository. Cambia il percorso se il tuo gioco è installato
altrove.

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\install.ps1 -AddOns "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns"
```

Lo script copia `apps\desktop` in `...\Interface\AddOns\decor-scout`, senza la cartella `tests` e il file
`VERSION`, e rimuove da quella cartella i file che non appartengono più all'add-on. Nient'altro in `AddOns`
viene toccato. Si ferma con un messaggio se la cartella `AddOns` non esiste. Per i file modificati basta
`/reload`; un file nuovo o un TOC modificato richiede il riavvio del gioco.

`/decorscout debug` mostra i contatori dell'ultima ricerca; vedi
[Risoluzione dei problemi](troubleshooting.md).
