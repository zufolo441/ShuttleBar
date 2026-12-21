---
title: Log and troubleshooting on Windows
linkTitle: Troubleshooting
weight: 4
---

Each connection has its own **Log** page in the **Connections** window: **Copy log** copies it,
so you can send it to whoever is helping you. Passwords never appear in the log.

## Common problems

| Message or symptom | What to do |
|---|---|
| The icon is orange and the menu says "service unavailable" | The ShuttleBar service is stopped: start it from **Services** (`services.msc`, entry **ShuttleBar**) or reinstall ShuttleBar. The reason is shown in **General settings** |
| "Windows protected your PC" during installation | ShuttleBar is not signed: **More info › Run anyway** |
| The antivirus flags or blocks WinDivert | WinDivert is a legitimate network driver (used by sshuttle), but some antivirus products flag it: add an exception for `C:\Program Files\ShuttleBar` |
| ssh.exe not found | Add **OpenSSH Client** from **Settings › System › Optional features** |
| Authentication fails with **Key / agent** | Check that `ssh user@server` works from PowerShell without typing anything; otherwise enable the ssh-agent and add your key (see [Differences](../differences)) or choose **Password** |
| The server key has changed | Check with the server administrator, then remove the old key with `ssh-keygen -R server` and connect once with `ssh` from PowerShell |
| Python not found on the server | sshuttle needs Python on the server: install `python3` there |
| The tunnel is green but a site won't open | Check that its network is in **Networks**. Remember that only TCP over IPv4 goes through and DNS is not forwarded: try the IP address |
| "sshuttle option not allowed" | Only some sshuttle options are allowed on Windows (see [Differences](../differences)) |
| "No network" | The PC is not connected: ShuttleBar retries by itself when the network comes back |

## Diagnostics

`C:\Program Files\ShuttleBar\VerificaAmbiente.exe`, run from a command prompt, checks the processor, Python,
sshuttle, driver, ssh and service, and explains how to fix each problem. The same checks are in **General settings**.
