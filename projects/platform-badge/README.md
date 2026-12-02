# Perrong 9¾-merke, rundt (Harry Potter)

**Type:** accessory (julegave)
**Status:** designing
**Material:** PLA, two colours as two parts: **dark** (tool 2) + **light** (tool 1)      **Printer:** Prusa XL+ 2T HF0.4

![preview](out/badge_top.png)

## Goal
The round station badge: light disc with a dark "9¾" (stacked fraction), dark arched banner with
"PLATFORM", dark rim. Ø120 mm disc, 120 × 133 mm overall, 5.6 mm thick. One keyhole on the back.

## How the colours work
The object has **two parts**, the same thing you get with right-click → Split → To parts:
- `badge_dark` → **Extruder 2**: the back (3.6 mm), rim, banner, numbers.
- `badge_light` → **Extruder 1**: the disc face and the PLATFORM letters, inlaid flush in the top 1.2 mm.

To swap colours, change the Extruder column of the parts in PrusaSlicer's object list.
Original look: black in tool 2, white (or cream/yellow) in tool 1. Red in tool 2 also works.

## Customise (top of `badge.scad`)
`R` (size), `word`, fonts, `num_size`/`frac_size`, `mount` ("keyhole" or "none").

## Measurements / guesses
- `screw_head_d = 8.0`, `screw_shank_d = 4.0` – **GUESS - verify** against the screw/nail.

## Print settings
Open `out/badge.3mf` in PrusaSlicer (settings from `slicer.ini`).
- Sheet: **Satin**, back down. No supports (keyhole roof is a short bridge).
- 0.2 mm layers, 2 walls, 20 % infill, ironing on top from the profile.
- Tool changes only in the top 6 layers. Local slice: ~1 h 05 min, ~27 g dark + ~13 g light.

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
