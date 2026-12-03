# Backup and restore

Your progress is kept on your phone, with no account. If you lose or reset the phone, it is gone, unless you made a backup. Back up before you switch phones.

## Back up

Settings > Your data > Backup and restore.

1. Tap Back up now. It saves one file, where you choose, named like `fluenough-backup-2026-10-22.fnbackup`. A copy is kept on the phone too.
2. Keep the file somewhere safe: in your cloud, on a computer, or sent to yourself.

One file holds your progress (the review log), your settings, your rater code (if you review decks) and the list of languages you downloaded. It does not hold the app's deck files or anything that restricts a profile. It does hold your own private language packages ([Private-Language-Package](Private-Language-Package)) and the decks you added yourself, by file or link, which exist nowhere else.

A backup holds your whole learning history. It leaves the phone only if you share it. Connecting a cloud service (Dropbox, Box, Google Drive, OneDrive, Nextcloud) is shown as "Feature incoming" for now.

The last five backups are kept on the phone, whatever made them: you, an app update, or a restore. They are listed under Recent backups, each with Download and Restore.

The app also makes a backup before it updates itself.

## Restore

1. Settings > Your data > Restore from a file, and choose a backup.
2. A sheet shows what is in it before anything changes: when it was made, which app version made it, how many reviews and in which languages, and which languages will be downloaded again.
3. Tap Replace and restore. Your progress and settings on this phone are replaced. A copy is kept first, in Recent backups.

After a restore, your decks download again, and your private language packages are added again (one already on the phone is replaced by the backup's copy, even an older one; one the phone has and the backup lacks stays; a package that no longer passes the checks is left out, and the restore says which), and the decks you added come back as they were added (one that no longer passes the checks of adding a deck is left out and logged).

If the file is not a Fluenough backup, or is damaged, nothing changes. A backup file that has lost a part, such as its log or its settings, is refused before anything changes. If it was made by a newer Fluenough, update the app first, then restore it.

## Android automatic backup

Android can back up apps by itself, and can copy them to a new phone in a device-to-device transfer. That automatic backup, and that transfer, now carries the app's database only: your reviews and settings. It does not carry downloaded decks, fonts, media, logs, OTA updates, local backup files, private decks or ASR packs (speech recognition packs). Those download again, or must be re-imported.

Decks you added yourself, by file or link, are in the app's own backup file (Back up now, and the backups kept on the phone), and a restore adds them back. They are not in Android's automatic backup.

## Delete a language's data

The bin on a language's sheet in Languages I'm learning deletes some of that language's data (reviews, optionally within a range of days; placement; language settings; deck data). It keeps a backup first, named Before deleting data in Recent backups, which restores like any other (#861).

## Export the review log

Settings > Your data also has Export review log. It saves every answer as a JSONL file. See [Log format](Log-Format).

## The file format

The file is a plain zip of small text files, so any unzip tool opens it. See [Backup format](Backup-Format).

See also: [Learner guide](Learner-Guide), [Home](Home).

## Junk the app cleans up

The app removes its own temporary files by itself (#493), at most once a day
a few seconds after it starts, and again after an update. There is no button
for it. It removes only:

- update APKs other than the one waiting to install (that one goes once it
  is installed, or after 30 days);
- half-written `.part` files from deck downloads, and copies of a backup file
  made for a restore, once a day old;
- report attachments and share images, after three days.

It never removes your progress, settings, the backups the app keeps (the last
5 automatic ones are pruned as before), a backup you saved elsewhere, or
downloaded decks. Each run that removes something writes a line to the app log,
such as "Removed 2 old files, 70 MB". The policy is
`lib/core/cleanup/junk_policy.dart`.
