---
title: User Guide
linkTitle: Guide
weight: 1
---

ShuttleBar runs [sshuttle](https://github.com/sshuttle/sshuttle) for you. sshuttle sends the traffic
for some networks (for example your office's `10.0.0.0/8`) through an SSH connection to a server on those networks:
your Mac reaches them as if it were there, without setting up a VPN. All you need is an SSH account on that server.

This guide covers version **{{< app-version >}}**.

{{< cards >}}
  {{< card link="installation" title="Installation" icon="download" >}}
  {{< card link="permission" title="Administrator permission" icon="shield-check" >}}
  {{< card link="connections" title="Connections" icon="server" >}}
  {{< card link="menu-bar" title="Menu bar icon and panel" icon="adjustments" >}}
  {{< card link="reconnection" title="Startup, reconnection and notifications" icon="refresh" >}}
  {{< card link="troubleshooting" title="Log and troubleshooting" icon="clipboard-list" >}}
  {{< card link="faq" title="Questions and answers" icon="question-mark-circle" >}}
  {{< card link="windows" title="ShuttleBar for Windows" icon="desktop-computer" >}}
{{< /cards >}}

## In short

1. [Install](installation) sshuttle and ShuttleBar.
2. On first launch the **Connections** window opens: enter the SSH server and the networks to reach.
3. Under **General Settings › Administrator Permission** click **Set Up Permission…** and enter your Mac's password once.
4. Turn the tunnel on with its switch in the menu bar panel.

{{< callout type="info" >}}
The app's interface is in English or Italian and follows the language set in macOS.
This guide is available in both languages too: use the language menu at the top of the page.
{{< /callout >}}
