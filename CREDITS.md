# Credits and licences

## Project

Restore Bay — Detail Master. Design, code, art direction, audio and testing
created for this project. Project licence: MIT (see `LICENSE`).

## Engine and tools

* **Godot Engine 4.8** — MIT licence, https://godotengine.org
* **Poppins** typeface (Indian Type Foundry) — SIL Open Font License 1.1,
  https://fonts.google.com/specimen/Poppins
* **Python, Pillow, NumPy** — used by the asset generator scripts in `tools/`.

## Art

* Studio exteriors, cabins, hex-lit bay, key-art cover and shield emblem: generated with Gemini (Nano Banana), captured as image plates in `docs/plates/brand_*.jpg` and processed by `tools/fleet.py` and `tools/brand.py`. Vehicles are fictional and not manufacturer endorsed.
* Icons, tool art, rubbish props, bin, logo and splash: original vector work
  produced by `tools/art_ui.py` and `tools/art_brand.py`.
* Environment plates (lawn at golden hour, workshop bay) and the grime / rust
  photo textures were generated with the image generator available in the build
  environment, then processed by `tools/art_tex.py` into game-ready layers.
  They contain no text, logos or brands.
* Dirt layouts, foam, bubbles, particles, vignette and shadows are procedural
  (`tools/art_tex.py`).
* Damage drawings (cracks, dents, broken lamp, rusted arch) are drawn in code
  by `scripts/damage_overlay.gd`.

## Audio

Every sound in `assets/audio/` is synthesised from scratch by
`tools/audio_gen.py` (oscillators, filtered noise, simple envelopes). No
samples, loops or third-party recordings are used.

## Third-party services

No analytics, ad networks, payment providers or online services are integrated.
