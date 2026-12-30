# Diario delle scelte

Per ogni scelta: cosa ho deciso, perché, e cosa ho scartato.

## Dati

### Catalogo AIFA filtrato e pubblicato come JSON (dicembre)
- **Cosa:** uno script Node legge il CSV AIFA delle confezioni (160.075 righe),
  tiene solo i farmaci da farmacia di uso domestico e produce `farmaci.json`
  (8.508 confezioni, circa 3 MB, circa 165 KB compresso), pubblicato su GitHub Pages.
- **Perché:** il CSV completo è troppo grande per un'app e contiene farmaci ospedalieri
  e iniettabili inutili in casa. GitHub Pages è gratuito, usa HTTPS e permette
  di scaricare il file anche dalla versione web dell'app.
- **Scartato:** scaricare il CSV direttamente nell'app (troppo pesante, da filtrare ogni volta).

### Niente login, dati solo sul dispositivo
- **Cosa:** il catalogo si scarica dalla rete; l'armadietto resta in locale.
- **Perché:** indicazione del professore; un account non aggiunge valore all'esame.
  In più i farmaci di una persona sono dati sanitari (categoria particolare per il GDPR):
  tenerli sul dispositivo evita il problema alla radice.
- **Limite consapevole:** armadietti separati su telefono e browser.

## Architettura

### Codice diviso in strati: models / data / state / ui
- **Perché:** ogni strato ha un compito solo. Le schermate non sanno dove sono salvati
  i dati; i modelli non sanno niente dell'interfaccia.
- **Esempio:** aggiungendo Hive non ho cambiato nessuna schermata.

### Oggetti immutabili con copyWith
- **Perché:** con le interfacce reattive l'interfaccia si ricostruisce dallo stato.
  Creare un oggetto nuovo a ogni modifica rende il cambiamento chiaro e sicuro.

### Scadenza effettiva = la prima tra scadenza stampata e apertura + giorni di validità
- **Perché:** un farmaco aperto può scadere prima della data sulla scatola.
  I calcoli sono in UTC sulle sole date, per evitare errori con l'ora legale.

## Stato: Riverpod

- **Cosa:** Notifier per l'armadietto e le impostazioni, più un provider derivato
  per le confezioni in uso, ordinate per scadenza.
- **Perché:** lo stato è condiviso da più schermate. Riverpod lo rende disponibile
  in tutto l'albero senza passarlo di widget in widget (stesso principio degli
  InheritedWidget). `watch` per osservare, `read` per agire.
- **Scartato:** setState (solo stato locale), Provider (meno sicuro ai tipi),
  generazione di codice di Riverpod (passaggio in più non necessario).

## Salvataggio: Hive (hive_ce)

- **Cosa:** database chiave-valore locale; box `armadietto` (chiave = id della
  confezione, valore = toJson) e box `impostazioni`.
- **Perché:** Dart puro, funziona uguale su Android e web (IndexedDB); nessun SQL.
  Uso hive_ce perché il pacchetto hive originale non è più mantenuto.
- **Scartato:** shared_preferences (solo piccole impostazioni), sqflite (sul web non
  funziona da solo, richiede SQL), adapter di Hive (salvare mappe con toJson è più semplice).
- **Dettaglio:** i box si aprono una volta nel main, prima di runApp; poi lettura e
  scrittura sono immediate.

### Repository tra Notifier e Hive
- **Perché:** è l'unico punto che conosce Hive. Nei test lo sostituisco con un
  repository finto in memoria (override del provider), quindi i test girano senza database.
- **Vantaggio futuro:** passare a un backend con login cambierebbe solo questo strato.

### Tutte le modifiche passano da `aggiorna`
- **Perché:** `aggiorna` salva e aggiorna lo state insieme. Le azioni come segnaAperta
  e segnaFinita lo usano, quindi il salvataggio non si può dimenticare.

  ## Navigazione: go_router

