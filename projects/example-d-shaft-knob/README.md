# Example: replacement D-shaft knob

**Type:** repair  **Status:** example  **Material:** PLA or PETG

Lost/broken knob on a stove, radio, amp or fan? Measure the shaft, edit the
three values at the top of `knob.scad`, then `scripts/build.sh projects/example-d-shaft-knob`.

## Print settings
Open `out/knob.3mf` in PrusaSlicer (PETG, 4 walls, 30 % infill already set).
- Orientation: flat side down (as modelled), shaft hole pointing down
- 0.2 mm layers, 4 walls, 30 % infill, no supports
- If it's too tight/loose: change `FIT_SNUG` in `lib/common.scad` or pass a `fit` value.
