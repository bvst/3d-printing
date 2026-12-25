# Articulated dragon (leddet drage)

**Type:** toy
**Status:** test print
**Material:** PLA, Clas Ohlson Galaxy Purple      **Printer:** Prusa XL+ 2T, HF 0.4 nozzle

![Dragon posed in a curve](pose.png)

## Goal
A bendy dragon for the kids. It prints in one piece with 11 working joints: no assembly, no supports.
About 311 x 136 x 34 mm. Scales, claws, teeth, slit eyes, ringed horns and folded wings are part of the model. 

| Joints | Clearance per side | Turns to each side |
|--------|--------------------|--------------------|
| neck (3) | 0.50 mm | 30 degrees |
| body (4) | 0.40 mm | 18 degrees |
| tail (4) | 0.45 mm | 28 degrees |

## Print settings
Open the .3mf in PrusaSlicer (all settings are already in it).

| File | What | Time | Filament |
|------|------|------|----------|
| `out/fit_test_def.3mf` | round 2: short chain, joints D / E / F. **Optional** | ~1 h | 16 g |
| `out/dragon.3mf`   | the dragon. new lock, loose neck, stiffer body, soft tail | ~4 h 45 min | 81 g |

- Sheet: Satin, clean
- Orientation: as modelled, flat on the bed
- 0.20 mm layers, 3 walls, 15 % infill, Clas Ohlson PLA settings (220 C)
- Supports: **none**. Supports would lock the joints.

## Reading the fit test
Let it cool, then bend each joint gently until it lets go. The letter sits on the socket it belongs to.

| Letter | Clearance per side | Lock and bend |
|--------|--------------------|---------------|
| D | 0.40 mm | new: deeper ledge, knob held above the neck, 30 degrees |
| E | 0.45 mm | same |
| F | 0.50 mm | same |

Choose the one that moves best without coming off. Set NECK / BODY / TAIL in `_dragon.scad`
and rebuild the dragon.

## Unverified
- The dragon was made before the D/E/F ladder was printed: the new lock is only checked on the computer. Pull and twist hard before giving the dragon to a child.
- Not for children under 3: a broken-off piece could be a choking hazard.

## Files
- `lib/flex_joint.scad`: the joint, reusable for other figures, with all test results
- `_dragon.scad`: all geometry and design choices (piece list, widths, joint sizes)
- `check_joints.py`: checks that pieces don't touch when straight or bent, and that every joint stays captive
  (~2 min). `check_joints.py pose.stl out/dragon.stl` also writes the print-ready STL; then run `scripts/make_3mf.py`.
  A full `build.sh` gives the same dragon but takes about 15 min.

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
| 2026-12-25 | fit test A/B/C (0.3/0.4/0.5 mm, old lock) | C moved great but came off after some use. B seems strong enough, but too stiff. | Stronger lock, 30 degree bend, round 2 with D/E/F |
| 2026-12-25 | dragon, new lock, movement per joint | (waiting for print) | |
