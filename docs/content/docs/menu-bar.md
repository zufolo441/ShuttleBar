---
title: Menu bar icon and panel
linkTitle: Menu bar
weight: 4
---

## The icon

| Color | Meaning |
|---|---|
| Gray | No tunnel on |
| Orange | Connecting or reconnecting |
| Green | All tunnels that are on are connected |
| Red | A tunnel failed to connect |

Hover over the icon for a short description.

## The panel

Click the icon to open the panel:

- at the top, a summary (e.g. "2 tunnels connected");
- one row per connection, with a colored dot, the routed networks or the current state, and a **switch**
  to turn it on or off. Hover a row and click **ⓘ** to edit the connection;
- **Connections…** opens the connections window;
- **Disconnect All** turns every tunnel off;
- the **⋯** menu has **Settings…**, **About ShuttleBar**, **ShuttleBar Help** and **Quit ShuttleBar**.

Orange banners appear at the top when something needs your attention: sshuttle is not installed,
or the [administrator permission](../permission) is missing or needs renewing.

Quitting ShuttleBar turns the tunnels off and restores the firewall; the tunnels that were on are
turned back on at the next launch.
