---
title: Installazione su Windows
linkTitle: Installazione
weight: 1
---

## Requisiti

- **Windows 10 (versione 1809 o successiva) o Windows 11, a 64 bit su processore x64.**
  I PC con processore ARM non sono supportati: il driver di rete usato da sshuttle (WinDivert) esiste solo per x64.
- Il **Client OpenSSH** di Windows (`ssh.exe`), già presente nelle versioni recenti. Se manca, l'installer propone di aggiungerlo.
- Un **server SSH** nella rete remota, con **Python** installato (sshuttle ne ha bisogno sul server).
  Sul server non servono diritti di amministratore.

**Non serve installare Python sul PC**: ShuttleBar include il suo.

## Scaricare e installare

{{% steps %}}

### Scarica

Scarica [ShuttleBar-0.10.1-x64-setup.exe](https://github.com/zufolo441/ShuttleBar/releases/download/windows-v0.11.2/ShuttleBar-0.11.2-x64-setup.exe)
(circa 15 MB). Le versioni precedenti e il codice SHA-256 per verificare il file sono nella pagina
[Releases](https://github.com/zufolo441/ShuttleBar/releases) (quelle per Windows iniziano con "windows-").

### Esegui l'installer

Fai doppio clic sul file e conferma la richiesta di amministratore: serve per installare il servizio di ShuttleBar
(vedi [Differenze rispetto al Mac](../differences)). Puoi scegliere se aprire ShuttleBar all'accesso a Windows.

### Apri ShuttleBar

Alla fine ShuttleBar si avvia e compare la sua icona nell'area di notifica. Al primo avvio si apre la finestra
**Connessioni**.

{{% /steps %}}

{{< callout type="warning" >}}
ShuttleBar per ora non è firmata digitalmente. Se SmartScreen mostra **"Windows ha protetto il PC"**,
fai clic su **Ulteriori informazioni** e poi su **Esegui comunque**.
{{< /callout >}}

L'installer copia tutto in `C:\Program Files\ShuttleBar`: l'app, il servizio, Python con sshuttle
e lo strumento di diagnostica `VerificaAmbiente.exe`. Le connessioni sono in `%APPDATA%\ShuttleBar`,
le password nel **Gestore credenziali** di Windows.

## Aggiornare

Scarica la nuova versione ed eseguila: l'installer chiude ShuttleBar, ferma i tunnel, aggiorna i file e
riavvia il servizio. Connessioni e password restano. Alla riapertura i tunnel accesi si riaccendono.

## Disinstallare

**Impostazioni › App › App installate › ShuttleBar › Disinstalla.** Vengono rimossi l'app e il servizio;
connessioni e password restano, nel caso tu la reinstalli. Per cancellare anche quelle, elimina la cartella
`%APPDATA%\ShuttleBar` e, in **Gestione credenziali › Credenziali di Windows**, le voci che iniziano con `ShuttleBar/`.
