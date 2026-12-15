# ShuttleBar

🇮🇹 Italiano · [🇬🇧 English](README.en.md)

App macOS per la barra di stato che gestisce tunnel [sshuttle](https://github.com/sshuttle/sshuttle):
il Mac resta collegato a una o più reti remote tramite SSH, senza VPN.

## Requisiti

- macOS 15 o successivo
- sshuttle: `brew install sshuttle`
- Un server SSH raggiungibile, con Python installato (requisito di sshuttle)

## Installazione

Con Homebrew (installa anche sshuttle):

```sh
brew install --cask zufolo441/tap/shuttlebar
```

Oppure scarica il DMG o il PKG dalle [release](https://github.com/zufolo441/ShuttleBar/releases).
L'app non è firmata con un Developer ID: se al primo avvio macOS la blocca, vai in
**Impostazioni di Sistema › Privacy e sicurezza** e premi **Apri comunque**.

## Avvio

1. Apri `ShuttleBar.xcodeproj` con Xcode e premi ▶︎ (⌘R), oppure installa il DMG/PKG.
2. Al primo avvio si apre la finestra **Connessioni**: crea una connessione indicando server e reti.
3. In **Impostazioni generali › Permessi di amministratore** premi **Configura permesso…**:
   macOS chiede una volta la password di amministratore.
4. Accendi il tunnel dall'icona nella barra di stato.

## Funzioni

- **Icona a colori** nella barra di stato: grigia (nessun tunnel), arancio (connessione in corso),
  verde (tutto connesso), rossa (errore).
- **Più tunnel insieme**, ognuno con il suo interruttore nel pannello.
- **Ripristino all'avvio**: i tunnel accesi quando l'app è stata chiusa vengono riattivati
  (insieme a "Apri ShuttleBar al login", il Mac si ricollega da solo dopo il riavvio).
- **Riconnessione automatica** con attese crescenti e nuovo tentativo immediato quando torna la rete.
- **Notifiche** quando un tunnel cade, si riconnette o non riesce a connettersi.
- Per ogni connessione: reti da instradare, `--auto-nets`, `--dns`, esclusioni, opzioni ssh
  (es. `-i`, `-J`) e sshuttle, anteprima del comando e **registro** dell'output.
- **Autenticazione** con chiavi, ssh-agent e `~/.ssh/config`, oppure con password salvata nel
  Portachiavi (passata a ssh tramite `SSH_ASKPASS`, mai sulla riga di comando).
- Interfaccia in italiano e inglese.

## Permessi di amministratore

sshuttle modifica il firewall di macOS (pf) e quindi deve girare come amministratore.
ShuttleBar installa in `/etc/sudoers.d/shuttlebar` la regola generata da `sshuttle --sudoers-no-modify`.
La regola contiene il percorso della versione di sshuttle: dopo un `brew upgrade sshuttle`
l'app segnala che il permesso va rinnovato.

Come avverte sshuttle stesso, poter avviare sshuttle come amministratore equivale di fatto ad avere
i privilegi di amministratore: usa ShuttleBar solo su un Mac personale.

## Distribuzione

```
./scripts/crea-distribuzione.sh
```

Crea `dist/ShuttleBar-<versione>.dmg` e `.pkg` (app Universal, Apple Silicon e Intel).

## Icone

Le icone sono disegnate via codice: l'icona della barra di stato in `ShuttleBar/Icons/StatusIcon.swift`,
quella dell'app in `scripts/genera-icone/main.swift`. Per rigenerarle:

```
swiftc -o /tmp/genera-icone scripts/genera-icone/main.swift ShuttleBar/Icons/StatusIcon.swift
/tmp/genera-icone
```

## Struttura

- `ShuttleBar/App` – avvio, icona nella barra di stato, finestre.
- `ShuttleBar/Models` – connessioni salvate, Portachiavi.
- `ShuttleBar/Tunnel` – avvio e controllo di sshuttle, permessi, riconnessione, password per ssh.
- `ShuttleBar/Views` – pannello, finestra delle connessioni, impostazioni, informazioni.

## Licenza

MIT – vedi [LICENSE](LICENSE).
