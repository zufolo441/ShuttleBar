---
title: Domande e risposte
linkTitle: Domande frequenti
weight: 7
---

{{% details title="Che differenza c'è con una VPN?" closed="true" %}}
sshuttle non richiede nulla sul server oltre a SSH e Python, né diritti di amministratore lì.
Trasporta il traffico TCP (e il DNS, se lo scegli); non trasporta altro traffico UDP né il ping.
{{% /details %}}

{{% details title="Posso far passare tutto il traffico nel tunnel?" closed="true" %}}
Sì: usa `0/0` come rete. Tutto, tranne la connessione al server SSH stesso, passa dal server.
{{% /details %}}

{{% details title="Funziona con i server di salto (ProxyJump)?" closed="true" %}}
Sì: configurali in `~/.ssh/config` e usa l'alias come server SSH, oppure aggiungi `-J bastione` alle **Opzioni ssh**.
{{% /details %}}

{{% details title="Dove viene salvata la password?" closed="true" %}}
Nel Portachiavi di macOS. Viene passata a `ssh` tramite `SSH_ASKPASS` e non compare mai sulla riga di comando né nel registro.
{{% /details %}}

{{% details title="Il permesso di amministratore è sicuro?" closed="true" %}}
È limitato a sshuttle, ma poter avviare sshuttle come amministratore equivale di fatto a esserlo.
Usalo sul tuo Mac. Vedi [Permesso di amministratore](../permission).
{{% /details %}}

## Hai trovato un errore o hai un'idea?

Apri una segnalazione su [GitHub](https://github.com/zufolo441/ShuttleBar/issues), allegando il
[registro](../troubleshooting) della connessione se riguarda la connessione.
