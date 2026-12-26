# QA report

## Playable 1.2 (web)

- Web playable export (Godot 4.8, single-threaded, `build/web`, 26.6 MB zip) boots on the hosted Playgama build (`https://games.playgama.net/cmy4lpf7d2qd1lb0hnet2eelk/index.html`). The menu rendered with emblem, title, car and workflow buttons; tapping **Start shift** entered stage 1 directly with the job brief banner, timer and rubbish stage. Verified in the chat browser on a phone viewport.
- Playgama QA tool (manual mode) logged `PlaygamaBridge v2.5.3 initialized`, `Get language: en`, `Get storage data`, confirming the Bridge runtime and host adapter start in the portal iframe. Guided certification could not finish on the 1 Mbps mobile test link because the 48 MB initial engine payload took longer than the 120 s Game Ready window; the same build loaded fully in the direct hosted tab.
- GameMonetize build uploaded and live at `https://uncached.gamemonetize.com/o41kuwbastcpgz3vc2bx18lfaggtg7db/`; page served the game title plus the GameMonetize ad overlay (Skip / 15 s countdown). SDK integration matches the current GameMonetize HTML5 docs.
- Portal covers and thumbnails regenerated from the Gemini plates: 800x800, 1080x1920, 1920x1080, 512x512, 512x384, 512x340.

## Studio edition 1.1

Verified on `studio-transformation`, commit `13d11f8`, with Godot 4.8 and Actions run #51883255448. Signed APK artifact: `restore-bay-apk` (v1.1.0, code 2). Four 405 × 900 captures from the running desktop GL build: `studio-screens` artifact. No physical device was available.

- Reframed the showroom so the vehicle sits against the floor instead of floating mid-air. Added a contact shadow.
- Replaced tiled bubble water marks with randomly placed animated beads. Pressure wash, dry foam and wet reflections remain separate controls.
- All eight studio vehicles and clean cabin photographs are loaded through the model table. Transparent silhouettes cover vehicle only, and decoration stations follow body coordinates rather than the old generic vector frame.
- Repair stage early-exit is fixed: an empty repair list advances to polish; each stage completion releases the active canvas so the next stage can receive input.
- Added lifecycle pause and recovery for focus loss, with a resumable card. Restores canvas input on resume.
- Smoke tests emit touch press, drag and release through the viewport and verify that foam progress increases; test that empty repairs advance; bay upgrade purchase and save round trip; sequential unlock of all eight jobs; exactly one daily-contract payout.
- No raw logs are displayed with signing values. CI contains bake, test, GL capture, APK and web stages.

Limitations: parts positions are hand tuned in `autoload/game_data.gd` and interior artwork is a single fixed view per vehicle. AI art is stylised/rendered rather than a licensed 3D model set. New UI grabs show the Garage and Tools buttons' labels but their borders and icons look clipped at the bottom edge of the header area; treat as a layout defect for the next iteration. The car reference treatment in `tests/capture.tscn` is not a full phone performance test.

## Baseline 1.0 (historical)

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
