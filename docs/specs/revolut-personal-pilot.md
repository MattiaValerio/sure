## Problem Statement

L'Utente vuole collegare i propri Conti Revolut a Sure con un'esperienza semplice come quella già provata con Trade Republic, senza dover copiare manualmente saldi e movimenti. L'obiettivo complessivo comprende conti in valuta, risparmi e depositi, investimenti e crypto; la presenza di un collegamento bancario non garantisce però che tutti questi prodotti siano accessibili.

Sure dispone già di un'integrazione Enable Banking e di gestione di particolarità di Revolut Italia. Occorre verificarne il funzionamento sul conto personale del proprietario dell'installazione e misurare la copertura effettiva, prima di estendere il servizio ad altri Utenti o realizzare ulteriori integrazioni.

## Solution

Preparare e validare una prova personale tramite il percorso Enable Banking esistente: selezione di Revolut per il paese del conto, autorizzazione presso Revolut, ritorno a Sure, configurazione dei Conti disponibili e importazione dei dati esposti dal consenso.

Il risultato della prova deve distinguere i prodotti importati, quelli non restituiti e quelli la cui disponibilità resta da verificare. Una copertura parziale è accettata come primo passo, senza presentarla come copertura completa di Revolut. Non è richiesto un QR identico a Trade Republic: è accettato il flusso di autorizzazione offerto da Enable Banking e Revolut.

La consegna include istruzioni ripetibili per configurare e svolgere la prova, eventuali correzioni mirate necessarie al percorso esistente e un resoconto privo di dati finanziari personali o segreti. Se il percorso funziona già, non occorre introdurre nuove funzionalità solo per produrre una modifica al codice.

## User Stories

1. As an Utente, I want to collegare il mio Revolut personale a Sure, so that posso consultare le mie finanze nello stesso posto.
2. As an Utente, I want to autorizzare il collegamento presso Revolut, so that posso concedere l'accesso senza comunicare a Sure le mie credenziali bancarie.
3. As an Utente, I want to completare il flusso disponibile anche senza QR, so that posso ottenere il collegamento con pochi passaggi.
4. As an Utente, I want to selezionare Revolut nel paese pertinente, so that il collegamento utilizzi l'istituto disponibile per il mio conto.
5. As an Utente, I want to vedere tutti i Conti restituiti dal consenso, so that posso scegliere quali importare senza perderne alcuni implicitamente.
6. As an Utente, I want to mantenere distinti i Conti nelle diverse valute, so that saldi e movimenti conservino la valuta corretta.
7. As an Utente, I want to importare i saldi dei Conti collegati, so that Sure rappresenti i dati disponibili dalla banca.
8. As an Utente, I want to importare lo storico dei movimenti disponibile, so that posso ricostruire entrate e uscite entro i limiti della fonte.
9. As an Utente, I want to conoscere il periodo storico effettivamente ottenuto, so that non scambi dati mancanti per assenza di movimenti.
10. As an Utente, I want to aggiornare nuovamente il collegamento, so that Sure acquisisca i nuovi dati.
11. As an Utente, I want to ripetere una sincronizzazione senza duplicare Conti o movimenti, so that i totali rimangano attendibili.
12. As an Utente, I want to vedere correttamente il passaggio da movimento pendente a contabilizzato quando esposto e abilitato, so that la stessa operazione non venga conteggiata due volte.
13. As an Utente, I want to poter scegliere o associare i Conti tramite la configurazione esistente, so that il collegamento rispetti l'organizzazione delle mie finanze.
14. As an Utente, I want to comprendere quali prodotti Revolut sono effettivamente disponibili, so that non consideri completo un patrimonio importato solo in parte.
15. As an Utente, I want to conoscere separatamente l'esito per risparmi, depositi, investimenti e crypto che possiedo, so that possiamo pianificare le fonti mancanti.
16. As an Utente, I want to poter annullare o riprovare un'autorizzazione fallita, so that un tentativo non riuscito non impedisca il collegamento successivo.
17. As an Utente, I want to riconoscere una sessione scaduta o un consenso da rinnovare tramite il percorso esistente, so that posso ripristinare la sincronizzazione.
18. As an Utente, I want to ricevere un esito comprensibile quando non vengono restituiti Conti o dati, so that non interpreti una mancata acquisizione come un saldo nullo.
19. As an Utente, I want to mantenere i dati nei confini del mio Nucleo e delle autorizzazioni dei miei Conti, so that altri Utenti non ottengano accessi aggiuntivi dal collegamento.
20. As an amministratore dell'installazione, I want to configurare Enable Banking senza pubblicare chiavi o dati personali, so that la prova possa essere svolta in sicurezza.
21. As an amministratore dell'installazione, I want to ottenere diagnostica utilizzabile per gli errori della prova, so that posso distinguere problemi di configurazione, consenso e importazione.
22. As an proprietario dell'installazione, I want to conoscere i limiti della modalità personale gratuita, so that non la presenti come soluzione già disponibile per tutti gli Utenti.
23. As an manutentore, I want to disporre di una procedura e di un resoconto ripetibili, so that posso verificare il collegamento dopo modifiche o aggiornamenti upstream.

