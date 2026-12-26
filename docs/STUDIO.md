# Studio progress

- Base b5a51c5 preserved on backup/pre-transformation. GitHub Actions 51667422115 passed the original smoke suite and exports.
- c9d9ebf added a Pillow bake using Gemini plates instead of generating separate car images for each cleaning stage. The studio bake passed CI.
- 4f15215 integrated all eight vehicles, cabin photos, body masks, inspection, contracts and bay upgrades. Capture scene uses desktop GL under Xvfb, not phone hardware.
- APK 1.1.0 is built at version code 2. No production keystore configured: CI creates an ephemeral signing key each run. Retain the original APK or back up saves to avoid signing-key conflicts.
- Device testing remains outstanding. CI signing without a configured release key is ephemeral; do not uninstall a previous version without backing up its save. No store submission.

- 13d11f8 completed run 51883255448: validates, tests, captures and Android export succeeded. Checked new home, wash and rubbish captures; showroom floor and irregular beads are visible. Remaining layout issues are listed in docs/QA.md.

## Next practical work
- Add an explicit touch-first “garage” view with restrained controls near the thumbnail edge, not a forced full width button below the torn edge.
- Give `screen.debug_jump` captures a reset of elapsed time and a display of elapsed score; auto-check no overlap on tiny 640 × 1136.
- Generate a real Android emulator/device check; save migration and interruption tests on actual hardware.
