# Sviluppo locale su Windows

Con Docker Desktop avviato, dalla radice del repository:

```powershell
.\bin\dev-local.ps1 Setup   # Prima installazione o aggiornamento dipendenze/schema
.\bin\dev-local.ps1 Start   # Avvio ordinario
.\bin\dev-local.ps1 Stop    # Ferma i servizi, conserva i dati
.\bin\dev-local.ps1 Logs    # Log di Rails, Sidekiq e Tailwind
.\bin\dev-local.ps1 Console # Console Rails locale
.\bin\dev-local.ps1 Test    # Suite Rails, database di test separato e token AI esclusi
```

Aprire **http://localhost:3100**. L'account iniziale è `dev@sure.local`; la password generata si trova in `DEV_PASSWORD` nel file ignorato `.env.development.local`. Il profilo è in italiano, con valuta EUR e un conto con movimenti fittizi. `Setup` non cancella i dati e non ricrea il conto se ne esiste già uno.

Compose Watch sincronizza il codice della cartella corrente in un volume Linux condiviso da web, worker e watcher CSS. Dopo una modifica a Ruby o ERB, aggiornare la pagina; Tailwind ricompila il CSS. Il processo di sincronizzazione parte in background con `Start` e si ferma con `Stop`; i suoi log sono in `log/local-compose-watch*.log`. Dopo modifiche alle variabili d'ambiente o agli initializer, eseguire `Stop` e `Start`. Il design system è disponibile su `/design-system`.

La sincronizzazione va dal PC al contenitore. Per file generati da comandi Rails nel contenitore, copiare il risultato nella cartella del PC prima di commetterlo; per esempio, dopo una migrazione locale: `docker compose --env-file .env.development.local -f compose.dev.yml cp app:/workspace/db/schema.rb db/schema.rb`. Per modifiche a Gemfile, package-lock o Dockerfile, rieseguire `Setup`.

`compose.dev.yml` usa il progetto Docker `sure-dev`, con PostgreSQL/pgvector, Redis, web, worker e watcher CSS. Solo la porta web è pubblicata, su loopback. Database, file caricati, cache e dipendenze sono conservati in volumi locali. Non usa i dati, le credenziali o i servizi del VPS. Le email di sviluppo usano Letter Opener, senza SMTP reale.

L'AI si configura in `.env.development.local`, con una chiave OpenRouter dedicata allo sviluppo. Non copiare chiavi dal VPS. Le domande e i dati inviati al chatbot sono trasmessi al provider anche in locale. Il template contiene gli stessi modelli del rilascio personale; i token restano fuori da Git. Cambiare il limite della chiave dal proprio account OpenRouter.

Se la rete richiede una CA locale, `Setup` usa il file indicato da `SURE_DEV_CA_FILE` oppure da `NODE_EXTRA_CA_CERTS`. Senza una CA personalizzata usa il trust store dell'immagine, mantenendo la verifica TLS attiva.

La suite automatizzata usa il checkout corrente e un ambiente limitato ai parametri del database di test, Redis e dipendenze: non eredita configurazione AI, dominio o WebAuthn dello sviluppo. Gli attributi Git preservano le terminazioni LF di Ruby ed ERB e i byte originali dei fixture PDF su Windows. Non usare dati reali o integrazioni bancarie di produzione per le prove.
