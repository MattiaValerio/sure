# Primo rilascio personale senza backup

Per il primo rilascio destinato a Mattia e tre amici, il proprietario sceglie di non configurare backup per ridurre la gestione operativa, non disponendo di archiviazione esterna al VPS. I volumi persistenti conservano i dati durante la sostituzione dei container, ma un guasto del VPS o la cancellazione dei volumi possono causare una perdita definitiva dei dati, esplicitamente accettata.

Questa decisione sostituisce, per questa installazione, il requisito di backup e prova di ripristino prima del rilascio condiviso previsto dalla guida di manutenzione del fork. Non abilita backup locali impliciti e non modifica i requisiti di verifica del codice o di revisione delle migrazioni.

La superficie interessata è la configurazione di deploy del fork. Dopo aggiornamenti upstream, verificare che lo stack non attivi servizi o pianificazioni di backup e mantenga i volumi persistenti di database, file caricati e Redis.
