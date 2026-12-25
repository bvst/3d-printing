# Articulated dragon (leddet drage)

**Type:** toy
**Status:** test print
**Material:** PLA, Clas Ohlson Galaxy Purple      **Printer:** Prusa XL+ 2T, HF 0.4 nozzle

![Dragon posed in a curve](pose.png)

## Goal
A bendy dragon for the kids. It prints in one piece with 11 working joints: no assembly, no supports.
About 305 x 136 x 34 mm. Scales, claws, teeth, slit eyes, ringed horns and folded wings are part of the model. Each joint turns 20 degrees to each side.

## Print settings
Open the .3mf in PrusaSlicer (all settings are already in it).

| File | What | Time | Filament |
|------|------|------|----------|
| `out/fit_test.3mf` | short chain, joints A / B / C. **Print first** | ~55 min | 15 g |
| `out/dragon.3mf`   | the dragon | ~4 h 25 min | 76 g |

- Sheet: Satin, clean
- Orientation: as modelled, flat on the bed
- 0.20 mm layers, 3 walls, 15 % infill, Clas Ohlson PLA settings (220 C)
- Supports: **none**. Supports would lock the joints.

## Reading the fit test
Let it cool, then bend each joint gently until it lets go. The letter sits on the socket it belongs to.

| Letter | Clearance per side |
|--------|--------------------|
| A | 0.3 mm |
| B | 0.4 mm (what `dragon.3mf` uses now) |
| C | 0.5 mm |

Choose the tightest one that moves freely. If it isn't B, set `gap` in `_dragon.scad` and rebuild.

## Unverified
- `gap = 0.4` is a guess until the fit test is printed.
- Joint strength is not tested. Pull hard on the fit test before giving the dragon to a child.
- Not for children under 3: a broken-off piece could be a choking hazard.

## Files
- `_dragon.scad`: all geometry and design choices (piece list, widths, joint sizes)
- `check_joints.py`: checks that pieces don't touch when straight or bent, and that every joint stays captive
  (~1.5 min). A full `build.sh` takes about 15 min because of the scales; use `-D only=N` to render one piece.

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
