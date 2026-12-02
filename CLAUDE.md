# Working on this repo

Goal: design printable objects from real-world measurements — repairs, replicas, and
accessories that complement things the owner already has. See README.md for the workflow.

## Owner's setup
- Printer: **Prusa XL+ Dual-Head (2T)** with enclosure (build volume 360 x 360 x 360 mm), **High-Flow 0.4** nozzles.
  It is the XL+, NOT the Original XL: G-code for "XL" triggers a compatibility warning on the printer.
  PrusaSlicer printer preset: "Prusa XL+ 2T HF0.4 nozzle". Parts print on tool 1 by default; the 2nd head allows two colours or
  two materials in one print (e.g. PETG body + TPU grip, or PLA part + PETG as easy-release support).
- Sheets: **Satin** (smooth, glossy-ish bottom; default for PLA) and **Textured powder-coated PEI**
  (textured bottom, releases PETG easily; good for TPU too).
- Materials on hand: **PLA, PETG, TPU**. No ASA/ABS -> for outdoor/car parts use PETG.
- Always state in the project README: material, sheet, orientation, supports.
- PETG on satin: use glue stick as a separator (it can bond too hard). Prefer textured for PETG.
- The owner writes in Norwegian: reply in Norwegian; code/comments may stay in English.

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
- Material: PLA indoors/low heat; PETG for strength/water/mild heat; TPU flexible (feet, bumpers, gaskets, grips).
- Always run `scripts/build.sh projects/<name>`, look at the PNG, and confirm the mesh is solid.
- Every project has a `slicer.ini` (`# material = pla|petg|tpu` + PrusaSlicer overrides such as
  perimeters/fill_density/support_material). build.sh then writes `out/<part>.3mf` with all settings
  embedded (see slicer/README.md). Commit `out/*.stl` and `out/*.3mf` so they can be printed straight away.
- The owner uses PrusaSlicer on a Mac: point them to the .3mf, not raw settings.
- Two colours/materials: put `// tools: white red` in the .scad and draw each part when `part == "<name>"`;
  build.sh writes `<base>_<name>.stl` per tool and one .3mf with part k on tool k (see projects/mamma-snowflake).
- For a critical fit, also offer a small "fit test" part (just the mating feature) to print first.
