# Working on this repo

Goal: design printable objects from real-world measurements — repairs, replicas, and
accessories that complement things the owner already has. See README.md for the workflow.

## Rules for new designs
- One folder per object under `projects/<kebab-name>/`, started from `projects/_template/`.
- OpenSCAD, parametric. Measured values in a "Measured" block at the top, design choices below.
  Never bury a magic number in geometry.
- Use `lib/common.scad` tolerances (`FIT_*`, `hole()`) instead of ad-hoc clearances.
- If a dimension is unknown, ask for it (and say exactly how to measure it) rather than guess.
  If a guess is unavoidable, mark it `// GUESS - verify` and list it in the README.
- Design for FDM: flat base, overhangs ≤ 45°, walls ≥ 1.2 mm (prefer 2.4), avoid supports.
  Orient so layer lines don't run across the main load (layers split apart easily).
- For repairs, ask where the original broke and reinforce that spot.
- Material: PLA indoors/low heat; PETG for strength/water/mild heat; ASA outdoors/car; TPU flexible.
- Always run `scripts/build.sh projects/<name>`, look at the PNG, and confirm the mesh is solid.
- Commit generated `out/*.stl` so they can be downloaded and printed straight away.
- For a critical fit, also offer a small "fit test" part (just the mating feature) to print first.
