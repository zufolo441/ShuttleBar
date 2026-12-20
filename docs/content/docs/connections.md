---
title: Connections
weight: 3
---

A **connection** describes a tunnel: which SSH server to use and which networks to route through it.
Open the **Connections** window from the panel (**Connections…**) or with ⇧⌘K while a ShuttleBar window is open.

## Create a connection

{{% steps %}}

### New connection

In the **Connections** window click **+** below the list (or **Add Connection…** in the panel when there are none).

### Server

- **Name**: e.g. "Office".
- **SSH server**: `user@server.example.com`, `user@server:2222`, or an alias from `~/.ssh/config`.
  The list button next to the field offers the hosts in your `~/.ssh/config`.

### Networks

- **Networks to route through the tunnel**, one per line, e.g. `10.0.0.0/8` or `192.168.10.0/24`.
  `0/0` sends **all** your traffic through the tunnel.
- **Detect the server's networks automatically (--auto-nets)**: asks the server which networks it's on.
- **Also forward DNS (--dns)**: name lookups go through the server too, useful to resolve internal names
  such as `intranet.local`.
- **Networks to exclude** (optional), one per line.

### Authentication

- **Key / agent** (default): uses your keys in `~/.ssh`, ssh-agent and `~/.ssh/config` settings
  (`ProxyJump` too), exactly as `ssh` in the Terminal. Nothing is asked interactively: if a password would be
  needed, the connection fails with a clear message.
- **Password**: saved in the macOS Keychain and handed to `ssh` without ever appearing on the command line.

{{% /steps %}}

Then turn the tunnel on with the **On** switch at the top, or from the menu bar panel.

## Advanced

- **ssh options**: e.g. `-i ~/.ssh/work -J bastion` (a specific key, a jump host).
- **sshuttle options**: e.g. `--no-latency-control`.
- **Reconnect automatically if the connection drops**: on by default; see [Reconnection](../reconnection).
- **Command**: shows the exact `sshuttle` command ShuttleBar will run.

If you change a connection while it's running, click **Apply and Reconnect**.

## Organise

Right-click a connection in the list to **Duplicate** or **Delete** it; drag connections to reorder them
(the panel follows the same order).

{{< callout type="info" >}}
If several active tunnels forward DNS, only one of them can actually handle it: the panel warns you.
{{< /callout >}}
