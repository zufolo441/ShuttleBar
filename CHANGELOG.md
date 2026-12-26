# Changelog

🇬🇧 English · [🇮🇹 Italiano](CHANGELOG.it.md)

### 0.16.7 (2026-12-25) - Reliable permission check, sidebar on macOS 14
- After an sshuttle update the administrator permission could look valid while sudo asked for a password,
  so connections kept failing until the permission was removed and granted again; ShuttleBar now checks for
  the exact rule and asks you to renew it
- On macOS 13–14 the sidebar of the Connections window could show only the first letter of each item, even when
  widened: up to macOS 14 it is now drawn without the system list
- New "Buy Me a Coffee" item in the Help menu and in the ⋯ menu of the menu bar panel, to support development

### 0.15.6 (2026-12-25) - Log when a connection fails
- When a connection you have just turned on (or retried) fails, the Connections window opens on its log,
  showing why; failures that happen on their own (after a drop, at startup) don't open windows
- In the menu bar panel, connections in error or waiting to retry have a button that opens their log
- Clicking a notification about a failed or dropped connection opens its log

### 0.14.5 (2026-12-20) - macOS 13 Ventura support
- Now runs on macOS 13 Ventura or later (it required macOS 15 Sequoia)

### 0.13.4 (2026-12-20) - User guide
- New user guide, in English and Italian, published at <https://zufolo441.github.io/ShuttleBar/>
  (Hugo + Hextra site in `docs/`, published to GitHub Pages by a GitHub Action)
- The guide opens in the interface language from the ⋯ menu of the panel, Help › ShuttleBar Help (⌘?) while a window is open, and a link in the About window
- The README now describes the project; usage instructions moved to the guide

### 0.12.3 (2026-12-19) - Documentation in English
- README and changelog in English first on GitHub, Italian versions in README.it.md and CHANGELOG.it.md

### 0.11.2 (2026-12-18) - Clearer error messages
- A dropped connection (e.g. after waking from sleep) is no longer reported as an administrator permission error:
  the error is determined only from the messages of the failed attempt, and only messages that really indicate
  a missing permission count
- Before stopping for a permission error, ShuttleBar checks that the sudoers rule really doesn't work;
  if it does, it reconnects
- More disconnections recognized (broken pipe, connection reset, server not responding…), with automatic reconnection
- Without a network the message says so, and reconnection starts as soon as the network is back
- After waking from sleep, waiting tunnels retry right away

### 0.10.1 (2026-12-15)
- Initial release
- MIT license
