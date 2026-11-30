# Tolerance test (kalibrering av passform)

**Type:** calibration  **Status:** ready to print  **Material:** PLA first (repeat for PETG later)
**Printer:** Prusa XL, 0.4 nozzle

Prints in ~1 hour, ~18 g PLA. Just open `out/fit_test.3mf` in PrusaSlicer. Results go into `lib/common.scad` so every project fits right.

## Print settings
- As modelled, flat on the bed, no supports
- 0.20 mm layers (Prusa "0.20mm SPEED" or "STRUCTURAL" profile), 3 walls, 20 % infill
- Satin sheet for PLA
- All of this is already set in the .3mf

## How to read the result
1. **Square holes:** push the 10 mm peg into each hole (labels = clearance in mm).
   - Tightest hole the peg goes into *with force and stays* -> `FIT_PRESS`
   - Tightest one it slides into *without wobble*            -> `FIT_SNUG`
   - First one where it moves *freely*                       -> `FIT_LOOSE`
2. **Round holes:** measure each hole with calipers (or try drill bits).
   `HOLE_COMP` = average of (nominal − measured). Typical: 0.1–0.3.
3. Write the numbers here and update `lib/common.scad`.

## Result log
| Date | Material | Sheet | PRESS | SNUG | LOOSE | HOLE_COMP | Notes |
|------|----------|-------|-------|------|-------|-----------|-------|
