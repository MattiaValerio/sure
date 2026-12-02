# Installazione personale con Coolify

Sure è installato su [sure.mattiavalerio.dev](https://sure.mattiavalerio.dev) per Mattia e tre amici. Ogni persona gestisce finanze indipendenti in un proprio nucleo. Il proprietario gestisce il VPS, Coolify e il DNS; l'applicazione usa risorse e volumi dedicati.

## Configurazione del rilascio

Il rilascio iniziale del 2 dicembre 2026 usa il commit del fork `5f31a17f585705d471ca35e683414aeb46d28ba1`. La risorsa è un servizio Compose nel progetto **Sure**, ambiente **production**, in [Coolify](https://coolify.mattiavalerio.dev/project/hrcgj1cdliuf5bubtf46mjis/environment/w45inmlwbuaci17bmzrellei/service/yrdjwnzwpsa0dwen5dckhhcm).

L'aggiornamento della chat del 2 dicembre 2026 usa il commit `fa4c4017290389a464466d625f2465d0eebbc7cc`, pubblicato sul branch `fix/chat-language-and-footer` del fork. Rimuove la dicitura sotto l'input e usa la lingua del profilo nelle risposte dell'assistente, con fallback alla lingua del nucleo. La suite Rails completa ha superato 19.780 test con 118.791 asserzioni, zero errori e zero fallimenti; 9 test sono stati saltati. Ruby, ERB e YAML sono stati verificati. Sul sito è stata verificata la nuova revisione, l'assenza della dicitura e una risposta in italiano a una domanda in inglese. La conversazione di prova è stata eliminata. Nessuna migrazione aggiunta.

Il successivo aggiornamento del 2 dicembre 2026 usa il commit `b87daa8598150c22222c8ef94ba135a8a795a653`, sul branch `chore/publish-local-customizations`. Pubblica configurazione locale, hosting e documentazione del fork, rimuove i collegamenti Discord e la versione dal menu, collega il changelog alle release del fork e imposta la sfocatura privacy a 5 px. Entrambi i riferimenti al sorgente in Coolify sono fissati a questo commit. La suite Rails ha superato 19.780 test con 118.792 asserzioni, zero errori e fallimenti e 9 test saltati; i 20 test di sistema pertinenti hanno superato 98 asserzioni. Lint Ruby dei file interessati, ERB, Biome lint, Brakeman e configurazioni Compose sono passati. Il controllo generale Biome format segnala 77 errori preesistenti in file JavaScript non modificati. Sul sito sono stati verificati navigazione e privacy, `/up`, i controlli live AI/PDF/embeddings e una nuova verifica del worker, risultata Passing e Matches web. Nessuna migrazione aggiunta. La spec Revolut documenta il lavoro futuro: questo rilascio non aggiunge una nuova integrazione Revolut.

- [compose.coolify.yml](../../compose.coolify.yml) contiene web, worker Sidekiq, PostgreSQL 16 con pgvector e Redis 7.4.
- [compose.coolify.env.example](../../compose.coolify.env.example) elenca le variabili; i valori segreti sono conservati in Coolify.
- `SURE_BUILD_CONTEXT` punta a `https://github.com/MattiaValerio/sure.git#<commit>` e `SOURCE_COMMIT` contiene lo stesso commit. Web e worker compilano lo stesso sorgente e riutilizzano la cache Docker.
- Il proxy Coolify inoltra `https://sure.mattiavalerio.dev` alla porta interna 3000 del servizio `web`. Lo stack non pubblica porte direttamente sul VPS.
- I volumi conservano database, file caricati e Redis. Non costituiscono un backup: questa installazione non configura backup, secondo [la decisione del proprietario](../adr/0001-no-backups-for-initial-personal-deployment.md).

## AI ed email

OpenRouter usa la chiave dedicata **Sure VPS** nello workspace **Default Workspace** dell'account autenticato, con limite di **10 USD al mese**. Il limite è impostato sul provider. Chat, strumenti e PDF usano `google/gemini-2.5-flash-lite`; gli embeddings usano `openai/text-embedding-3-small`, con 1536 dimensioni. Il database conserva l'indice pgvector; il contenuto necessario alle richieste viene inviato a OpenRouter e al fornitore del modello.

Resend usa `smtp.resend.com`, porta 465, utente `resend`, TLS implicito e chiave API come password. Il mittente è configurato in Coolify su `mattiavalerio.dev`, verificato in Resend. L'autenticazione SMTP è stata verificata senza inviare email di prova; la consegna nella casella non è stata verificata.

## Accesso degli amici

La registrazione è **solo su invito**, con **nessuna famiglia predefinita**. In **Self-Hosting → Codici invito** sono disponibili tre codici monouso. Ogni amico apre [Crea account](https://sure.mattiavalerio.dev/registration/new), inserisce il proprio codice e crea il proprio nucleo.

Gli inviti alla famiglia aggiungono persone al nucleo dell'invitante e non vanno usati per questi accessi indipendenti. L'amministratore del VPS può tecnicamente accedere ai dati memorizzati; la separazione dei nuclei riguarda i permessi dell'applicazione.

## Verifiche e aggiornamenti

Il primo rilascio ha superato compilazione, avvio, accesso amministratore, risposta della chat, controlli live per strumenti e PDF, storage pgvector, embeddings e verifica AI del worker. La configurazione Compose supera `docker compose config --quiet`. La suite Rails completa non è stata eseguita durante questo deploy; nessun commit o push è stato effettuato.

Per un nuovo database, `db:prepare` può caricare lo schema senza inizializzare la tabella dinamica pgvector. Prima della consegna, inizializzare il backend attraverso una ricerca sintetica e controllare l'esito:

```ruby
result = VectorStore::Pgvector.new.search(store_id: "deployment-check", query: "ping")
raise result.error.to_s unless result.success?
```

Eseguire il task iniziale `bin/rails 'security:backfill_encryption[100,false]'` dopo aver configurato le chiavi di cifratura e riavviare i processi. Non rigenerare `SECRET_KEY_BASE`, le chiavi di cifratura o la password del database su un'installazione esistente.

Per aggiornare, seguire [la manutenzione del fork](../agents/fork-maintenance.md): verificare il codice e le migrazioni prima di cambiare entrambi i riferimenti al commit in Coolify. L'avvio del web esegue `db:prepare`; una vecchia immagine non annulla le migrazioni già applicate. Dopo il rilascio, controllare `/up` e **System health → Jobs e AI**, inclusa una nuova verifica del worker. Le operazioni temporanee di inizializzazione usate per questo rilascio sono state rimosse da Coolify.
