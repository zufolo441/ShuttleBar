---
title: Installazione
weight: 1
---

## Requisiti

- **macOS 13 Ventura** o successivo, su Mac con Apple Silicon o Intel.
- **sshuttle**, installato con [Homebrew](https://brew.sh).
- Un **server SSH** nella rete remota, con **Python** installato (sshuttle ne ha bisogno sul server;
  quasi tutti i server Linux, macOS e BSD lo hanno già). Sul server non servono diritti di amministratore.

{{< callout type="info" >}}
Usi Windows? Vedi [ShuttleBar per Windows](../windows/installation).
{{< /callout >}}

## Con Homebrew (consigliato)

```sh
brew install --cask zufolo441/tap/shuttlebar
```

Viene installato anche sshuttle. Per aggiornare in seguito: `brew upgrade --cask shuttlebar`.

## A mano

1. Installa sshuttle: `brew install sshuttle`.
2. Scarica l'ultimo `ShuttleBar-<versione>.dmg` (o `.pkg`) dalla pagina
   [Releases](https://github.com/zufolo441/ShuttleBar/releases).
3. Trascina **ShuttleBar** nella cartella **Applicazioni** (o esegui il PKG) e aprilo.

{{< callout type="warning" >}}
ShuttleBar non è firmata con un Developer ID. Se macOS la blocca al primo avvio, apri
**Impostazioni di Sistema › Privacy e sicurezza** e fai clic su **Apri comunque**.
{{< /callout >}}

ShuttleBar non ha l'icona nel Dock: cerca la sua icona nella **barra dei menu**, in alto a destra.
Mentre è aperta una delle sue finestre, compare anche nel Dock e in ⌘⇥.

ShuttleBar cerca sshuttle in `/opt/homebrew/bin` e `/usr/local/bin`. Se il tuo è altrove,
imposta **Percorso personalizzato** in **Impostazioni generali › sshuttle**.

## Disinstallazione

1. In **Impostazioni generali › Permessi di amministratore** fai clic su **Rimuovi permesso…**.
2. Esci da ShuttleBar e trascinala nel Cestino (oppure `brew uninstall --cask shuttlebar`).
