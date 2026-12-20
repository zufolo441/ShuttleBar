---
title: Startup, reconnection and notifications
linkTitle: Reconnection
weight: 5
---

## At startup

- **Restore at launch**: tunnels that were on when ShuttleBar was quit are turned back on when it starts.
- **Open ShuttleBar at login** (General Settings › Startup): together with the previous point, your Mac
  reconnects to its networks by itself after a restart.

## When the connection drops

With **Reconnect automatically if the connection drops** on (the default), ShuttleBar:

- retries with increasing delays; the panel shows the reason and when the next attempt will be;
- retries **immediately** when the network comes back (after sleep, or when you switch Wi-Fi);
- stops retrying only for errors that a retry can't fix, such as a wrong password or a missing permission.

You can always click **Retry** in the connection to try again at once.

## Notifications

In **General Settings › Notifications** you can choose to be told when a tunnel drops, reconnects or fails
to connect. macOS asks for permission to show notifications the first time.
