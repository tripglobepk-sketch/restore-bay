# QA report

Build tested: `1.0.0` (Godot 4.8 stable, GL Compatibility renderer).

## Automated checks

Command: `godot --headless --path . res://tests/test_runner.tscn`

Result: **98 checks, 0 failures** (`RESULT: PASS`).

The suite verifies:

* every vehicle exterior/interior drawing, every tool icon, rubbish prop, trophy
  icon, background, particle texture, audio file and the dirt shader loads,
* the menu and garage screens build,
* coins, tool upgrades, upgrade effects, the daily bonus (and that it cannot be
  claimed twice) and the daily achievement work,
* the profile round-trips through JSON on disk,
* all six jobs build both cleaning canvases with zero starting progress,
* all six jobs run start to results through the test hook and record stars,
  scores and the full collection,
* results data reaches the results screen for every job.

Static script check: `godot --headless --path . --check-only --script <file>`
passes for every file in `autoload/`, `scripts/` and `tests/`.

## Visual and interaction checks (web build, 430 × 900 portrait)

Played in a real browser with mouse input, which the engine maps to touch
events. Screenshots are in `docs/shots/`.

| Check | Result |
| --- | --- |
| Menu layout, logo, coin chip, quick actions | Pass |
| Job intro card and "Clock in" | Pass |
| Rubbish stage: items visible, dragged, bin placed under the cabin | Pass |
| Vacuum: brush paints, grime lifts, progress bar advances | Pass |
| Foam: foam layer appears where painted, progress bar advances | Pass |
| Wash: jet removes foam and grime together, clean paint is revealed | Pass |
| Rust and repairs: rust coating, crack/lamp/dent drawings, wrench markers | Pass |
| Polish: shine layer and sweep highlight | Pass |
| Results: stars animate, score/pay/time rows, buttons | Pass |
| Garage: six cards, stars, locked and unlocked states | Pass |
| Scale check at 430 × 900 and 1024 × 659 (desktop ratio) | Layout adapts |

## Android build validation

```
aapt2 dump badging build/android/restore-bay-debug.apk
package: name='com.restorebay.game' versionCode='1' versionName='1.0.0'
minSdkVersion:'24' targetSdkVersion:'36'
application-label:'Restore Bay'
native-code: 'arm64-v8a' 'x86_64'
apksigner verify -> Verified (CN=Android Debug)
```

The APK contains the Godot runtime for `arm64-v8a` and `x86_64` plus the
packed game data. It installs on Android 7.0 or newer.

## Not verified in this environment

* **No physical Android device or emulator was available.** The APK was built,
  signed and inspected, but the game was not launched on Android hardware. Sound,
  vibration, the safe-area layout of a real phone and the touch feel should be
  checked on a device before release.
* **No Google Play / store submission was made** and no release keystore exists
  yet. The shipped APK is a debug build (same code, debuggable flag set).
* **GitHub Actions was not executed here** — the workflow is written for the
  hosted runner and was not run on github.com from this sandbox (no repository
  credentials). The same steps were run manually and pass locally.
* Performance was not profiled on a low-end phone. The dirt system uses a
  256 × 282 mask texture per layer and a 44 × 48 progress grid, updated only
  while a tool is painting.

## Known limitations

* Foam reads as a soft white layer; the bubble detail is subtle at phone scale.
* Vehicle art is stylised vector work, not photographic; interiors are drawn in
  a single viewpoint per model.
* Interior dirt is limited to the seat and floor area by design.
* English only; no localisation.
* Rewarded ads are an interface only and ship disabled.
