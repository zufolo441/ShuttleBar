---
title: Installing on Windows
linkTitle: Installation
weight: 1
---

## Requirements

- **Windows 10 (version 1809 or later) or Windows 11, 64-bit on an x64 processor.**
  PCs with an ARM processor are not supported: the network driver sshuttle uses (WinDivert) exists only for x64.
- The Windows **OpenSSH Client** (`ssh.exe`), already present in recent versions. If it's missing, the installer offers to add it.
- An **SSH server** on the remote network, with **Python** installed (sshuttle needs it on the server).
  No administrator rights are needed on the server.

**You don't need to install Python on the PC**: ShuttleBar includes its own.

## Download and install

{{% steps %}}

### Download

Download [ShuttleBar-0.10.1-x64-setup.exe](https://github.com/zufolo441/ShuttleBar/releases/download/windows-v0.11.2/ShuttleBar-0.11.2-x64-setup.exe)
(about 15 MB). Earlier versions and the SHA-256 checksum to verify the file are on the
[Releases](https://github.com/zufolo441/ShuttleBar/releases) page (the Windows ones start with "windows-").

### Run the installer

Double-click the file and accept the administrator prompt: it is needed to install the ShuttleBar service
(see [Differences from the Mac](../differences)). You can choose whether to open ShuttleBar when you sign in to Windows.

### Open ShuttleBar

At the end ShuttleBar starts and its icon appears in the notification area. On first launch the
**Connections** window opens.

{{% /steps %}}

{{< callout type="warning" >}}
ShuttleBar is not digitally signed yet. If SmartScreen shows **"Windows protected your PC"**,
click **More info** and then **Run anyway**.
{{< /callout >}}

The installer puts everything in `C:\Program Files\ShuttleBar`: the app, the service, Python with sshuttle
and the `VerificaAmbiente.exe` diagnostic tool. Connections are stored in `%APPDATA%\ShuttleBar`,
passwords in Windows **Credential Manager**.

## Updating

Download the new version and run it: the installer closes ShuttleBar, stops the tunnels, updates the files and
restarts the service. Connections and passwords are kept. When ShuttleBar reopens, the tunnels that were on come back on.

## Uninstalling

**Settings › Apps › Installed apps › ShuttleBar › Uninstall.** The app and the service are removed;
connections and passwords are kept in case you reinstall. To delete them too, remove the
`%APPDATA%\ShuttleBar` folder and, in **Credential Manager › Windows Credentials**, the entries starting with `ShuttleBar/`.
