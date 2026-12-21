---
title: Differenze rispetto al Mac
linkTitle: Differenze
weight: 3
---

## Solo TCP su IPv4

Su Windows sshuttle usa il metodo **windivert** (un driver di rete incluso in ShuttleBar) ed è ancora
**sperimentale**. Passano nel tunnel solo le connessioni **TCP su IPv4**:

- niente **DNS** (`--dns`): per i nomi interni usa gli indirizzi IP, oppure aggiungi i nomi al file `hosts`;
- niente **UDP** né **IPv6**.

## Il servizio al posto del permesso di amministratore

sshuttle deve intercettare il traffico di rete, e per questo servono privilegi elevati. Sul Mac ShuttleBar configura
un permesso di amministratore; su Windows l'installer aggiunge invece il **servizio ShuttleBar**, che avvia sshuttle.

- Il servizio accetta solo comandi precisi (avvia o ferma una connessione) dall'utente collegato, e ognuno
  vede e comanda solo i propri tunnel.
- **ssh** gira con il tuo utente: usa le tue chiavi, il tuo `~/.ssh/config`, il tuo `known_hosts` e il tuo ssh-agent.
  La password, se serve, la legge ShuttleBar dal tuo Gestore credenziali: non passa dal servizio.
- Il servizio si rifiuta di avviare tunnel se i suoi file sono modificabili da utenti normali.

## Opzioni sshuttle ammesse

Per sicurezza il servizio accetta solo queste **opzioni sshuttle** aggiuntive:
`-v`, `-vv`, `-vvv`, `--verbose`, `--no-latency-control`, `--no-cmd-delimiter`, `-N`, `--auto-nets`,
`--no-auto-exclude`, `--disable-ipv6` e, con un valore, `--latency-buffer-size`, `--python`, `--remote-shell`,
`-x`, `--exclude`. Le **opzioni ssh** invece sono libere.

## Chiavi e ssh-agent

- Le chiavi e la configurazione sono in `%USERPROFILE%\.ssh` (es. `C:\Users\nome\.ssh\config`).
- L'ssh-agent di Windows è un servizio, **disattivato** di base. Per usarlo, da PowerShell come amministratore:

  ```powershell
  Get-Service ssh-agent | Set-Service -StartupType Automatic
  Start-Service ssh-agent
  ```

  poi, da un PowerShell normale, `ssh-add` per aggiungere la tua chiave.

## Processore

Solo PC **x64**: il driver WinDivert non esiste per i PC con processore ARM.
