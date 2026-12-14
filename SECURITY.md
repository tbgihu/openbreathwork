# Security

## Reporting a vulnerability

Please report a vulnerability privately through
[GitHub's security advisories](https://github.com/tbgihu/openbreathwork/security/advisories/new), not in a public
issue. Include what you found, how to reproduce it, and the version and watch you tested.

## Supported versions

Only the latest [release](https://github.com/tbgihu/openbreathwork/releases).

## What Open Breathwork can do

It asks the watch for two permissions, and no others (`manifest.xml`):

- **Sensor**, to read your heart rate while it shows it.
- **Fit**, to record the session as a Breathwork activity.

It reads respiration rate and stress from the watch's own activity monitor, which needs no permission. It has no
Communications permission, so it can't reach your phone or the internet.

## What Open Breathwork keeps

Nothing of its own: no settings, no files, no account. The session is the watch's own activity, kept and synced to
Garmin Connect like every other, under your Garmin account's privacy settings.

## Installing safely

A file copied to `GARMIN/Apps` runs with the permissions it asks for. Download Open Breathwork only from this
repository's [Releases](https://github.com/tbgihu/openbreathwork/releases), or build it yourself.
