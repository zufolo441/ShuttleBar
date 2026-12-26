---
title: Registro e problemi
linkTitle: Problemi
weight: 6
---

## Il registro

Ogni connessione ha una scheda **Registro** nella finestra **Connessioni**, con i messaggi di sshuttle e ssh.
**Copia registro** lo copia (per mandarlo a chi ti aiuta), **Svuota** lo cancella.
Le password non compaiono mai nel registro.

Dalla versione 0.15.6 non serve cercarlo: quando una connessione appena accesa (o riprovata) non riesce, la finestra si apre da sola
sul suo registro. Puoi aprirlo anche dal pannello, con il pulsante {{< icon "document-search" >}} accanto a una
connessione in errore, oppure con un clic sulla notifica di una connessione fallita o caduta.

## Problemi frequenti

| Messaggio o sintomo | Cosa fare |
|---|---|
| sshuttle non è installato | `brew install sshuttle` nel Terminale, oppure imposta **Percorso personalizzato** nelle Impostazioni generali |
| Permesso di amministratore mancante / da rinnovare | **Configura permesso…** o **Rinnova permesso…** (vedi [Permesso di amministratore](../permission)) |
| L'autenticazione fallisce con **Chiave / agent** | Verifica che `ssh utente@server` funzioni nel Terminale senza digitare nulla; altrimenti aggiungi la chiave all'agent (`ssh-add`) o scegli **Password** |
| La chiave del server è cambiata | Il server è stato reinstallato o le sue chiavi sono cambiate: verifica con l'amministratore, poi togli la vecchia chiave con `ssh-keygen -R server` e connettiti una volta con `ssh` dal Terminale |
| Python non trovato sul server | sshuttle ha bisogno di Python sul server: installa `python3` lì |
| Il tunnel è verde ma un sito non si apre | Controlla che la sua rete sia in **Reti** (o attiva `--auto-nets`); per i nomi interni attiva **--dns** |
| Due tunnel inoltrano il DNS | Solo uno può gestirlo: disattiva `--dns` su tutti tranne uno |
| Si riconnette ogni pochi secondi | Leggi il registro: spesso il server chiude le connessioni inattive, o la rete è instabile |

## Provare a mano

Il campo **Comando** in **Avanzate** mostra il comando esatto. Eseguirlo nel Terminale (con `sudo`)
mostra direttamente i messaggi di sshuttle, utile per i problemi insoliti.
