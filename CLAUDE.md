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
- Spools and colours are listed in `FILAMENT.md`: suggest colours from there, and update it when the owner
  buys or finishes a spool.
- Printing with a Clas Ohlson spool: add `# filament = clas-ohlson` to the project's `slicer.ini` and rebuild
  (their max temperature is below Prusa's generic presets). Ask which spool is used if it isn't clear.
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
- For a critical fit, also offer a small "fit test" part (just the mating feature) to print first.

## Lessons from past projects
- **Photo-only measurements are unreliable.** In lg-ice-dispenser-pin a screw used as scale made the
  estimate ~2x too big. Use a reference of known size in the same plane (ruler, coin, or a part we printed),
  shot straight from above. Without calipers, print a **fit-test ladder** instead of trusting one estimate.
- **Fit-test ladders:** same part at several scales (start wide, e.g. 50–116 %), each with a letter engraved
  on a face that is free in use; continue letters across rounds (A–E, F–J, K–M) so "M fitted" is unambiguous.
  Narrow down one variable per round (overall scale, then a single feature such as hole size or a D-flat).
  Keep the geometry in `_part.scad` (`module part(s, tag, ...)`); `variants_*.scad` and the final `part.scad` call it.
- **Holes for steel pins/roll pins:** printed small holes come out tight and roll pins are oversize until
  pressed in. Print a hole strip (e.g. 2.2–3.2 mm in 0.2 steps) and use what fits: a ~2.5 mm roll pin needed 2.6.
- **Pins/axles print lying down** (layers along the axis) with a small `bed_flat` (0.4 mm) so they need no support.
  Tall-and-narrow ones (>~12 mm high) get a 3 mm brim; small ones print fine without (cleaner finish).
- `fill_density = 100%` needs `fill_pattern = rectilinear` (the XL default "grid" can't do 100 %; 3MF export fails).
- Print times: `python3 scripts/estimate_time.py projects/<name>/out/<part>.3mf` (local PrusaSlicer is older than
  the profiles, so it swaps the start G-code; add ~5 min). Give times for PLA vs PETG when asked.
- **Bendy figures / print-in-place joints:** use `lib/flex_joint.scad` (how to use it, rules and test results are in its
  header); `projects/articulated-dragon` is the example. Clearance alone doesn't decide strength: 0.5 mm moved best but
  came off with a shallow lock, so deepen the lock instead of only tightening the gap. Log every new result in that header.
- Old glue in a mating hole changes the fit: ask about earlier repair attempts.
- A part proven by a fit test keeps the tolerances it was printed with: freeze them in the part's own file
  (see `_pin.scad`), so recalibrating `lib/common.scad` later doesn't silently change it.
