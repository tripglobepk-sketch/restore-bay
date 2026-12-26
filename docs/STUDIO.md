# Studio progress

- Base b5a51c5 preserved on backup/pre-transformation. GitHub Actions 51667422115 passed the original smoke suite and exports.
- c9d9ebf added a Pillow bake using Gemini plates instead of generating separate car images for each cleaning stage. The studio bake passed CI.
- 4f15215 integrated all eight vehicles, cabin photos, body masks, inspection, contracts and bay upgrades. Capture scene uses desktop GL under Xvfb, not phone hardware.
- APK 1.1.0 is built at version code 2. No production keystore configured: CI creates an ephemeral signing key each run. Retain the original APK or back up saves to avoid signing-key conflicts.
- Device testing remains outstanding. CI signing without a configured release key is ephemeral; do not uninstall a previous version without backing up its save. No store submission.

- d393459 passed smoke checks, GL capture and Android verification in run 51862466158. Inspected home, wash, cabin and repair. Follow-up: lower the apparent car position relative to the floor, remove tiled water circles and move the bin off progress.
