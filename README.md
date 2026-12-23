<div align="center">
  <img src="brand/pigmara-mark.png" alt="Pigmara logo" width="120" />
  <h1>Pigmara: 3D Yarn Sort Puzzle</h1>
  <p><b>Unwind colorful 3D wool sculptures by sorting yarn into matching columns,<br/>
  with boosters, daily rewards and hundreds of cozy levels.</b></p>

  <a href="https://github.com/nekonaru/pigmara/releases"><img src="https://img.shields.io/github/v/release/nekonaru/pigmara?style=flat-square&color=blue" alt="Release" /></a>
  <a href="https://github.com/nekonaru/pigmara/actions/workflows/build-apk.yml"><img src="https://github.com/nekonaru/pigmara/actions/workflows/build-apk.yml/badge.svg" alt="CI" /></a>
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Platform" />
  <img src="https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square" alt="Status" />
</div>

<br />

**English** | [Bahasa Indonesia](README.id.md)

> [!NOTE]
> Pigmara is fully offline. Progress is saved on your device, there is no account and no tracking.

---

## Table of Contents

- [About](#about)
- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [Usage](#usage)
- [Project Structure](#project-structure)
- [Development](#development)
- [Testing](#testing)
- [Continuous Integration](#continuous-integration)
- [FAQ](#faq)
- [Author](#author)
- [License](#license)

---

## About

**Pigmara** is a cozy 3D sorting puzzle for mobile. Every level is a knitted wool sculpture built from hundreds of soft triangle patches, and each patch is a pocket of colored yarn. Tap a patch to pull one strand out, and the strand drops into the stockroom column that matches its color. Three strands of the same color pop the column and make room for the next color. The sculpture unravels patch by patch until the wool is gone. If the stockroom jams, the level ends, so plan the order you unwind things in.

> _"Sort the yarn, free the wool."_

---

## Features

### Core gameplay

| Feature | Description |
|---------|-------------|
| **3D wool sculptures** | Eighteen sculpture families (cake, kitty, heart, star, mushroom, donut, cloud, flower, ice cream, bunny, bear, duck, strawberry, frog, moon, planet, ghost, sun) generated as soft knitted shapes |
| **Stockroom columns** | Every collected strand drops into a matching column, three of a kind pop with a burst |
| **Tap or drag** | Tap a patch to route the yarn automatically, or drag it into a specific column |
| **Swipe to rotate** | Drag anywhere on the sculpture to spin it and reach the hidden side |
| **Hold to peek** | Press and hold a patch to see through it and read the colors underneath |
| **Color focus** | Tap a yarn chip to spotlight one color on the sculpture |
| **Task targets** | Three 2D order cards fill three holes of their color for bonus coins |
| **Pinch and zoom** | Pinch the sculpture or use the side slider on crowded levels |
| **Layered wool** | Some patches hide a second color that is only revealed after the outer layer is gone |
| **340 levels** | A long difficulty curve with more colors, more pieces and more layers |
| **Easy, Hard and Crazy levels** | Every fifth and tenth level raises the pressure and locks stockroom columns |
| **Junk yarn** | Crazy levels start with two columns already clogged |
| **Coin Rush** | Every tenth level ends with a 15 second coin catching bonus round |
| **Step by step tutorial** | Teaches tapping, matching, rotating and boosters on the first three levels |
| **Resume** | Closing the app mid level keeps your place |

### Boosters and fairness

| Feature | Description |
|---------|-------------|
| **Add Column** | Opens an extra stockroom column when the queue feels tight |
| **Clear Column** | Empties every column, discarding the yarn |
| **Scissors** | Finds the color with the most wool left and collects three strands of it |
| **Free hint** | Pulses a patch that can safely be pulled right now |
| **Undo** | Steps back one collected strand, free of charge |
| **No soft locks** | A jammed stockroom is detected and offers retry or revive |
| **Zoom slider** | Pull the sculpture closer on crowded levels |

### Progression and rewards

| Feature | Description |
|---------|-------------|
| **Hearts** | Five lives, one regenerates every 20 minutes |
| **Coins** | Earned by winning, spent on boosters and card packs |
| **Daily reward** | Seven day cycle of coins, boosters and card tokens |
| **Daily quests** | Three quests per day drawn from a pool: clear levels, collect yarn, pop columns, use boosters and earn stars |
| **Ocean Race** | A three day points race against seven computer sailors with a live leaderboard and rank prizes |
| **Super Mode** | Every five wins in a row charges a boosted level with an extra column and double coins |
| **Rotating offers** | A one time Starter Pack plus a limited deal that rotates every three days |
| **Choose your offer** | Every ten cleared levels you pick one of three free rewards |
| **Player profile** | Your name and one of ten wool avatars, shown on the leaderboard |
| **Cards** | Four sets of collectible wool cards, standard and premium packs, duplicate cards turn into stars, a full set unlocks a stage theme |
| **Travel album** | Eight city pages that you build part by part into illustrated scenes |
| **Battle pass** | Free and premium tracks in 30 day seasons, tiers powered by level XP |
| **Mini Pass** | A five tier event track with its own rewards inside the battle pass |
| **Zen mode** | Practice any level with no hearts and no rewards |
| **Daily puzzle** | A date based level that pays a bonus once a day |
| **Gallery** | Finished sculptures can be viewed and spun in 3D |
| **Achievements** | Seven local milestones shown in Settings |
| **Shop and piggy bank** | Coin packs, hearts, boosters and coins saved from wins |
| **Winning streak** | Keeps track of your best run of wins |
| **Stats page** | Levels won, stars, cards, postcards and best streak in Settings |
| **Daily free coins** | 100 free coins in the shop every day |

### Presentation

| Feature | Description |
|---------|-------------|
| **Original 3D renderer** | Flat-shaded low poly wool with soft studio lighting, a warm outline and a harmonized palette, drawn with the Flutter canvas |
| **Cozy sound** | Synthesized effects and a looping music box melody |
| **Haptics** | Light feedback on picks, a stronger tap when a column pops |
| **Adaptive icon** | Branded launcher icon and a cream launch screen |

---

## Requirements

| Dependency | Minimum Version | Notes |
|------------|-----------------|-------|
| **Flutter** | 3.47 | Stable channel, required only to build from source |
| **Dart** | 3.13 | Ships with Flutter |
| **JDK** | 17 | Required only to build from source |
| **Android SDK** | API 34+ | Required only to build from source |
| **Android device or emulator** | Android 7.0 (API 24) | Required to run the app |
| **Xcode** | 15+ | Only to build the iOS app, on macOS |

> [!TIP]
> If you only want to play, you do not need Flutter, JDK, or the Android SDK. Download the APK from the [Releases](https://github.com/nekonaru/pigmara/releases) page instead.

### Never used a terminal? Start here

<details>
<summary><b>How to open a terminal on Windows</b></summary>

1. Press the **Windows** key, type `PowerShell`, then press **Enter**
2. A blue window opens. That is where you type commands
3. Every `flutter ...` or `git ...` command in this guide is typed in that window, followed by **Enter**

</details>

---

## Installation

### Option A: Download the APK (easiest)

1. Open the [Releases](https://github.com/nekonaru/pigmara/releases) page
2. Download `app-release.apk` from the latest release
3. Open it on your phone and allow installs from unknown sources if asked

> [!IMPORTANT]
> Pigmara needs no permissions beyond storage for its own save file. If a device asks for anything else, you can safely deny it.

### Option B: Build from source (for development / to read or change the code)

#### 1. Get the project code

<details>
<summary><b>I have Git installed</b></summary>

```bash
git clone https://github.com/nekonaru/pigmara.git
cd pigmara
```

</details>

<details>
<summary><b>I don't have Git</b></summary>

1. Open the repository page on GitHub
2. Click the green **`Code`** button, choose **`Download ZIP`**
3. Extract the ZIP to a folder of your choice
4. In the terminal, go into the extracted folder, for example:

```bash
cd Downloads/pigmara-main
```

</details>

#### 2. Install dependencies and verify

```bash
flutter pub get
flutter analyze
```

> [!IMPORTANT]
> `flutter analyze` must report **No issues found**.

#### 3. Build the APK

```bash
flutter build apk --release
```

The result is at `build/app/outputs/flutter-apk/app-release.apk`.

---

## Usage

### First launch

1. The game opens on the home screen with your current level on the big play button
2. Tap **PLAY** to start the level
3. Tap wool patches to collect yarn, swipe to rotate, hold to peek
4. Fill a column with three strands of the same color to pop it

> [!NOTE]
> Hearts are the only limit: a failed level costs one, and one heart comes back every 20 minutes.

### Everyday use

- **PLAY** continues from your current level
- **Zen** runs a level with no hearts and no rewards
- **Puzzle** opens the daily puzzle
- **Levels** opens the level browser for any level you have unlocked
- **Daily** claims the daily reward
- **Shop** buys coins, hearts, boosters and packs
- **Cards** opens card packs and fills your collection
- **Travel** shows the postcards you have earned
- **Gallery** shows the sculptures you finished
- **Battle Pass** tracks tier rewards from level XP
- **Settings** toggles sound, music and vibration, and resets progress

### Display Language

1. Open **Settings** from the home screen.
2. Tap **Language**.
3. Pick **English** or **Bahasa Indonesia**. The choice is saved with your progress.

---

## Project Structure

```
pigmara/
├── lib/
│   ├── main.dart                 # entry point
│   ├── app.dart                  # MaterialApp shell and AppScope
│   ├── core/                     # math, SDF primitives, surface nets mesher
│   ├── game/                     # level model, generator, shapes, controller
│   ├── render/                   # 3D projection, painter, raycast picking
│   ├── data/                     # save game, app state, cards, live ops, native bridge
│   └── ui/
│       ├── home_screen.dart      # home
│       ├── game/                 # in-game screen, stockroom, flights, popups
│       ├── meta/                 # shop, cards, travel, quests, ocean race, profile, settings
│       └── widgets/              # chunky buttons, pills, mascot, avatars
├── brand/                        # logo SVG, app icon renders
├── tool/                         # icon, sound and music generators
├── test/                         # unit and widget tests
├── integration_test/             # on-device end to end test
├── android/                      # Android runner and native bridge
├── ios/                          # iOS runner
├── pubspec.yaml
├── README.md                     # main documentation (English)
└── README.id.md                  # documentation (Bahasa Indonesia)
```

---

## Development

### Adding a new sculpture family

1. Write a builder in `lib/game/shape_families.dart` that returns a `ShapeFamily` with its SDF parts and regions
2. Register it in `shapeFamilyBuilders` and `shapeFamilyIds`
3. Add its display name in `level_generator.dart`
4. Run `flutter test` to check that every level still generates

### Tuning the difficulty curve

1. Open `lib/game/level_generator.dart`
2. Adjust `specForLevel`: color count, target pieces, level types and locked columns
3. Play test around level 1, 50 and 340 with the level browser

> [!WARNING]
> `brand/app-icon-1024.png`, the mipmaps and the iOS icon set are generated. Edit the SVG masters in `brand/` and run `python tool/generate_icons.py` instead of touching the PNGs by hand.

---

## Testing

Verification before every push, both must be clean:

```bash
flutter analyze
flutter test
```

| Check | Requirement |
|-------|-------------|
| `flutter analyze` | Must report **No issues found** (zero errors, zero warnings) |
| `flutter test` | Must pass the full suite |
| `flutter test integration_test -d <device>` | Optional end to end run on a device or emulator |

Lints are enforced through `analysis_options.yaml` (flutter_lints).

---

## Continuous Integration

| Workflow | Purpose |
|----------|---------|
| `build-apk.yml` | Analyze, test and build the release APK on every push to main |

The APK is uploaded as a workflow artifact named `pigmara-apk`.

---

## FAQ

<details>
<summary><b>Does Pigmara need internet?</b></summary>

No. The game is fully offline, including saves, sounds and the shop demos.

</details>

<details>
<summary><b>Where is my progress saved?</b></summary>

In a small JSON file inside the app's private storage on your device. It is plain JSON by design, since the game is fully offline. Uninstalling the app deletes it.

</details>

<details>
<summary><b>How do I get more hearts?</b></summary>

One heart regenerates every 20 minutes, up to five. You can also refill them in the Shop with coins.

</details>

<details>
<summary><b>The stockroom is full and nothing matches. What now?</b></summary>

That level is jammed. Use **Add Column** or **Clear Column** from the booster row, or tap **REVIVE** on the fail popup to clear the columns and continue.

</details>

<details>
<summary><b>Are the purchases real?</b></summary>

No. Pigmara ships without a billing SDK: coin packs, the battle pass and remove ads are clearly marked demos and never charge money.

</details>

<details>
<summary><b>Why is there no sound on iOS?</b></summary>

Sound effects and music are bundled for Android in this build. The iOS runner is functional but silent for now.

</details>

---

## Author

<div align="center">

| [![Nicolas Dwi Dharma](https://github.com/nekonaru.png?size=100)](https://github.com/nekonaru) |
|:---:|
| **Nicolas Dwi Dharma** |
| [github.com/nekonaru](https://github.com/nekonaru) |

</div>

---

## License

Distributed under the **MIT License**. See [`LICENSE`](LICENSE) for more information.
