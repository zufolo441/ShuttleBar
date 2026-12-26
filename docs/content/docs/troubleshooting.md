---
title: Log and troubleshooting
linkTitle: Troubleshooting
weight: 6
---

## The log

Every connection has a **Log** tab in the **Connections** window with the output of sshuttle and ssh.
**Copy Log** copies it (to send it to whoever helps you), **Clear** empties it.
Passwords never appear in the log.

Since version 0.15.6 you don't have to look for it: when a connection you have just turned on (or retried) fails, the window opens
on its log by itself. You can also open it from the panel, with the {{< icon "document-search" >}} button next to a
connection in error, or by clicking the notification of a failed or dropped connection.

## Common problems

| Message or symptom | What to do |
|---|---|
| sshuttle is not installed | `brew install sshuttle` in the Terminal, or set **Custom path** in General Settings |
| Administrator permission missing / needs renewing | **Set Up Permission…** or **Renew Permission…** (see [Administrator permission](../permission)) |
| Authentication fails with **Key / agent** | Check that `ssh user@server` works in the Terminal without typing anything; otherwise add the key to the agent (`ssh-add`) or choose **Password** |
| The server key has changed | The server was reinstalled or its keys changed: check with the administrator, then remove the old key with `ssh-keygen -R server` and connect once with `ssh` in the Terminal |
| Python not found on the server | sshuttle needs Python on the server: install `python3` there |
| The tunnel is green but a site doesn't open | Check that its network is in **Networks** (or turn on `--auto-nets`); for internal names, turn on **--dns** |
| Two tunnels forward DNS | Only one can handle it: turn `--dns` off on all but one |
| Reconnects every few seconds | Read the log: often the server closes idle connections, or the network is unstable |

## Testing by hand

The **Command** field in **Advanced** shows the exact command. Running it in the Terminal (with `sudo`)
shows sshuttle's messages directly, which helps for unusual problems.
