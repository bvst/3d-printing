# Radiator pipe cover

**Type:** accessory
**Status:** done (v3 fitted)
**Material:** PETG (heating pipes can get hot enough to soften PLA). Template: also PETG (same sheet as TPU, no sheet swap).
**Printer:** Prusa XL+ 2T

## Goal
Cover the cut-out in the floor around the two radiator pipes. The existing grey cover is too small
and leaves a gap at the front. Fitted without disconnecting the pipes:

1. `strip` slides in sideways **from the right** behind the pipes, blocks up, flat against the wall.
2. `cap` slides in from the front, over the strip, until it meets the wall.

A bit of double-sided tape under the cap's edge holds it if needed. Don't glue: leave access to the pipes.

## Measurements
From photos, perspective-corrected against the printed template and a folding rule.

| What | Value | Certainty |
|------|-------|-----------|
| Pipe diameter `pipe_d` | 15 mm | good |
| Pipe centre to centre `pipe_cc` | 36.4 mm | +-0.3, photo of the fitted v2 cover |
| Wall to pipe centre `pipe_y` | left 19.6, right 21.2 mm | +-0.3, same photo |
| Plastic sleeves above the floor | 5-11 mm | approx.; the cover goes over them (12.6 mm free inside) |
| Floor to nuts | ~38 mm | approx.; cover is 15 mm high |
| Cut-out along / out from the wall | ~61 / 37-43 mm | approx. |

The slots are 16.8 mm wide (0.9 mm air each side); 1.5 mm between the blocks and the pipes.

## Print settings
Open `out/cover.3mf` in PrusaSlicer. (`template` was the measuring aid and is done.)

| Part | Material | Sheet | Orientation | Supports | Time |
|------|----------|-------|-------------|----------|------|
| template | PETG | Textured | flat, numbers up | none | ~16 min |
| cover (cap + strip) | PETG | Textured | cap upside down, strip flat | none | ~38 min |

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
| 2026-12-23 | template | 16 mm slot fits the copper but is too tight on the white sleeves, which rise above the floor | cover raised 8 -> 15 mm to go over the sleeves, wider slots and footprint |
| 2026-12-23 | cover, 15 mm high, 18.5 mm slots | fits: flush with the wall, flat on the floor, clears the sleeves, hides the cut-out. Pipes sit near the front of the slots; some gap at the sides and behind | optional: narrower slots, strip closer to the pipes |
| 2026-12-23 | v3: 16.8 mm slots placed per pipe, blocks 1.5 mm from the pipes | fits very well | - |
