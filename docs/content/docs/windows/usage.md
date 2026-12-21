---
title: Icon, connections and settings
linkTitle: Usage
weight: 2
---

## The notification-area icon

The icon has the same shape and colours as the Mac version:

| Colour | Meaning |
|---|---|
| Grey | No tunnel on |
| Orange | Connecting or reconnecting, or service not reachable |
| Green | All tunnels that are on are connected |
| Red | A tunnel can't connect |

{{< callout type="info" >}}
Windows 11 often hides new icons under the **^** arrow next to the clock. To keep it always visible, drag it
onto the taskbar, or turn it on in **Settings › Personalization › Taskbar › Other system tray icons**.
{{< /callout >}}

**Click** the icon (left or right) to open the menu:

- at the top, a summary, e.g. "1 tunnel connected";
- one item per connection, with a check mark if it's on and its status (e.g. "connected for 5 min"):
  click it to turn it on or off;
- **Disconnect all**, **Connections…**, **Settings…**, **About ShuttleBar**, **Quit**.

**Double-click** the icon to open the **Connections** window. Hover over the icon for a short summary.

## The Connections window

On the left, the list of connections, each with a coloured status dot. Below the list, buttons to
**add**, **duplicate**, **move** and **delete** a connection (also available by right-clicking).
On the right, the selected connection, with two pages:

- **Configuration**: the same fields as the Mac version (see [Connections](../../connections)):
  name, SSH server, networks, `--auto-nets`, excluded networks, key or password, ssh and sshuttle options,
  automatic reconnection and the command that will run. The **DNS** option is disabled: it isn't available on Windows.
- **Log**: sshuttle and ssh messages, with **Copy log** and **Clear**.

At the top, the **On** switch turns the tunnel on or off. If you edit a connection that is on,
**Apply and reconnect** appears; if a tunnel stopped because of an error, **Retry** appears.

With the **Password** method, the password is saved in Windows **Credential Manager** and follows the connection:
it's copied when you duplicate it and deleted when you delete it.

## General settings

At the bottom of the list, **General settings** shows:

- the **status of the service** and of the components (Python, sshuttle, driver, ssh), with what to do
  if something is missing; **Check again** repeats the check;
- **Open ShuttleBar when you sign in to Windows**;
- **notifications** when a tunnel drops, reconnects or can't connect.

## Startup, quitting and reconnection

- On startup ShuttleBar turns back on the tunnels that were on when it was closed.
- When you quit ShuttleBar (**Quit**), or sign out of Windows, the tunnels stop.
- If the connection drops, ShuttleBar retries at increasing intervals (3, 5, 10, 20, 30, 60 seconds);
  it retries immediately when the network comes back and when the PC wakes up.
