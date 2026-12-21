---
title: Differences from the Mac
linkTitle: Differences
weight: 3
---

## TCP over IPv4 only

On Windows sshuttle uses the **windivert** method (a network driver included in ShuttleBar) and is still
**experimental**. Only **TCP over IPv4** connections go through the tunnel:

- no **DNS** (`--dns`): for internal names use IP addresses, or add the names to the `hosts` file;
- no **UDP** or **IPv6**.

## The service instead of the administrator permission

sshuttle has to intercept network traffic, which requires elevated privileges. On the Mac, ShuttleBar sets up
an administrator permission; on Windows the installer adds the **ShuttleBar service** instead, which starts sshuttle.

- The service only accepts specific commands (start or stop a connection) from the signed-in user, and each
  user sees and controls only their own tunnels.
- **ssh** runs as you: it uses your keys, your `~/.ssh/config`, your `known_hosts` and your ssh-agent.
  If a password is needed, ShuttleBar reads it from your Credential Manager: it never goes through the service.
- The service refuses to start tunnels if its files can be modified by standard users.

## Allowed sshuttle options

For security, the service only accepts these additional **sshuttle options**:
`-v`, `-vv`, `-vvv`, `--verbose`, `--no-latency-control`, `--no-cmd-delimiter`, `-N`, `--auto-nets`,
`--no-auto-exclude`, `--disable-ipv6` and, with a value, `--latency-buffer-size`, `--python`, `--remote-shell`,
`-x`, `--exclude`. **ssh options**, on the other hand, are unrestricted.

## Keys and ssh-agent

- Keys and configuration live in `%USERPROFILE%\.ssh` (e.g. `C:\Users\name\.ssh\config`).
- The Windows ssh-agent is a service, **disabled** by default. To use it, from PowerShell as administrator:

  ```powershell
  Get-Service ssh-agent | Set-Service -StartupType Automatic
  Start-Service ssh-agent
  ```

  then, from a normal PowerShell, `ssh-add` to add your key.

## Processor

**x64** PCs only: the WinDivert driver doesn't exist for PCs with an ARM processor.
