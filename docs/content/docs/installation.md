---
title: Installation
weight: 1
---

## Requirements

- **macOS 13 Ventura** or later, on Apple Silicon or Intel Macs.
- **sshuttle**, installed with [Homebrew](https://brew.sh).
- An **SSH server** on the remote network, with **Python** installed (sshuttle needs it on the server;
  almost every Linux, macOS and BSD server already has it). No administrator rights are needed on the server.

{{< callout type="info" >}}
On Windows? See [ShuttleBar for Windows](../windows/installation).
{{< /callout >}}

## With Homebrew (recommended)

```sh
brew install --cask zufolo441/tap/shuttlebar
```

sshuttle is installed too. To update later: `brew upgrade --cask shuttlebar`.

## By hand

1. Install sshuttle: `brew install sshuttle`.
2. Download the latest `ShuttleBar-<version>.dmg` (or `.pkg`) from the
   [Releases](https://github.com/zufolo441/ShuttleBar/releases) page.
3. Drag **ShuttleBar** to the **Applications** folder (or run the PKG installer) and open it.

{{< callout type="warning" >}}
ShuttleBar is not signed with a Developer ID. If macOS blocks it on first launch, open
**System Settings › Privacy & Security** and click **Open Anyway**.
{{< /callout >}}

ShuttleBar has no Dock icon: look for its icon in the **menu bar**, at the top right of the screen.
While one of its windows is open, it also appears in the Dock and in ⌘⇥.

ShuttleBar looks for sshuttle in `/opt/homebrew/bin` and `/usr/local/bin`. If yours is elsewhere,
set **Custom path** in **General Settings › sshuttle**.

## Uninstall

1. In **General Settings › Administrator Permission** click **Remove Permission…**.
2. Quit ShuttleBar and drag it to the Trash (or `brew uninstall --cask shuttlebar`).
