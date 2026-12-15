---
title: Privacy Policy
description: What Ledgerly stores, what leaves your device, and how Google Drive backup works.
---

Ledgerly is a local-first expense tracker. There is no Ledgerly account, and
the app has no ads, analytics or tracking.

## Data on your device

Everything you enter, such as transactions, amounts, memos, accounts,
categories and settings, is stored in a database inside the app on your
device. Ledgerly does not turn off Android Auto Backup or iOS device backup,
so your phone's own backups can include this database.

## Google Drive backup

Backup is optional and off by default, and Ledgerly works fully without it.
Nothing is sent to Google until you open
`Settings > Google Drive backup` and connect a Google account.

When you connect, Ledgerly asks Google only for access to its own hidden app
data folder in your Google Drive (`appDataFolder`). Ledgerly cannot see your
other Drive files, and its backups do not appear in your Drive file list.

Connecting also gives Ledgerly your Google account's email address and the
basic profile that Google Sign-In returns. Ledgerly uses only the email. It
stores the email in its database on your device, to remember which account
this device backs up to, and shows it on the Backup screen. Because the email
is in the database, it is also in your Drive backups and in Android Auto Backup
and iOS device backups. Disconnect clears it on the device; earlier backups
still hold it.

Ledgerly never sees your Google password, and its database holds no Google
token. Google's sign-in software keeps you signed in on the device (on iOS,
in Ledgerly's keychain), and Ledgerly asks it for a short-lived access token
each time it uses Drive. That token stays in memory.

Each backup:

- is a copy of the whole Ledgerly database, sent straight from your device to
  your own Google Drive. Ledgerly's developer runs no server that receives it
  and cannot read it.
- is not encrypted. It is protected by your Google account, and anyone who can
  sign in to that account can restore it.
- is a snapshot, not sync. Each device normally keeps one backup in Drive
  and replaces it each time it backs up. After you restore another device's
  backup, this device's earlier backup stays in Drive, listed as another
  device's, until you delete it. Restoring a backup replaces all data on the
  device.
- carries only the backup time, the app and database versions, the platform
  and a random device ID as its file details, never financial data.

Backups run when you tap `Back up now`, or daily or weekly while Ledgerly is
open if you turn on automatic backup.

## Disconnecting

Disconnect stops backups on that device only. Other devices connected to the
same Google account keep backing up, and the backups stay in Drive. To remove
Ledgerly's access to your Google account on every device, remove Ledgerly on
your Google Account's linked apps page.

## Deleting backups

Removing Ledgerly's access, or uninstalling Ledgerly, does not delete the
backups. To delete them:

- on the Backup screen, open a backup's menu and choose `Delete`, or
- in Google Drive on the web, open `Settings > Manage apps`, find Ledgerly,
  and choose `Options > Delete hidden app data`.

Google's handling of your Google account and Drive is covered by
[Google's Privacy Policy](https://policies.google.com/privacy).

## Other network requests

- **Exchange rates:** to convert currencies, Ledgerly asks its exchange-rate
  service for rates. The request carries only currency pairs, never amounts,
  memos, categories or account names.
- **Update check:** on Android, Ledgerly asks GitHub for the latest release
  when it starts. The request carries no user data. A new version is
  downloaded only when you tap it.
- **About page:** tapping the version number at the bottom of Settings opens
  Ledgerly's GitHub page inside the app. The request carries none of your
  Ledgerly data; GitHub's own privacy statement covers that page and its
  cookies.

## Questions

Open an issue on [GitHub](https://github.com/BigtoC/ledgerly/issues).
