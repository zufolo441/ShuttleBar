---
title: Connessioni
weight: 3
---

Una **connessione** descrive un tunnel: quale server SSH usare e quali reti farci passare.
Apri la finestra **Connessioni** dal pannello (**Connessioni…**) oppure con ⇧⌘K mentre è aperta una finestra di ShuttleBar.

## Creare una connessione

{{% steps %}}

### Nuova connessione

Nella finestra **Connessioni** fai clic su **+** sotto l'elenco (oppure su **Aggiungi connessione…** nel pannello, se non ce ne sono).

### Server

- **Nome**: es. "Ufficio".
- **Server SSH**: `utente@server.esempio.it`, `utente@server:2222`, oppure un alias di `~/.ssh/config`.
  Il pulsante a elenco accanto al campo propone gli host del tuo `~/.ssh/config`.

### Reti

- **Reti da instradare nel tunnel**, una per riga, es. `10.0.0.0/8` o `192.168.10.0/24`.
  Con `0/0` passa nel tunnel **tutto** il traffico.
- **Rileva automaticamente le reti del server (--auto-nets)**: chiede al server in quali reti si trova.
- **Inoltra anche il DNS (--dns)**: anche la risoluzione dei nomi passa dal server, utile per i nomi interni
  come `intranet.local`.
- **Reti da escludere** (facoltativo), una per riga.

### Autenticazione

- **Chiave / agent** (predefinito): usa le chiavi in `~/.ssh`, ssh-agent e le impostazioni di `~/.ssh/config`
  (anche `ProxyJump`), esattamente come `ssh` nel Terminale. Non viene chiesto nulla: se servisse una password,
  la connessione fallisce con un messaggio chiaro.
- **Password**: salvata nel Portachiavi di macOS e passata a `ssh` senza mai comparire sulla riga di comando.

{{% /steps %}}

Poi accendi il tunnel con l'interruttore **Attivo** in alto, oppure dal pannello della barra dei menu.

## Avanzate

- **Opzioni ssh**: es. `-i ~/.ssh/lavoro -J bastione` (una chiave specifica, un server di salto).
- **Opzioni sshuttle**: es. `--no-latency-control`.
- **Riconnetti automaticamente se la connessione cade**: attivo di base; vedi [Riconnessione](../reconnection).
- **Comando**: mostra il comando `sshuttle` esatto che ShuttleBar eseguirà.

Se modifichi una connessione mentre è attiva, fai clic su **Applica e riconnetti**.

## Organizzare

Fai clic destro su una connessione nell'elenco per **Duplicarla** o **Eliminarla**; trascina le connessioni per
riordinarle (il pannello segue lo stesso ordine).

{{< callout type="info" >}}
Se più tunnel attivi inoltrano il DNS, solo uno può gestirlo davvero: il pannello te lo segnala.
{{< /callout >}}
