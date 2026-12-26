# Restore Bay web playable — publishing kit

## What this build is

- **Title:** Restore Bay (in-game header: RESTORE BAY / DETAIL MASTER)
- **Engine:** Godot 4.8 web export, gl_compatibility, single-threaded (no COOP/COEP requirement).
- **Orientation:** portrait and landscape/square layouts, mouse and touch input.
- **Size limits:** initial engine + PCK loads the 8 studio vehicles, cabins, textures and OGG audio. See the `web-bundle.txt` log from the latest Actions run for exact file sizes.
- **Version:** 1.2.0 (Android version code 3).

## Portal SDK integration

`web/shell.html` loads the self-hosted Playgama Bridge runtime as the first script in `<head>`, then awaits `RestoreBayHost.init()` before starting the Godot engine. `tools/web_prepare.py` copies the runtime files next to `index.html` after export.

| Host | Detection | Ads | Storage | Notes |
| --- | --- | --- | --- | --- |
| Playgama and its partner network | `window.bridge` initialises with a real platform adapter | `bridge.advertisement.showInterstitial('level_completed')`, `showRewarded('coins_bonus')` | `bridge.storage.get/set(['profile'])` | `game_ready`, `level_started`, `level_completed`, pause/audio events handled |
| GameMonetize | hostname `gamemonetize` or `?portal=gm` | `sdk.showBanner()` pre-roll at first Start shift and at results; `sdk.showRewarded()` opt-in | local profile (GM has no cloud save requirement) | Game ID `o41kuwbastcpgz3vc2bx18lfaggtg7db` in `web/portal-config.js` |
| CrazyGames (direct fallback) | `?portal=crazygames` or non-bridge host | SDK v3 `requestAd('midgame'/'rewarded')`, `gameplayStart/Stop` | SDK data module | Can also run through Playgama's `crazy_games` adapter |
| Standalone | none of the above | none | Bridge mock storage / local fallback | Used for internal QA only |

Host events (pause, mute/audio state, rewarded result) arrive through a JS callback plus a polled queue in `autoload/host_bridge.gd`. Pausing gates `requestAnimationFrame` in the browser and pauses the Godot tree and master bus. The in-game speaker button and Settings sliders provide a user mute.

## Player flow and ad placements

- Menu → **Start shift** enters the job immediately with a non-blocking brief.
- Every job has 8 stages with live finger/mouse cleaning on layered masks, damage markers, and a ceramic polish finish.
- Results shows score, stars, pay, garage replay options and **one optional rewarded ad offer** for +150 coins (cooldown 150 s, clearly labelled, equal-sized primary button, reward only after host confirms completion).
- An interstitial request is made once on the results screen (natural break) and bridge/network frequency rules decide whether it shows. GameMonetize shows a video break at the first Start shift and at results.
- All ad failures continue gameplay; rewarded failures do not grant coins.

## Brand and store art (`docs/promo/`)

Generated with Gemini 3 Nano Banana key art and emblem, then composed with Poppins in `tools/brand.py` (source plates in `docs/plates/brand_*.jpg`):

- `cover_1920x1080.jpg`, `cover_1280x720.jpg`, `cover_social_1200x630.jpg`
- `cover_800x800.jpg`
- `cover_800x1200.jpg`, `cover_1080x1920.jpg` (Playgama portrait 9:16 slot)
- `thumb_512x512.jpg`, `thumb_512x384.jpg`, `thumb_512x340.jpg` (GameMonetize store sizes), `thumb_200x120.jpg`
- App icon and menu emblem: `assets/brand/app_icon.png`, `assets/brand/emblem.png`

## Build

```bash
python3 -m pip install Pillow==11.3.0
python3 tools/fleet.py
python3 tools/brand.py
# install ffmpeg; convert WAV audio to OGG before the web import
godot --headless --path . --import
godot --headless --path . --export-release "Web" build/web/index.html
python3 tools/web_prepare.py
(cd build/web && zip -q -r ../restore-bay-playable.zip .)
```

CI does this automatically in the `web` job and publishes the bundle to the `playable-hosting` branch (consumed by raw.githack) as well as uploading `restore-bay-web` and `restore-bay-apk` artifacts.

## Public URLs

- Playable: `https://raw.githack.com/tripglobepk-sketch/restore-bay/playable-hosting/index.html`
- Playgama qualification build: `https://playgama.ai/play/6v2piszgig7efk` (dashboard: `https://developer.playgama.com/applications/game/cmy4diimj3cl9l90hr8x147sk`)
- Archive (for portals): `https://raw.githubusercontent.com/tripglobepk-sketch/restore-bay/playable-hosting/restore-bay-playable.zip`
- Promo kit: `https://raw.githack.com/tripglobepk-sketch/restore-bay/playable-hosting/promo/`

## Submission tracker

- **Playgama** — **submitted for qualification on 2026-12-26.** Account created (Google sign-in, Restore Bay Studio). Game `cmy4diimj3cl9l90hr8x147sk`, build `restore-bay-playable.zip` (`cmy4lpf7d2qd1lb0hnet2eelk`, 26.6 MB), playable at `https://playgama.ai/play/6v2piszgig7efk`. Category Simulation, Desktop/iOS/Android, portrait + landscape, English, three Gemini covers, non-exclusive partner distribution accepted. Content check within 1 business day; qualification targets for Simulation are 100 qualifying plays, 6:30 average play time and 0.50 ad shows per play (first count tomorrow).
- **GameMonetize** — **submitted for activation on 2026-12-26** (dashboard shows "Cancel review"). Account created; game `Restore Bay Detail Master` (id 101957, game id `o41kuwbastcpgz3vc2bx18lfaggtg7db`, live build `https://uncached.gamemonetize.com/o41kuwbastcpgz3vc2bx18lfaggtg7db/`). Store images 512x384, 512x512 and 512x340 uploaded; description, controls, category (Hypercasual, Puzzle), tags and mobile flag saved; GameMonetize JS SDK integrated (`SDK_OPTIONS`, `sdk.showBanner()` at Start shift and results, `sdk.showRewarded()` for the +150 coin offer) and activation requested.
- **CrazyGames** — developer portal returned a temporary outage on first attempt; retry pending.
- **YouTube Playables** — reachable through Playgama partner distribution; direct early-access interest form optional.

## Known limitations

- No in-app purchases or multiplayer; not declared as features.
- English only.
- Android build ships without an ad plugin (rewarded button hidden there); web playable carries portal ads.
- Godot web export loads the full PCK before gameplay; measured initial bundle must stay within each partner's limit (see `web-bundle.txt` and test against each portal's QA tool).
- AI artwork is disclosed; code, layout, tools and audio processing are custom for this game.
