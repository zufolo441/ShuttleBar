---
title: Icona, connessioni e impostazioni
linkTitle: Uso
weight: 2
---

## L'icona nell'area di notifica

L'icona ha la stessa forma e gli stessi colori della versione per Mac:

| Colore | Significato |
|---|---|
| Grigio | Nessun tunnel acceso |
| Arancione | Connessione o riconnessione in corso, oppure servizio non raggiungibile |
| Verde | Tutti i tunnel accesi sono connessi |
| Rosso | Un tunnel non riesce a connettersi |

{{< callout type="info" >}}
Windows 11 nasconde spesso le icone nuove sotto la freccia **^** accanto all'orologio. Per tenerla sempre in vista,
trascinala sulla barra, oppure attivala in **Impostazioni › Personalizzazione › Barra delle applicazioni ›
Altre icone dell'area di notifica**.
{{< /callout >}}

Fai **clic** (sinistro o destro) sull'icona per aprire il menu:

- in alto un riepilogo, es. "1 tunnel connesso";
- una voce per connessione, con il segno di spunta se è accesa e lo stato (es. "connesso da 5 min"):
  fai clic per accenderla o spegnerla;
- **Disconnetti tutto**, **Connessioni…**, **Impostazioni…**, **Informazioni su ShuttleBar**, **Esci**.

Un **doppio clic** sull'icona apre la finestra **Connessioni**. Passa col puntatore sull'icona per un breve riepilogo.

## La finestra Connessioni

A sinistra l'elenco delle connessioni, con un pallino colorato per lo stato. Sotto l'elenco i pulsanti per
**aggiungere**, **duplicare**, **spostare** ed **eliminare** una connessione (anche con il clic destro).
A destra la connessione selezionata, con due pagine:

- **Configurazione**: gli stessi campi della versione per Mac (vedi [Connessioni](../../connections)):
  nome, server SSH, reti, `--auto-nets`, reti escluse, chiave o password, opzioni ssh e sshuttle,
  riconnessione automatica e il comando che verrà eseguito. L'opzione **DNS** è disattivata: su Windows non c'è.
- **Registro**: i messaggi di sshuttle e ssh, con **Copia registro** e **Svuota**.

In alto l'interruttore **Attivo** accende o spegne il tunnel. Se modifichi una connessione accesa compare
**Applica e riconnetti**; se un tunnel si è fermato per un errore compare **Riprova**.

La password, con il metodo **Password**, si salva nel **Gestore credenziali** di Windows e segue la connessione:
viene copiata quando la duplichi ed eliminata quando la elimini.

## Impostazioni generali

In fondo all'elenco, **Impostazioni generali** mostra:

- lo **stato del servizio** e dei componenti (Python, sshuttle, driver, ssh), con l'indicazione di cosa fare
  se qualcosa manca; **Verifica di nuovo** ripete il controllo;
- **Apri ShuttleBar all'accesso a Windows**;
- le **notifiche** quando un tunnel cade, si riconnette o non riesce a connettersi.

## Avvio, chiusura e riconnessione

- All'avvio ShuttleBar riaccende i tunnel che erano accesi quando è stata chiusa.
- Quando chiudi ShuttleBar (**Esci**), o esci da Windows, i tunnel si fermano.
- Se la connessione cade, ShuttleBar riprova a intervalli crescenti (3, 5, 10, 20, 30, 60 secondi);
  riprova subito quando torna la rete e al risveglio del PC.
