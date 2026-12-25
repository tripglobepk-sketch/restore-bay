# Gameplay guide

## Studio edition 1.1

After Heritage, unlock Summit 4X (heavy trail mud) and Solar V12 (short concours deadline). Restored cars have an Inspect restoration option in the garage. Hold the arrival button at payout to compare paint conditions. The daily score target rotates at UTC midnight and pays 250 coins once per day, separately from login rewards. The Tools panel sells three bay upgrades for 500, 1000 and 1500 coins, each adding 10% of the base fee.

## The loop

A customer drops off a wreck. You work through eight stages, then get scored,
paid and a star rating. Coins buy tool upgrades. Finishing a job unlocks the
next vehicle.

## Stages

| # | Stage | View | Tool | What you do |
| --- | --- | --- | --- | --- |
| 1 | Clear the rubbish | interior | Hands | Drag each item into the bin under the car |
| 2 | Vacuum the interior | interior | Vacuum | Sweep over the dirty seats and carpet |
| 3 | Wipe away stains | interior | Sponge | Scrub the sticky marks |
| 4 | Cover it in foam | exterior | Foam cannon | Paint foam over the whole body |
| 5 | Pressure wash | exterior | Washer | Blast mud and foam off the panels |
| 6 | Kill the rust | exterior | Rust scrubber | Work the corroded patches |
| 7 | Repair the damage | exterior | Repair kit | Tap each marked part |
| 8 | Polish to a shine | exterior | Ceramic polish | Buff the paint |

Every cleaning tool paints a soft brush into a dirt layer. The layer is mixed on
top of the artwork by a shader, so the car changes continuously under your
finger: mud thins out, foam bubbles appear, rust fades, polished panels pick up
a moving highlight. Particles match the tool (water, foam, dust, sparks).

The pressure washer also dissolves foam while it cleans, so the wash stage
reads as one continuous action.

## Tools and upgrades

| Tool | Effect | Levels |
| --- | --- | --- |
| Vacuum | removes interior grime | 4 (radius + power) |
| Sponge | removes interior stains | 4 |
| Foam cannon | adds foam | 4 |
| Pressure washer | removes grime and foam | 4 |
| Rust scrubber | removes corrosion | 4 |
| Ceramic polish | adds shine | 4 |

Upgrades cost 260 / 520 / 900 coins. Upgrade a tool in the Tools panel from the
main menu.

## Score and pay

* Base 560 points for a complete job.
* Up to 280 points for finishing inside the target time.
* Up to 160 points for technique (few wasted strokes).
* Stars: 900+ = 3 stars, 720+ = 2, otherwise 1 (jobs are 10 points stricter per
  level).
* Pay: the job's base fee plus 12% per extra star. Best score and best time are
  stored per job.

## Meta game

* **Garage** — the collection. Locked vehicles show which job unlocks them.
* **Daily bonus** — 120 coins plus 20 per day of streak, available every 20 h.
* **Trophies** — eight achievements (first restoration, three stars, 50 items of
  rubbish, 1,000 coins earned, full collection, sub-90 s job, first upgrade,
  daily bonus).
* **Statistics** — restored vehicles, stars, rubbish, coins, strokes, wasted
  effort, best score, time in the bay, jobs done.
* **Settings** — music and SFX volume, vibration, reset progress.

## Difficulty curve

Jobs 1–6 raise dirt density, corrosion, the amount of rubbish (5 → 14 items) and
the number of repairs (0 → 4 parts), and lengthen the target time (150 s → 270 s).
Repairs add a broken headlight, a cracked windshield, a dented fender and a
rusted arch; each has its own damage drawing.

## Monetization

Rewarded ads exist only as an interface (`autoload/monetization.gd`) and are
disabled. There are no purchases, no timers that block play and no ads of any
kind in the shipped build.
