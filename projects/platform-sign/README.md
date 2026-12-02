# Perrong 9¾-skilt (Harry Potter)

**Type:** accessory (julegave)
**Status:** done
**Material:** PLA, two colours: **red** (tool 2) + **white** (tool 1)      **Printer:** Prusa XL+ 2T HF0.4

![preview](out/sign_colour.png)

## Goal
A 180 × 80 mm wall sign, red plate with a white raised frame and "PLATFORM 9¾ / KING'S CROSS".
Two keyholes on the back hang it on two screws or nails.

## Customise (top of `sign.scad`)
- `subtitle` – "KING'S CROSS", or her name, or "" for none.
- `mount` – "keyhole" or "none" (e.g. glue on magnets or use a small stand instead).
- `font_main`, sizes and `sign_w`/`sign_h` are all parameters.

## Measurements / guesses
- `screw_head_d = 8.0`, `screw_shank_d = 4.0` – **GUESS - verify** against the screw/nail you hang it on.
  Measure the head diameter with calipers; it must be ≤ 8 mm (or change the value and rebuild).
- `key_pitch = 120` mm between the two screws (mark the wall with this spacing, same height).

## Print settings
Open `out/sign.3mf` in PrusaSlicer (settings come from `slicer.ini`).

- Sheet: **Satin**, back side down (keyholes face the sheet). No glue needed for PLA.
- Filament: **white PLA in tool 1, red PLA in tool 2.** The object starts on tool 2 (Extruder column = 2).
- Colour change: tool change to tool 1 at **z = 5.2 mm** (first layer above the 5.0 mm plate) is already in
  the .3mf – you see it as a tick on the layer slider. Everything from there up (frame + text, 1.2 mm) is white.
  If you change `plate_t` or `relief`, update `# toolchange = ...` in `slicer.ini` to `plate_t + 0.2`.
- Layer 0.2 mm, 3 walls, 20 % infill, ironing on the top (red) surface from the profile.
- Supports: none. The keyhole head channel has a short (8 mm) bridge as its roof.
- Estimate (local slice): ~1 h 15 min, ~45 g red + ~4 g white.
- Other way round (red in tool 1)? Set `# extruder = 1` and `# toolchange = 5.2:2` in `slicer.ini`, or in
  PrusaSlicer: object Extruder = 1 and right-click the slider tick → change extruder to 2.

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
| 2026-12 | v1 | Printed, looked very good | Owner wants the round station badge -> projects/platform-badge |
