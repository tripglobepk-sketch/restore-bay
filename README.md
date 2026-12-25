# Restore Bay — Detail Master

A premium 2D vehicle cleaning and restoration game for Android, built with
Godot 4.8 and GDScript. Every vehicle arrives filthy: rubbish in the cabin,
sticky seats, caked mud, corrosion, cracked glass. You clean it, repair it,
polish it, and get paid.

Original project. No third-party game assets, brands or code. Art is drawn as
vector graphics, the grime/rust/background plates were generated for this
game, and all music and sound effects are synthesised.

## Install the game

The built APK is `build/android/restore-bay-debug.apk` (Android 7.0+, arm64 and
x86_64). Install it with:

```bash
adb install -r build/android/restore-bay-debug.apk
```

Or copy the file to the phone and open it (allow "install unknown apps").
The APK is signed with the standard Android debug key, so it is a debug build —
see `docs/BUILD.md` for a signed release build.

## Play the web build

The same project exports to HTML5, which was used for automated play testing:

```bash
godot --headless --path . --export-release "Web" build/web/index.html
cd build/web && python3 -m http.server 3000
```

## Controls

* Touch / drag on the vehicle to use the selected tool.
* Drag rubbish onto the bin.
* Tap a damage marker with the repair kit.
* Everything is one finger. Landscape is not used: the game is portrait only.

## Jobs

Eight restoration jobs, including River Crossing and Concours Night. Before opening the project, install Pillow 11.3.0 and run `python3 tools/fleet.py` (see docs/BUILD.md). Each job has eight stages:

1. Clear the rubbish
2. Vacuum the interior
3. Wipe away stains
4. Cover the body in foam
5. Pressure wash the mud and foam off
6. Kill the rust
7. Repair damage (lamp, glass, dents, rusted arch)
8. Ceramic polish

A score, 1–3 stars and payment follow. Coins buy tool upgrades; each tool has
four levels (radius and cleaning power). Vehicles 2–8 unlock in order.

## Systems

* Layer-based dirt: grime, corrosion, foam and polish are separate mask layers
  painted at runtime, mixed by a canvas shader (`assets/shaders/dirt.gdshader`).
* Progress is tracked on a 44 × 48 cell grid so scoring never reads pixels back
  from the GPU.
* Persistent profile in `user://restore_bay_profile.json`: coins, stars, best
  score, upgrade levels, settings, daily bonus streak, statistics.
* Achievements, daily bonus, tool shop, statistics and settings screens.
* Music, SFX and haptic feedback with a volume and vibration setting.
* Optional rewarded-ad interface in `autoload/monetization.gd`. It ships
  disabled — no ad SDK is bundled and no ad is ever faked.

## Project layout

```
autoload/        save system, content data, audio, haptics, theme, ads stub
scenes/main.tscn single scene, screens are built in code
scripts/main.gd  screen router + debug deep links for QA
scripts/screens/ menu, garage, gameplay, results, modals
scripts/dirt_canvas.gd   interactive cleaning surface + progress grid
scripts/damage_overlay.gd procedural cracks, dents, broken lamp
scripts/fx.gd    particles, floating text, screen shake
assets/vehicles/ 6 exterior + 6 interior vector drawings (generated)
assets/ui/       icons, tool art, rubbish props, logo, icon, splash
assets/tex/      grime, rust, dirt layouts, foam, particles, body alpha maps
assets/audio/    synthesised music and effects
tools/           asset generators (Python + Godot scripts)
tests/           headless smoke test
docs/            build guide, gameplay guide, QA report, screenshots
```

## Build and test

See `docs/BUILD.md`. Short version:

```bash
godot --headless --path . res://tests/test_runner.tscn   # 98 checks
godot --headless --path . --export-debug "Android" build/android/restore-bay-debug.apk
```

## Credits and licences

See `CREDITS.md`. Fonts: Poppins (SIL Open Font License). Engine: Godot 4.8
(MIT). All other art, audio, code and design created for this project.

## Legacy screenshots (1.0 web build)

![Menu](docs/shots/01_menu.png)
![Rubbish](docs/shots/03_trash.png)
![Vacuum](docs/shots/04_vacuum.png)
![Foam](docs/shots/05_foam.png)
![Wash](docs/shots/06_wash.png)
![Repair](docs/shots/08_repair.png)
![Results](docs/shots/09_results.png)
![Garage](docs/shots/10_garage.png)

See `docs/QA.md` for what was tested and what was not.
