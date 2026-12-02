# Tolerance test (kalibrering av passform)

**Type:** calibration  **Status:** ready to print  **Material:** PLA first (repeat for PETG later)
**Printer:** Prusa XL+ 2T, HF 0.4 nozzle

Prints in ~45 min, ~18 g PLA (PrusaSlicer estimate). Just open `out/fit_test.3mf` in PrusaSlicer. Results go into `lib/common.scad` so every project fits right.

## Print settings
- As modelled, flat on the bed, no supports
- 0.20mm Balanced ★ @XL+ HF0.4, 3 walls, 20 % infill
- Satin sheet for PLA
- All of this is already set in the .3mf

## How to read the result
1. **Square holes:** push the 10 mm peg into each hole (label = how much bigger the hole is, in mm, total).
   - Tightest hole the peg goes into *with force and stays* -> `FIT_PRESS`
   - Tightest one it slides into *without wobble*            -> `FIT_SNUG`
   - First one where it moves *freely*                       -> `FIT_LOOSE`
2. **Round holes:** measure each hole with calipers (or try drill bits).
   `HOLE_COMP` = average of (nominal − measured). Typical: 0.1–0.3.
3. Write the numbers here and update `lib/common.scad`.

## Result log
| Date | Material | Sheet | PRESS | SNUG | LOOSE | HOLE_COMP | Notes |
|------|----------|-------|-------|------|-------|-----------|-------|
| 2026-12-02 | Generic PLA | Satin | 0.10 | 0.25 | 0.35 | 0.30 | XL+ 2T HF0.4. 0.1 goes fully in with force and is hard to remove (true press fit; peg slightly worn after several tries); 0.2 press-in, steady; 0.3 slight play; 0.4 more play. Round holes (drill bits): 4 mm and 5 mm holes take 3.5/4.5 bits with play but not 4.0/5.0 -> ~0.3 undersize |
