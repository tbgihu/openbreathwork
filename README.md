# Open Breathwork

Breathwork on your Garmin watch, without picking an exercise first. Press START and breathe, as long and however you
like. The session is saved as a real Breathwork activity, so Garmin Connect shows it like the watch's own.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/hero-dark.png">
  <img src="docs/hero-light.png" width="880" alt="Three round watch screens side by side. Left, the start screen: a green phone icon, Open Breathwork's blue wind icon and its name, above a light grey band with the time, the battery and the timer at 0:00. Middle, a session being recorded: Timer 12:34 at the top, Heart Rate 62 and Resp. Rate 7 side by side in the middle, Stress 24 at the bottom, divided by thin grey lines. Right, the lap view: Lap 2 in blue, 3:05 in large white digits and Lap Time below.">
</picture>

- **No exercise to pick.** No guided pattern, no target, no countdown: START, breathe, STOP, save.
- **A real Breathwork activity.** The watch records it as its own Breathwork activity, so Garmin Connect shows
  respiration rate, stress from start to end, heart rate and the Body Battery impact, with charts, as usual.
- **At home on the watch.** A start screen, data screen, lap view and start and stop rings that look like the
  watch's own activities, laid out for each screen: round or rectangular, MIP or AMOLED, and the Instinct's
  subscreen.
- **The four numbers that matter.** Timer, heart rate, respiration rate and stress while you breathe, and a short
  summary at the end.
- **Laps.** Press BACK to mark a lap, to split a session into rounds.
- **Nothing else.** No settings, no ads, no account and no data collection. The app writes no data of its own:
  the watch records everything.

## Requirements