## Implementation Decisions

- Questa prima spec riguarda la prova sul conto personale del proprietario. Il collegamento per gli altri Utenti e la copertura di tutti i prodotti restano obiettivi successivi, non condizioni già soddisfatte.
- Riutilizzare il controller dei collegamenti Enable Banking, il modello di collegamento e il percorso esistente di importazione, elaborazione e sincronizzazione. Non costruire un client Revolut diretto né replicare il protocollo QR Trade Republic.
- Verificare il catalogo corrente di istituti tramite Enable Banking per paese e utenza personale prima della prova; la presenza di Revolut in una directory esterna non sostituisce questa verifica.
- Documentare registrazione dell'applicazione, configurazione di application ID e chiave privata, URL di ritorno autorizzato e abilitazione dei propri conti in produzione limitata. Riutilizzare la configurazione già supportata da Sure; mantenere chiavi e dati personali fuori dal repository.
- Preservare le protezioni esistenti di stato dell'autorizzazione, ritorno dal provider, associazione del collegamento e controllo degli accessi. Usare Current.user e Current.family e rispettare titolarità e condivisioni dei Conti.
- Importare tutti i Conti restituiti e scelti dall'Utente attraverso la configurazione esistente, mantenendo identificatori, valute e semantica dei saldi. Non assimilare prodotti non restituiti a Conti vuoti.
- Preservare il comportamento esistente di riconciliazione dei movimenti pendenti e contabilizzati, deduplicazione e gestione degli identificatori variabili di Revolut. Correggere solo difetti dimostrati dalla prova o dai test pertinenti.
- Non introdurre nuovi endpoint pubblici, contratti API, dipendenze o migrazioni come requisito della prova. Valutare eventuali necessità emerse esplicitamente, evitando una nuova infrastruttura per una singola banca.
- Usare la diagnostica DebugLogEntry per problemi recuperabili e risposte parziali rilevanti, con contesto del Nucleo e del provider quando disponibile e senza segreti.
- Consegnare un resoconto con data, paese e istituto, esito di autorizzazione, prodotti posseduti confrontati con quelli restituiti, valute, intervallo storico, prima importazione, seconda sincronizzazione e limiti osservati. Riportare esiti aggregati e anonimizzati; non pubblicare payload reali o identificativi finanziari.
- Per ciascuna categoria di prodotto distinguere: importata e verificata; non restituita nella prova; non verificabile perché non posseduta o non testata. Un prodotto non restituito non dimostra l'impossibilità di accedervi con altre fonti.
- La prova reale richiede l'intervento del titolare per il consenso. In assenza di configurazione o consenso, consegnare quanto preparabile e indicare precisamente il blocco: non dichiarare completata la validazione reale usando soltanto mock o sandbox.

