# 3d-printing

Parametric, measured, printable designs for three kinds of objects:

| Type          | What it is                                   | Examples |
|---------------|----------------------------------------------|----------|
| **repair**    | Replaces or fixes a broken part              | knobs, clips, battery covers, hinges, feet |
| **replica**   | A copy of a real-world object, from measurements | a part you want spares of, a lost piece |
| **accessory** | Something new that complements what you own  | mounts, holders, organisers, adapters |

## Workflow

1. **Describe it** — what it is, what broke / what it should do. Photos with a ruler in frame help.
2. **Measure** — copy `templates/measurements.md` into the project and fill it in (calipers, 3× each).
3. **Design** — `projects/<name>/*.scad` (OpenSCAD). Measured values sit at the top of the file
   so a mis-measurement is a one-number fix.
4. **Build** — `scripts/build.sh projects/<name>` → `out/*.stl`, `out/*.png` preview, mesh check, and
   `out/*.3mf`: a PrusaSlicer project with printer, material and settings already chosen
   (from the project's `slicer.ini`). Open the .3mf in PrusaSlicer → Slice → print.
5. **Test print** — often just the critical part first (e.g. only the hole that fits the shaft).
6. **Log & adjust** — record result in the project README's print log, tweak, reprint.

## Layout

```
lib/common.scad        tolerances (FIT_*), screw holes, nut traps, heat-set inserts, rounded boxes
scripts/build.sh       render STL + PNG, run mesh checks
scripts/check_stl.py   watertight / size / weight estimate
scripts/estimate_time.py  print time + grams for a built .3mf
scripts/make_3mf.py    STL + settings -> PrusaSlicer project (.3mf)
slicer/                Prusa XL presets for PLA / PETG / TPU
templates/             measurement sheet
projects/_template/    copy this to start a new project
projects/<name>/       one folder per object (README, measurements, .scad, out/)
```

## Printer

Prusa XL+ Dual-Head (2T, HF 0.4 nozzles, enclosure, 360 × 360 × 360 mm), Satin and Textured PEI sheets. Materials: PLA, PETG, TPU.

| Material | Use for | Sheet |
|----------|---------|-------|
| PLA  | indoor parts, prototypes, fit tests | Satin |
| PETG | strong parts, water, heat (car, sun, dishwasher-near) | Textured (or Satin + glue stick) |
| TPU  | flexible: feet, bumpers, gaskets, grips | Textured |

## Recommended tools

None are owned yet (measurements so far: folding rule + photos, then a printed gauge).

| Tool | Why | Priority |
|------|-----|----------|
| **Digital caliper, 150 mm, steel** | Outside, inside and depth to 0.01 mm. Replaces photo estimates and most gauge prints. Budget ones (200–400 kr) are fine; Mitutoyo 500-196-30 (~1500 kr) if it should last. Avoid plastic/carbon. | buy first |
| Radius gauge set | Rounded corners on covers and cases | later |
| Angle finder / protractor with arm | Slanted faces (e.g. the chair cap's floor angle) | later |
| Steel rule, 150 or 300 mm | Lies flat as a photo reference; better than a folding rule | later |
| Thread pitch gauge | Only for parts that screw onto existing threads | if needed |
| Deburring tool + needle files | Clean edges, ease a tight fit without reprinting | finishing |
| Drill bits in 0.5 mm steps or a hand reamer | Printed holes come out tight; open them to exact size | finishing |

With a caliper, skip the measuring-gauge round and go straight to a fit test of the real part.

## Calibrate tolerances once

Every printer is a bit different. Print `projects/tolerance-test`, then set `FIT_PRESS`, `FIT_SNUG`, `FIT_LOOSE`
and `HOLE_COMP` in `lib/common.scad`. All projects pick them up.

## Requirements

OpenSCAD (2021+), Python 3 with `trimesh` (`pip install trimesh numpy`), and the `prusa-slicer`
command for making .3mf files. For printing: PrusaSlicer (Mac/Windows/Linux).