- A Garmin watch that records breathwork: Forerunner, fēnix, epix, Enduro, Instinct, Venu, vívoactive, MARQ,
  Approach, D2, Descent, quatix and tactix. The full list, with the file for each, is under [Install](#install).
- The watch's USB cable, and a computer to copy one file with

## Install

1. Download the file for your watch from [Releases](https://github.com/tbgihu/openbreathwork/releases/latest).
2. Connect the watch by USB and copy the file into its `GARMIN/Apps` folder. On a Mac, use
   [OpenMTP](https://openmtp.ganeshrvel.com).
3. Unplug the watch. Open Breathwork is now in the activity list.

It can also be installed from the [Connect IQ Store](https://apps.garmin.com/apps/0b9776e1-b536-4e82-b2e9-6c3bd6f2cadb).

<details>
<summary>Which file is for my watch?</summary>

| Watch | File |
|---|---|
| Approach S50 | `OpenBreathwork-approachs50.prg` |
| Approach S70 42mm | `OpenBreathwork-approachs7042mm.prg` |
| Approach S70 47mm | `OpenBreathwork-approachs7047mm.prg` |
| Approach S72 43mm | `OpenBreathwork-approachs7243mm.prg` |
| Approach S72 47mm | `OpenBreathwork-approachs7247mm.prg` |
| D2 Air X10 | `OpenBreathwork-d2airx10.prg` |
| D2 Mach 1 | `OpenBreathwork-d2mach1.prg` |
| D2 Mach 2 | `OpenBreathwork-d2mach2.prg` |
| D2 Mach 2 Pro | `OpenBreathwork-d2mach2pro.prg` |
| Descent G2 | `OpenBreathwork-descentg2.prg` |
| Descent Mk3 43mm / Mk3i 43mm | `OpenBreathwork-descentmk343mm.prg` |
| Descent Mk3i 51mm | `OpenBreathwork-descentmk351mm.prg` |
| Enduro 3 | `OpenBreathwork-enduro3.prg` |
| Enduro 4 | `OpenBreathwork-enduro4.prg` |
| epix (Gen 2) / quatix 7 Sapphire | `OpenBreathwork-epix2.prg` |
| epix Pro (Gen 2) 42mm | `OpenBreathwork-epix2pro42mm.prg` |
| epix Pro (Gen 2) 47mm / quatix 7 Pro | `OpenBreathwork-epix2pro47mm.prg` |
| epix Pro (Gen 2) 51mm / D2 Mach 1 Pro / tactix 7 – AMOLED Edition | `OpenBreathwork-epix2pro51mm.prg` |
| fēnix 7 / quatix 7 | `OpenBreathwork-fenix7.prg` |
| fēnix 7 Pro | `OpenBreathwork-fenix7pro.prg` |
| fēnix 7 Pro - Solar Edition (no Wi-Fi) | `OpenBreathwork-fenix7pronowifi.prg` |
| fēnix 7S | `OpenBreathwork-fenix7s.prg` |
| fēnix 7S Pro | `OpenBreathwork-fenix7spro.prg` |
| fēnix 7X / tactix 7 / quatix 7X Solar / Enduro 2 | `OpenBreathwork-fenix7x.prg` |
| fēnix 7X Pro | `OpenBreathwork-fenix7xpro.prg` |
| fēnix 7X Pro - Solar Edition (no Wi-Fi) | `OpenBreathwork-fenix7xpronowifi.prg` |
| fēnix 8 43mm | `OpenBreathwork-fenix843mm.prg` |
| fēnix 8 47mm / 51mm / tactix 8 47mm / 51mm / quatix 8 47mm / 51mm | `OpenBreathwork-fenix847mm.prg` |
| fēnix 8 Pro 47mm / 51mm / MicroLED / quatix 8 Pro 47mm / 51mm | `OpenBreathwork-fenix8pro47mm.prg` |
| fēnix 8 Solar 47mm | `OpenBreathwork-fenix8solar47mm.prg` |
| fēnix 8 Solar 51mm / tactix 8 Solar 51mm | `OpenBreathwork-fenix8solar51mm.prg` |
| fēnix 9 43mm | `OpenBreathwork-fenix943mm.prg` |
| fēnix 9 47mm / 51mm | `OpenBreathwork-fenix947mm.prg` |
| fēnix 9 Pro 43mm | `OpenBreathwork-fenix9pro43mm.prg` |
| fēnix 9 Pro 47mm | `OpenBreathwork-fenix9pro47mm.prg` |
| fēnix 9 Pro 51mm | `OpenBreathwork-fenix9pro51mm.prg` |
| fēnix 9 Pro Solar 47mm | `OpenBreathwork-fenix9prosolar47mm.prg` |
| fēnix 9 Pro Solar 51mm | `OpenBreathwork-fenix9prosolar51mm.prg` |
| fēnix E | `OpenBreathwork-fenixe.prg` |
| Forerunner 165 | `OpenBreathwork-fr165.prg` |
| Forerunner 165 Music | `OpenBreathwork-fr165m.prg` |
| Forerunner 170 | `OpenBreathwork-fr170.prg` |
| Forerunner 170 Music | `OpenBreathwork-fr170m.prg` |
| Forerunner 255 | `OpenBreathwork-fr255.prg` |
| Forerunner 255 Music | `OpenBreathwork-fr255m.prg` |
| Forerunner 255s | `OpenBreathwork-fr255s.prg` |
| Forerunner 255s Music | `OpenBreathwork-fr255sm.prg` |
| Forerunner 265 | `OpenBreathwork-fr265.prg` |
| Forerunner 265s | `OpenBreathwork-fr265s.prg` |
| Forerunner 570 42mm | `OpenBreathwork-fr57042mm.prg` |
| Forerunner 570 47mm | `OpenBreathwork-fr57047mm.prg` |
| Forerunner 70 | `OpenBreathwork-fr70.prg` |
| Forerunner 955 / Solar | `OpenBreathwork-fr955.prg` |
| Forerunner 965 | `OpenBreathwork-fr965.prg` |
| Forerunner 970 | `OpenBreathwork-fr970.prg` |
| Instinct 3 AMOLED 45mm | `OpenBreathwork-instinct3amoled45mm.prg` |
| Instinct 3 AMOLED 50mm | `OpenBreathwork-instinct3amoled50mm.prg` |
| Instinct 3 Solar / Solar Tactical 45mm / 50mm | `OpenBreathwork-instinct3solar45mm.prg` |
| Instinct Crossover AMOLED | `OpenBreathwork-instinctcrossoveramoled.prg` |
| Instinct E 40mm | `OpenBreathwork-instincte40mm.prg` |
| Instinct E 45mm | `OpenBreathwork-instincte45mm.prg` |
| MARQ (Gen 2) Athlete / Adventurer / Captain / Golfer / Carbon Edition / Commander - Carbon Edition | `OpenBreathwork-marq2.prg` |
| MARQ (Gen 2) Aviator | `OpenBreathwork-marq2aviator.prg` |
| MARQ (Gen 3) Athlete / Adventurer / Aviator / Commander / Golfer / Diver | `OpenBreathwork-marq3.prg` |
| Venu 2 | `OpenBreathwork-venu2.prg` |
| Venu 2 Plus | `OpenBreathwork-venu2plus.prg` |
| Venu 2S | `OpenBreathwork-venu2s.prg` |
| Venu 3 | `OpenBreathwork-venu3.prg` |
| Venu 3S | `OpenBreathwork-venu3s.prg` |
| Venu 4 41mm | `OpenBreathwork-venu441mm.prg` |
| Venu 4 45mm / D2 Air X15 | `OpenBreathwork-venu445mm.prg` |
| Venu Sq 2 | `OpenBreathwork-venusq2.prg` |
| Venu Sq 2 Music | `OpenBreathwork-venusq2m.prg` |
| Venu X1 | `OpenBreathwork-venux1.prg` |
| vívoactive 5 | `OpenBreathwork-vivoactive5.prg` |
| vívoactive 6 | `OpenBreathwork-vivoactive6.prg` |

</details>

## Use

- **START** starts the timer. Press it again to stop, then **Resume**, **Save** or **Discard**.
- **BACK** marks a lap while recording. Before the start it leaves the app.
- On touchscreens, only the buttons start, stop and mark laps, as in the watch's own activities, so a sleeve or a
  wet finger cannot stop a session.
- Respiration rate usually appears after about two minutes, as in the built-in Breathwork activity.

## Updates

Open Breathwork doesn't update itself. To update it, download the new file for your watch from
[Releases](https://github.com/tbgihu/openbreathwork/releases/latest) and copy it over the old one, as when you
installed it. To hear of a new version, watch this repository for releases (**Watch › Custom › Releases**).

## Privacy and security

Open Breathwork asks the watch for two permissions: sensors, for your heart rate, and FIT, to record the activity.
It has no permission to reach your phone or the internet, so it can't send anything anywhere. The watch saves each
session as its own Breathwork activity and syncs it to Garmin Connect, as it does every activity. See
[SECURITY.md](SECURITY.md) for the details.

## Uninstall

Connect the watch by USB and delete `OpenBreathwork-<watch>.prg` from its `GARMIN/Apps` folder. The sessions you
recorded stay, on the watch and in Garmin Connect.

## Build

Needs the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) with its device files, Java, and a
developer key (`build.sh` says how to make one).

```sh
./build.sh               # bin/OpenBreathwork-<watch>.prg for every watch
./build.sh fr965         # only one watch, by its id in manifest.xml
./build.sh sim fr965     # build it and run it in the simulator
./build.sh store         # bin/OpenBreathwork.iq for the Connect IQ Store
```

`tools/make_icons.py` redraws the icons (needs Pillow).

## License

[Apache License 2.0](LICENSE)
