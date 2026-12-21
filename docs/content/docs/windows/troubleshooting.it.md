---
title: Registro e problemi su Windows
linkTitle: Problemi
weight: 4
---

Ogni connessione ha la sua pagina **Registro** nella finestra **Connessioni**: **Copia registro** lo copia,
per mandarlo a chi ti aiuta. Le password non compaiono mai nel registro.

## Problemi frequenti

| Messaggio o sintomo | Cosa fare |
|---|---|
| L'icona è arancione e il menu dice "servizio non disponibile" | Il servizio ShuttleBar è fermo: avvialo da **Servizi** (`services.msc`, voce **ShuttleBar**) o reinstalla ShuttleBar. Il motivo è in **Impostazioni generali** |
| "Windows ha protetto il PC" all'installazione | ShuttleBar non è firmata: **Ulteriori informazioni › Esegui comunque** |
| L'antivirus segnala o blocca WinDivert | WinDivert è un driver di rete legittimo (usato da sshuttle), ma alcuni antivirus lo segnalano: aggiungi un'eccezione per `C:\Program Files\ShuttleBar` |
| ssh.exe non trovato | Aggiungi **Client OpenSSH** da **Impostazioni › Sistema › Funzionalità facoltative** |
| L'autenticazione fallisce con **Chiave / agent** | Verifica che `ssh utente@server` funzioni da PowerShell senza digitare nulla; altrimenti attiva l'ssh-agent e aggiungi la chiave (vedi [Differenze](../differences)) o scegli **Password** |
| La chiave del server è cambiata | Verifica con l'amministratore del server, poi togli la vecchia chiave con `ssh-keygen -R server` e connettiti una volta con `ssh` da PowerShell |
| Python non trovato sul server | sshuttle ha bisogno di Python sul server: installa `python3` lì |
| Il tunnel è verde ma un sito non si apre | Controlla che la sua rete sia in **Reti**. Ricorda che passano solo TCP su IPv4 e che il DNS non viene inoltrato: prova con l'indirizzo IP |
| "Opzione sshuttle non ammessa" | Su Windows sono ammesse solo alcune opzioni sshuttle (vedi [Differenze](../differences)) |
| "Rete non disponibile" | Il PC non è collegato: ShuttleBar riprova da solo quando la rete torna |

## Diagnostica

`C:\Program Files\ShuttleBar\VerificaAmbiente.exe`, da un prompt dei comandi, controlla processore, Python,
sshuttle, driver, ssh e servizio e spiega come risolvere ogni problema. Gli stessi controlli sono in
**Impostazioni generali**.