### go_router invece del semplice Navigator
- **Cosa:** ogni pagina ha un indirizzo: `/` per l'Armadietto, `/confezione/:id` per il Dettaglio.
- **Perché:** l'app deve funzionare anche sul web. Con il solo `Navigator.push`
  l'indirizzo del browser non cambia: ricaricando la pagina (F5) si torna sempre
  all'inizio, e il tasto indietro del browser funziona male. Con go_router ogni
  pagina ha il suo URL, quindi F5, preferiti e tasto indietro funzionano come in
  un sito vero. Su Android il comportamento è lo stesso, con lo stesso codice.
- **In più:** tutte le pagine sono dichiarate in un solo file (`router.dart`),
  come le Routes di Angular. Pacchetto ufficiale del team Flutter, indicato a lezione.
- **Scartato:** Navigator con push/pop (nessun URL sul web).

### Il Dettaglio riceve solo l'id, non la confezione
- **Perché:** l'id arriva dall'indirizzo, e il Dettaglio cerca da solo la confezione
  nell'armadietto (provider). Così la pagina funziona anche se viene aperta
  direttamente dall'URL o ricaricata con F5, quando non c'è nessun oggetto da
  passare. Se la confezione non esiste (URL sbagliato o confezione eliminata)
  mostra un messaggio e il pulsante per tornare all'elenco.

### Il Dettaglio è una sotto-rotta di "/"
- **Perché:** dice a go_router che il Dettaglio sta "sopra" l'Armadietto. Anche
  aprendolo direttamente dall'indirizzo, sotto c'è l'elenco: la freccia indietro
  compare e funziona.

### Sempre `context.go`, non `context.push`
- **Perché:** `go` va a un indirizzo e ricostruisce la pila delle pagine dalla mappa
  delle rotte, aggiornando sempre l'URL del browser. `push` mette una pagina sopra
  l'altra e, sul web, di base non aggiorna l'URL.

### Indirizzi con il # (strategia predefinita)
- **Perché:** la parte dopo il `#` la legge solo l'app, mentre il server vede sempre
  lo stesso indirizzo. Su GitHub Pages ricaricare una pagina interna non dà errore 404.
- **Scartato:** indirizzi senza # (più eleganti, ma su GitHub Pages un refresh dà 404).

## Material: migrazione a material_ui
- **Cosa:** gli import `package:flutter/material.dart` sono stati sostituiti con
  `package:material_ui/material_ui.dart` (con `dart fix --apply`).
