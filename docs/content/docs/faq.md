---
title: Questions and answers
linkTitle: FAQ
weight: 7
---

{{% details title="What's the difference from a VPN?" closed="true" %}}
sshuttle needs nothing on the server except SSH and Python, and no administrator rights there.
It carries TCP traffic (and DNS, if you choose); it doesn't carry UDP traffic other than DNS, nor ping.
{{% /details %}}

{{% details title="Can I send all my traffic through the tunnel?" closed="true" %}}
Yes: use `0/0` as the network. Everything, except the connection to the SSH server itself, goes through the server.
{{% /details %}}

{{% details title="Does it work with jump hosts (ProxyJump)?" closed="true" %}}
Yes: set them up in `~/.ssh/config` and use the alias as the SSH server, or add `-J bastion` to **ssh options**.
{{% /details %}}

{{% details title="Where is my password stored?" closed="true" %}}
In the macOS Keychain. It's handed to `ssh` through `SSH_ASKPASS` and never appears on the command line or in the log.
{{% /details %}}

{{% details title="Is the administrator permission safe?" closed="true" %}}
It's limited to sshuttle, but being able to run sshuttle as administrator effectively grants administrator rights.
Use it on your own Mac. See [Administrator permission](../permission).
{{% /details %}}

## Found a bug or have an idea?

Open an issue on [GitHub](https://github.com/zufolo441/ShuttleBar/issues), attaching the connection's
[log](../troubleshooting) if it's about connecting.
