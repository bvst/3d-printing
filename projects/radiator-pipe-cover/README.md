# Radiator pipe cover

**Type:** accessory
**Status:** test print (template first; three dimensions are estimates)
**Material:** PETG (heating pipes can get hot enough to soften PLA). Template: also PETG (same sheet as TPU, no sheet swap).
**Printer:** Prusa XL+ 2T

## Goal
Cover the cut-out in the floor around the two radiator pipes. The existing grey cover is too small
and leaves a gap at the front. Fitted without disconnecting the pipes:

1. `strip` slides in sideways behind the pipes, blocks up, flat against the wall.
2. `cap` slides in from the front, over the strip, until it meets the wall.

A bit of double-sided tape under the cap's edge holds it if needed. Don't glue: leave access to the pipes.

## Measurements (read from photos, folding rule in frame)
| What | Value | Certainty |
|------|-------|-----------|
| Cut-out along the wall | ~57 mm | ok, 11.5 mm overlap each side |
| Cut-out out from the wall | 37-43 mm | ok, 12 mm or more overlap |
| Pipe diameter `pipe_d` | 15 mm | GUESS - verify (standard size) |
| Pipe centre to centre `pipe_cc` | 36 mm | GUESS - verify |
| Wall to pipe centre `pipe_y` | 22 mm | GUESS - verify (photos say 18-25) |

### Using the template
Remove the old cover. Lay the template on the floor, numbers up, and slide it in from the front
until it touches the wall, left pipe in the narrow slot. Read:
- **A**: number level with the front of the left pipe -> `pipe_y = A - pipe_d/2` (expected ~29.5)
- **B**: number level with the right edge of the right pipe, left pipe centred in its slot -> `pipe_cc = B`
  (expected ~36; the long ticks are 32, 36 and 40)
- Does the outline cover the whole cut-out? Does it catch on the plastic sleeves?

Put the values in `_part.scad` and rebuild.

## Print settings
Open `out/template.3mf` first, then `out/cover.3mf`, in PrusaSlicer.

| Part | Material | Sheet | Orientation | Supports | Time |
|------|----------|-------|-------------|----------|------|
| template | PETG | Textured | flat, numbers up | none | ~16 min |
| cover (cap + strip) | PETG | Textured | cap upside down, strip flat | none | ~30 min |

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
