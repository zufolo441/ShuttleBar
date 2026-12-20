# ShuttleBar

[🇬🇧 English](README.md) · 🇮🇹 Italiano

App macOS per la barra di stato che gestisce tunnel [sshuttle](https://github.com/sshuttle/sshuttle):
il Mac resta collegato a una o più reti remote tramite SSH, senza VPN.

**📖 Guida utente: <https://zufolo441.github.io/ShuttleBar/it/>** (anche nell'app: menu ⋯ › Guida di ShuttleBar)

## Requisiti

- macOS 13 Ventura o successivo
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

## In evidenza

- Icona a colori nella barra dei menu e un interruttore per ogni tunnel; più tunnel insieme.
- Tunnel ripristinati all'avvio, riconnessione automatica dopo lo stop o un cambio di rete, notifiche.
- Per ogni connessione: reti, `--auto-nets`, `--dns`, esclusioni, opzioni ssh e sshuttle, anteprima del comando, registro.
- Chiavi, ssh-agent e `~/.ssh/config`, oppure password salvata nel Portachiavi (tramite `SSH_ASKPASS`).
- Interfaccia in italiano e inglese.

## Compilare dai sorgenti

Apri `ShuttleBar.xcodeproj` con Xcode e premi ▶︎ (⌘R).

## Permessi di amministratore

sshuttle modifica il firewall di macOS (pf) e quindi deve girare come amministratore.
ShuttleBar installa in `/etc/sudoers.d/shuttlebar` la regola generata da `sshuttle --sudoers-no-modify`.
La regola contiene il percorso della versione di sshuttle: dopo un `brew upgrade sshuttle`
l'app segnala che il permesso va rinnovato.

Come avverte sshuttle stesso, poter avviare sshuttle come amministratore equivale di fatto ad avere
i privilegi di amministratore: usa ShuttleBar solo su un Mac personale.

## Guida utente

La guida è in `docs/` (un sito [Hugo](https://gohugo.io) con il tema [Hextra](https://imfing.github.io/hextra/),
in inglese e italiano) e viene pubblicata su GitHub Pages da `.github/workflows/docs.yaml` a ogni modifica di `docs/`.

- Anteprima: `cd docs && hugo server`, poi apri <http://localhost:1313/ShuttleBar/> (servono Hugo e Go).
- Pagine: `docs/content/docs/<pagina>.md` (inglese) e `<pagina>.it.md` (italiano).
- Per attivare la pubblicazione su un fork: Settings › Pages › Source: **GitHub Actions**.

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
- `docs` – guida utente (Hugo + Hextra).

## Licenza

MIT – vedi [LICENSE](LICENSE).