- **Perché:** da Flutter 3.50 Material è un pacchetto separato dal framework e il
  vecchio import è deprecato. go_router usa già il nuovo pacchetto: mescolare le due
  librerie causava un errore (l'AppBar non trovava le MaterialLocalizations), perché
  per Dart sono tipi diversi. Migrando tutta l'app il problema è sparito.

  ## Logica delle confezioni

### Funzioni pure nello strato models (operazioni.dart)
- **Cosa:** `apriScatola` e `usaUnita` ricevono una confezione e ne restituiscono
  una nuova (o due), senza salvare niente. Il Notifier le applica, salva nel
  repository e aggiorna lo state.
- **Perché:** la logica si testa da sola, senza Riverpod né Hive, e il Notifier
  resta semplice. Le ho scritte e provate prima in DartPad.
- **Nomi diversi dalle azioni** (usaUnita / segnaUso): con lo stesso nome, dentro
  il Notifier la chiamata si riferirebbe all'azione stessa (shadowing).

### Aprire una confezione da più scatole la divide in due voci
- **Cosa:** una voce aperta (quantità 1, stesso id) e una con le scatole restanti
  chiuse (id nuovo).
- **Perché:** ogni scatola aperta ha la sua data di apertura e quindi la sua
  scadenza effettiva. L'id nuovo serve perché in Hive l'id è la chiave: con lo
  stesso id una voce sovrascriverebbe l'altra.

### Compresse e bustine si contano (unitaTotali, unitaRimaste)
- **Cosa:** "Segna uso" toglie un'unità. Finita una scatola si passa alla
  successiva; finita l'ultima, la confezione è finita.
- **Campi nullable:** null = prodotto che non si conta (sciroppi, colliri).
  Così anche le confezioni salvate prima di questa modifica, senza questi campi,
  si leggono ancora senza errori (migrazione dei dati).

### Test prima del codice
- Per il passaggio alla scatola successiva ho scritto prima il test e poi il
  codice che lo fa passare (test-driven development).

## Dettaglio

- **Azioni diverse a seconda della confezione:** scaduta → solo avviso e
  "Segna come smaltito" (un farmaco scaduto non si deve usare né aprire);
  compresse/bustine → "Segna uso"; altre chiuse → "Segna come aperta"
  (o "Apri una scatola" se sono più di una).
- **All'apertura si chiedono i giorni di validità** con un dialogo: il valore
  è scritto sul foglio illustrativo e cambia da farmaco a farmaco.
- **Il dialogo è uno StatefulWidget:** il testo scritto è stato effimero
  (appartiene solo al dialogo, non va salvato), quindi niente Riverpod.
  Il TextEditingController viene liberato in dispose().
- **Elimina chiede conferma**, perché non si può annullare.
- **Date in italiano con funzioni nostre (formati.dart)** invece del pacchetto
  intl: per due formati è più semplice e non serve configurare la lingua.

  ## Aggiungi

- **Modulo con Form e validator:** ogni campo dice se è valido (null = ok,
  altrimenti il testo dell'errore); il Form li controlla tutti insieme.
- **ConsumerStatefulWidget:** i campi del modulo sono stato effimero (State),
  e serve Riverpod per salvare nell'armadietto.
- **La scadenza si sceglie dal calendario** (showDatePicker), non si scrive:
  niente date sbagliate o in formati diversi.
- **App in italiano** con GlobalMaterialLocalizations.delegates (da material_ui):
  calendario, pulsanti e suggerimenti di sistema in italiano.
- **SnackBar con persist: false:** da Flutter 3.35 le SnackBar con un'azione
  non si chiudono più da sole; l'ho reimpostato per l'"Annulla" dell'eliminazione.
- **r e R:** il router è una variabile globale, quindi le sue modifiche si vedono
  solo con il riavvio completo (R), non con l'hot reload (r).
  - **Lo stesso modulo per aggiungere e modificare:** con un id (rotta
  /confezione/:id/modifica) parte già compilato e salva con aggiorna;
  senza id parte vuoto e salva con aggiungi. Un solo modulo da mantenere.
- **I campi si riempiono in initState**, che viene eseguito una volta sola:
  in build si riscriverebbero a ogni setState. Si usa ref.read (non watch):
  i dati servono una volta, all'apertura.
- **applicaModifiche invece di copyWith:** copyWith non può rimettere un campo
  a null (null significa già "lascia com'è"), quindi non permetterebbe di
  togliere le unità a una confezione che non si conta più.
- **La modifica è una sotto-rotta del Dettaglio:** la freccia indietro torna
  al Dettaglio.

  ## Catalogo AIFA

- **Scaricato con il pacchetto http da GitHub Pages**, una sola volta: poi è
  salvato in Hive (box "catalogo") e l'app funziona anche offline.
- **Salvato come testo intero sotto una chiave sola:** il catalogo si usa e si
  aggiorna sempre tutto insieme; una chiave è più semplice di 8.508 voci.
- **Prima si verifica, poi si salva:** se il download è rovinato, fromJson dà
  errore e il catalogo vecchio resta intatto.
- **AsyncNotifier:** lo stato è un AsyncValue (caricamento / errore / pronto);
  la schermata lo mostra con .when, che obbliga a gestire tutti e tre i casi.
  L'attesa si mostra con una rotellina senza bloccare l'app (async first).
- **Permesso INTERNET nel manifest Android:** in debug è automatico, nella
  versione finale va dichiarato (le app dichiarano i permessi in anticipo).
- **Test:** con un repository finto verifico che la rete si usi una volta sola.

## Foglio illustrativo

- **Pulsante nel Dettaglio con url_launcher** (pacchetto ufficiale, funziona su
  web e Android). Compare solo per i farmaci del catalogo: quelli inseriti a mano
  non hanno foglio illustrativo.
- **Il PDF viene scaricato, non mostrato:** il sito AIFA lo invia come allegato
  (intestazione Content-Disposition), quindi il browser lo scarica. Ho scartato
  un visualizzatore esterno (manderebbe a terzi i farmaci consultati: privacy) e
  un lettore PDF nell'app (pesante, e sul web bloccato dal CORS del sito AIFA).
  Ho reso chiara l'etichetta: "Scarica il foglio illustrativo (PDF)".
- **Manifest Android:** da Android 11 l'app deve dichiarare con quali app vuole
  interagire (blocco queries, link https). I permessi si dichiarano in anticipo.
- **context.mounted dopo l'await**, prima di mostrare la SnackBar di errore.

## Confezione già aperta (nel modulo)

- **Serve per le confezioni aperte in passato**, ad esempio quando si inserisce
  per la prima volta ciò che si ha in casa. "Segna come aperta" nel Dettaglio
  userebbe la data di oggi e sbaglierebbe la scadenza effettiva.
- **Solo per confezioni nuove e non contabili:** per compresse e bustine conta
  l'uso, non l'apertura.
- **La data di apertura non può essere nel futuro** (lastDate del calendario):
  l'errore è impossibile in partenza, senza validator.
- **Il salvataggio riusa segnaAperta** dopo aggiungi (scritto da me): anche una
  confezione multipla inserita come già aperta si divide da sola (apriScatola),
  senza duplicare la logica.
- **Controllo !_contabile nel salvataggio:** se si accende "già aperta" e poi
  "si contano", l'interruttore sparisce ma _giaAperta resta true. Lo stato può
  restare "sporco" anche quando un campo non è più visibile.

  ## Impostazioni

- **Tema chiaro/scuro/sistema salvato in Hive** con lo stesso schema dei giorni
  di preavviso (repository → Notifier → test). Si salva il nome dell'enum
  (ThemeMode.name); rileggendo, se il valore non è valido si usa "sistema".
- **App è un ConsumerWidget che osserva il tema:** cambiandolo, l'intera app si
  ricostruisce con i nuovi colori (UI = f(stato)).
- **Slider per i giorni di preavviso** (la "trackbar" della teoria), da 7 a 90,
  con valori discreti; i bollini dell'elenco si aggiornano subito.
- **SegmentedButton per il tema**, come nella bozza.
- **aggiorna() del catalogo con try/catch:** se l'aggiornamento fallisce (senza
  rete) resta il catalogo di prima, invece di finire in errore. Restituisce un
  bool, così la schermata mostra "aggiornato" o "non riuscito".
- **"Aggiornamento in corso" è stato effimero** della sola scheda
  (ConsumerStatefulWidget); dopo l'await si controlla mounted.

  ## Grafica: Stile 5

- **Scelto tra 4 proposte** (con Daniele): sfondo crema, intestazione menta,
  card bianche con ombra calda, verde petrolio per le azioni.
- **Tutto nel tema (tema.dart):** una funzione costruisce tema chiaro e scuro;
  i temi dei componenti (card, barre, pulsanti, campi) cambiano l'aspetto di
  tutta l'app senza toccare le schermate. ColorScheme.fromSeed genera la palette,
  copyWith impone i colori esatti della bozza.
- **Ombre con significato (Material):** la card dei contatori ha più ombra delle
  righe perché sta "più in alto"; nel tema scuro niente ombre, separano i toni.
- **Contatori scaduti / in scadenza / a posto** con contaPerStato (funzione pura,
  testata), in una card sovrapposta all'intestazione con uno Stack.
- **Accessibilità:** icone negli stati (lo stato non dipende solo dal colore),
  Semantics sui contatori per i lettori di schermo.
- **Stato vuoto come invito all'azione** (icona, spiegazione, pulsante Cerca).
- **Font di sistema** invece di quelli della bozza: niente download, l'app
  funziona offline.
- **Nota sul foglio AIFA** sotto i pulsanti, per non spezzare il gruppo delle azioni.

## Ambiente di sviluppo

### Telefono reale + Chrome, niente emulatore
- **Perché:** il mio PC ha un processore ARM, e l'emulatore Android non è supportato
  su Windows ARM. Sviluppo in Chrome e provo su Android con il telefono via USB.
