---
title: Guida utente
linkTitle: Guida
weight: 1
---

ShuttleBar esegue [sshuttle](https://github.com/sshuttle/sshuttle) per te. sshuttle fa passare il traffico
verso alcune reti (per esempio il `10.0.0.0/8` dell'ufficio) dentro una connessione SSH a un server di quelle reti:
il Mac le raggiunge come se fosse lì, senza configurare una VPN. Basta un account SSH su quel server.

Questa guida si riferisce alla versione **{{< app-version >}}**.

{{< cards >}}
  {{< card link="installation" title="Installazione" icon="download" >}}
  {{< card link="permission" title="Permesso di amministratore" icon="shield-check" >}}
  {{< card link="connections" title="Connessioni" icon="server" >}}
  {{< card link="menu-bar" title="Icona e pannello nella barra dei menu" icon="adjustments" >}}
  {{< card link="reconnection" title="Avvio, riconnessione e notifiche" icon="refresh" >}}
  {{< card link="troubleshooting" title="Registro e problemi" icon="clipboard-list" >}}
  {{< card link="faq" title="Domande e risposte" icon="question-mark-circle" >}}
  {{< card link="windows" title="ShuttleBar per Windows" icon="desktop-computer" >}}
{{< /cards >}}

## In breve

1. [Installa](installation) sshuttle e ShuttleBar.
2. Al primo avvio si apre la finestra **Connessioni**: indica il server SSH e le reti da raggiungere.
3. In **Impostazioni generali › Permessi di amministratore** fai clic su **Configura permesso…** e inserisci una volta la password del Mac.
4. Accendi il tunnel col suo interruttore nel pannello della barra dei menu.

{{< callout type="info" >}}
L'interfaccia dell'app è in italiano o in inglese e segue la lingua impostata in macOS.
Anche questa guida è in entrambe le lingue: usa il menu della lingua in cima alla pagina.
{{< /callout >}}
