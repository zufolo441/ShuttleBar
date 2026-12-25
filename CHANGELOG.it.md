# ChangeLog

[🇬🇧 English](CHANGELOG.md) · 🇮🇹 Italiano

### 0.15.6 (25/12/2026) - Registro quando la connessione non riesce
- Quando una connessione appena accesa (o riprovata) non riesce, si apre la finestra Connessioni sul suo registro,
  con il motivo; gli errori che avvengono da soli (dopo una caduta, all'avvio) non aprono finestre
- Nel pannello della barra di stato, le connessioni in errore o in attesa di riprovare hanno un pulsante che apre il registro
- Un clic sulla notifica di una connessione fallita o caduta apre il suo registro

### 0.14.5 (20/12/2026) - Supporto per macOS 13 Ventura
- Ora funziona su macOS 13 Ventura o successivo (prima richiedeva macOS 15 Sequoia)

### 0.13.4 (20/12/2026) - Guida utente
- Nuova guida utente, in italiano e inglese, pubblicata su <https://zufolo441.github.io/ShuttleBar/it/>
  (sito Hugo + Hextra in `docs/`, pubblicato su GitHub Pages da una GitHub Action)
- La guida si apre nella lingua dell'interfaccia da il menu ⋯ del pannello, Aiuto › Guida di ShuttleBar (⌘?) quando è aperta una finestra, e un link nella finestra Informazioni
- Il README ora descrive il progetto; le istruzioni d'uso sono passate nella guida

### 0.12.3 (19/12/2026) - Documentazione in inglese
- Su GitHub README e changelog compaiono prima in inglese; le versioni italiane sono in README.it.md e CHANGELOG.it.md

### 0.11.2 (18/12/2026) - Messaggi di errore più precisi
- Una connessione caduta (ad esempio al risveglio del Mac) non viene più segnalata come errore di permessi di
  amministratore: l'errore si decide solo sui messaggi del tentativo fallito, e contano solo quelli che indicano
  davvero un permesso mancante
- Prima di fermarsi per un errore di permessi, ShuttleBar verifica che la regola sudoers non funzioni davvero;
  se funziona, si riconnette
- Riconosciute più cadute di connessione (broken pipe, connection reset, server che non risponde…), con riconnessione automatica
- Senza rete il messaggio lo dice, e la riconnessione parte appena la rete torna
- Al risveglio del Mac i tunnel in attesa riprovano subito

### 0.10.1 (15/12/2026) 
- Versione iniziale
- Licenza MIT
