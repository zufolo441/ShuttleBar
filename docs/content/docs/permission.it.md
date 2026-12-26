---
title: Permesso di amministratore
weight: 2
---

Per far entrare il traffico nel tunnel, sshuttle modifica il firewall di macOS (`pf`), e per questo servono i diritti
di amministratore. Invece di chiederti la password a ogni avvio di un tunnel, ShuttleBar installa una regola che
permette **solo a sshuttle** di funzionare come amministratore senza password.

## Configurarlo

1. Apri **Impostazioni generali** (dal pannello: **⋯ › Impostazioni…**).
2. In **Permessi di amministratore** fai clic su **Configura permesso…**.
3. macOS chiede una password di amministratore: è l'unica volta che serve.

Lo stato diventa verde: **Permesso configurato**. Se il permesso manca, il pannello della barra dei menu mostra
un avviso arancione con il pulsante **Configura…**.

## Dopo aver aggiornato sshuttle

La regola contiene il percorso esatto della versione di sshuttle. Dopo `brew upgrade sshuttle` ShuttleBar ti avvisa
che il permesso **va rinnovato**: fai clic su **Rinnova permesso…**.
Fino alla versione 0.15.6 l'avviso a volte non compariva e le connessioni fallivano chiedendo la password di sudo:
dalla versione 0.16.7 ShuttleBar controlla la regola esatta e se ne accorge sempre.

## Cosa viene installato esattamente

La regola generata da `sshuttle --sudoers-no-modify`, in `/etc/sudoers.d/shuttlebar`.
**Rimuovi permesso…** la elimina; **Verifica di nuovo** rilegge lo stato attuale.

{{< callout type="warning" >}}
Come avverte sshuttle stesso, poter avviare sshuttle come amministratore equivale di fatto a essere amministratore.
Va bene sul tuo Mac; non configurarlo su un Mac condiviso con persone che non devono avere quei diritti.
{{< /callout >}}
