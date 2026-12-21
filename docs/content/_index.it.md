---
title: ShuttleBar
layout: hextra-home
---

<div class="hx:mt-6 hx:mb-6">
{{< hextra/hero-headline >}}
  Le tue reti remote,&nbsp;<br class="hx:sm:block hx:hidden" />a portata di interruttore
{{< /hextra/hero-headline >}}
</div>

<div class="hx:mb-12">
{{< hextra/hero-subtitle >}}
  Un'app per la barra dei menu di macOS che tiene il Mac collegato a reti remote&nbsp;<br class="hx:sm:block hx:hidden" />tramite SSH con sshuttle, senza VPN.
{{< /hextra/hero-subtitle >}}
</div>

<div class="hx:mb-6">
{{< hextra/hero-button text="Leggi la guida" link="docs" >}}
{{< hextra/hero-button text="Anche per Windows" link="docs/windows" >}}
</div>

<div class="hx:mt-6"></div>

{{< hextra/feature-grid >}}
  {{< hextra/feature-card title="Nella barra dei menu" subtitle="Un'icona colorata ti dice subito se i tunnel sono connessi; un interruttore accende o spegne ciascuno." link="docs/menu-bar" >}}
  {{< hextra/feature-card title="Più tunnel insieme" subtitle="Ufficio, laboratorio di casa, cliente: ogni connessione instrada le sue reti." link="docs/connections" >}}
  {{< hextra/feature-card title="Si riconnette da solo" subtitle="Dopo lo stop, un cambio di Wi-Fi o la caduta del server, ShuttleBar riporta su il tunnel." link="docs/reconnection" >}}
  {{< hextra/feature-card title="La tua configurazione SSH" subtitle="Chiavi, ssh-agent e ~/.ssh/config funzionano come nel Terminale; le password restano nel Portachiavi." link="docs/connections" >}}
  {{< hextra/feature-card title="Un permesso, una volta" subtitle="sshuttle deve gestire il firewall: ShuttleBar configura per te il permesso di amministratore." link="docs/permission" >}}
  {{< hextra/feature-card title="Errori chiari" subtitle="Ogni tunnel ha il suo registro, e le notifiche ti avvisano quando qualcosa non va." link="docs/troubleshooting" >}}
{{< /hextra/feature-grid >}}
