---
title: ShuttleBar per Windows
linkTitle: Windows
weight: 8
---

ShuttleBar esiste anche per **Windows 10 e 11 (x64)**: un'icona nell'area di notifica, accanto all'orologio,
con le stesse connessioni, gli stessi interruttori e la stessa riconnessione automatica della versione per Mac.

{{< callout type="warning" >}}
Su Windows sshuttle è **sperimentale** e inoltra **solo TCP su IPv4**: niente DNS, UDP o IPv6.
Vedi [Differenze rispetto al Mac](differences).
{{< /callout >}}

{{< cards >}}
  {{< card link="installation" title="Installazione" icon="download" >}}
  {{< card link="usage" title="Icona, connessioni e impostazioni" icon="adjustments" >}}
  {{< card link="differences" title="Differenze rispetto al Mac" icon="shield-check" >}}
  {{< card link="troubleshooting" title="Registro e problemi" icon="clipboard-list" >}}
{{< /cards >}}

## In breve

1. Scarica ed esegui l'[installer](installation) e conferma la richiesta di amministratore.
2. Al primo avvio si apre la finestra **Connessioni**: indica il server SSH e le reti da raggiungere.
3. Accendi il tunnel con l'interruttore **Attivo**, oppure dal menu dell'icona nell'area di notifica.

Le pagine su [connessioni](../connections) e [riconnessione](../reconnection) della guida per Mac valgono
anche per Windows, con le differenze indicate qui.
