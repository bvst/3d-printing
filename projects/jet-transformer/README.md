# Jet transformer (robot <-> jet plane)

**Type:** accessory (toy)  **Status:** test print  **Material:** PETG  **Printer:** Prusa XL+ 2T HF0.4

| Robot (139 mm tall) | Jet (179 mm long, 172 mm wingspan) |
|---|---|
| ![robot](out/preview_robot.png) | ![jet](out/preview_jet.png) |

## Goal
An original, chunky robot that turns into a jet in three moves, for a child to play with.
Nine parts, no glue, no screws, no supports.

Robot -> jet:
1. Swing the nose cone up off the chest and over the head (it hides the head, the canopy ends up on top).
2. Lay the arms back along the body, on top of the wings.
3. Straighten the legs backwards: the toes become the twin tail fins, the soles are the engine nozzles.

## Parts (`_parts.scad`, all dimensions at the top)
| Part | Count | Notes |
|---|---|---|
| torso (head, wings, collar, pelvis in one piece) | 1 | printed on its back |
| nose cone | 1 | printed belly down |
| arm | 2 | identical, printed on the side |
| leg | 2 | mirrored pair, printed on the outer side (fin on the bed) |
| axle | 3 | shoulder (71 mm), hip (47 mm), nose (37 mm); printed lying on the flat |

Joints: each axle is flatted so it cannot turn in the body; the limbs turn on its round sides and
are held by a snap lip on the split axle end.

## Assembly
1. Push the long axle through the shoulders, the medium one through the pelvis, the short one through the collar.
2. Squeeze an axle end and push a limb on until it clicks past the lip. Arms: fist forward. Legs: fin on the
   outside, toe forward. Nose: lay it on the chest, tip down, canopy into the chest pocket, then click both tabs on.
3. To take a limb off again: squeeze the axle end with pliers and pull.

## Print settings
Open `out/plate.3mf` in PrusaSlicer (everything for one toy on one plate, settings from `slicer.ini`).

- Material: **PETG** (the snap axles need its toughness; PLA lips may crack). Sheet: **Textured**.
- Orientation: as laid out on the plate. Do not rotate the axles: they must lie on their flat.
- Layer height / walls / infill: 0.2 mm / 3 / 20 %
- Supports: none
- Two colours: give parts a different extruder in PrusaSlicer (right-click the object -> Split -> To objects), e.g. torso one
  colour, nose/arms/legs another.

**Print `out/fit_test.3mf` first** (10 min): one axle and a bar with three holes, marked 1 / 2 / 3 notches =
`JOINT_FIT` 0.10 / 0.20 / 0.30. The right hole clicks on and turns stiffly but smoothly, so the robot holds a pose.
If that is not hole 2, change `JOINT_FIT` in `_parts.scad` and run `scripts/build.sh projects/jet-transformer`.

## Guesses to verify
- `JOINT_FIT = 0.20`: tolerances in `lib/common.scad` were calibrated in PLA; PETG may want 0.10 or 0.30. Use the fit test.

## Safety
The axles are small parts once pulled out, and the toy has not been tested to any toy standard.
Not for children under 3; check now and then that the limbs still click on firmly.

## Checks done
- Mesh solid; every part has a flat base and no overhang above ~47 deg.
- Collision test in OpenSCAD: nose 0-180 deg, arms 0-180 deg, legs +/-90 deg against torso and each other: clear.
  (Legs stop against the torso just past 90 deg, on purpose.)

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