## Testing Decisions

- Confine principale proposto: flusso applicativo dall'avvio del collegamento e callback fino ai Conti e movimenti osservabili dopo la sincronizzazione. Sostituire soltanto Enable Banking al confine esterno; eseguire i job pertinenti in modo controllato nei test.
- Riutilizzare Rails Minitest, fixture e Mocha. I test devono osservare autorizzazioni, risposte, dati e comportamento alla ripetizione, senza replicare l'implementazione o imporre l'ordine interno delle chiamate.
- Esiste già copertura delle richieste di autorizzazione, callback, replay, tentativi paralleli, configurazione dei Conti e associazioni; esistono inoltre test dell'importatore per saldi pendenti, identificatori variabili, deduplicazione e errori. Estendere questa copertura solo per lacune o regressioni rilevanti alla prova, senza duplicarla.
- Coprire al livello applicativo più alto praticabile: autorizzazione e importazione riuscite con più Conti/valute, ripetizione senza duplicati, rifiuto di callback non valida e accesso da Nucleo estraneo. Verificare errori e acquisizioni parziali nelle suite esistenti più adatte.
- Per dettagli finanziari difficili da dimostrare nel flusso completo, riutilizzare i test comportamentali esistenti dell'importatore, in particolare pending-to-booked e saldi Revolut. Non introdurre nuove astrazioni solo per i test.
- Eseguire una verifica reale personale separata: confrontare saldi secondo la relativa semantica, movimenti e valute con Revolut e ripetere una sincronizzazione. Documentare limiti storici e prodotti mancanti. I test automatici non attestano la copertura commerciale del provider.
- Eventuali registrazioni VCR devono essere depurate da credenziali, sessioni e dati personali. Non rendere i test dipendenti dal conto reale del proprietario.
- Se vengono modificati codice o UI, eseguire i controlli previsti dal repository, inclusi tutti i controlli pre-PR prima di aprire una PR. Per la sola stesura della spec non occorre eseguire la suite applicativa.

## Out of Scope

- Accesso senza restrizioni da parte degli altri Utenti, contrattazione Enable Banking, KYB e acquisto di servizi.
- Garanzia di gratuità per l'installazione condivisa o di copertura completa di Revolut tramite Open Banking.
- Nuove integrazioni per titoli, crypto, risparmi o depositi non restituiti; nuovi importatori di file. Saranno valutati dopo la matrice di copertura della prova.
- Replica esatta del QR Trade Republic, automazione di credenziali o protocolli retail Revolut non documentati.
- Pagamenti, trasferimenti o operazioni dispositive su Revolut.
- Modifiche al modello di condivisione dei Conti, deploy, migrazioni automatiche e avvio del server Rails.

## Further Notes

Le decisioni di perimetro sono state confermate nella sessione di definizione: obiettivo di tutti i prodotti, intermediario accettato, copertura progressiva accettata e prova personale come primo passo.

Fonti da ricontrollare al momento della prova:

- [Enable Banking FAQ](https://enablebanking.com/docs/faq/): modalità personale limitata e condizioni per la produzione senza restrizioni.
- [Enable Banking Accounts API](https://enablebanking.com/accounts-api/): accesso ai propri conti.
- [Enable Banking API reference](https://enablebanking.com/docs/api/reference/): catalogo istituti, consenso, sessioni, Conti, saldi e transazioni. La presenza di un tipo di risparmio nello schema non prova la copertura Revolut.
- [Revolut su Open Banking Tracker](https://www.openbankingtracker.com/enablebanking/revolut): indicazione secondaria di supporto, non prova dell'accesso a tutti i prodotti.

Completamento: procedura pronta e prova reale documentata con prima importazione, ripetizione e copertura osservata. Eventuali impedimenti devono essere espliciti; un tentativo bloccato non equivale a una prova riuscita. La prima spec può evidenziare prodotti scoperti senza considerarli implementati o rinunciare all'obiettivo finale.
