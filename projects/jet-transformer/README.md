# Jet transformer (robot <-> jet plane)

**Type:** accessory (toy)  **Status:** test print  **Material:** PLA body + PETG axles  **Printer:** Prusa XL+ 2T HF0.4

| Robot (143 mm tall) | Jet (179 mm long, 176 mm wingspan) |
|---|---|
| ![robot](out/preview_robot.png) | ![jet](out/preview_jet.png) |

## Goal
An original, chunky robot that turns into a jet, for a child (3+) to play with.
No glue, no screws, no supports.

Fixed details, no loose parts: an engine pod on each wing, a missile on each wingtip, a blaster on each forearm.

Ten joints: head turns, nose cone flips, 2 shoulders, 2 elbows, 2 hips, 2 knees.
Elbows and knees bend one way (about 95 deg) and stop dead when straight, so the robot can stand.

Robot -> jet:
1. Turn the head to face forward, then swing the nose cone up off the chest and over the head.
2. Straighten the arms and lay them back along the body, on top of the wings.
3. Straighten the legs backwards: the toes become the twin tail fins, the soles are the engine nozzles.

## Parts (`_parts.scad`, all dimensions at the top)
| Plate | Material | Parts |
|---|---|---|
| `out/plate_color1.3mf` | PLA, colour 1 | torso with wings, 2 upper arms, 2 shins/feet |
| `out/plate_color2.3mf` | PLA, colour 2 | nose cone, head, 2 forearms, 2 thighs |
| `out/plate_axles.3mf`  | PETG (black) | 3 axles (shoulder 76 mm, hip 47 mm, nose 37 mm), 4 rivets (elbows, knees) |
| `out/fit_test.3mf`     | PLA | bar with three test holes |

Why two materials: the axle ends are split and must squeeze together to snap a limb on. PETG bends
there; PLA is stiffer and more brittle and can crack. Everything else is fine (and crisper) in PLA.

Joints: an axle is flatted so it cannot turn in the body; the limbs turn on its round sides and are
held by the snap lip. Elbows and knees are lap joints held by a rivet with a countersunk head.
The head has its own snap pin.

## Print order
1. `plate_axles.3mf` (PETG, **Textured** sheet). Do not rotate the parts: they must lie on their flats.
2. `fit_test.3mf` (PLA, **Satin** sheet). Push an axle end and a rivet through the three holes
   (1 / 2 / 3 notches = `JOINT_FIT` 0.10 / 0.20 / 0.30). The right hole clicks on and turns stiffly but
   smoothly. If that is not hole 2, change `JOINT_FIT` in `_parts.scad` and run
   `scripts/build.sh projects/jet-transformer` before printing the body.
3. `plate_color1.3mf` and `plate_color2.3mf` (PLA, Satin sheet), each in its own colour.
   With both heads loaded you can also import one plate into the other and give its parts extruder 2.

- Orientation: as laid out on the plates
- Layer height / walls / infill: 0.2 mm / 3 / 20 % (axles: 4 walls, 100 %)
- Supports: none

## Assembly
1. Elbows: lay a forearm tongue against an upper-arm tongue, push a rivet in from the inside (the
   countersunk side) until it clicks on the outside. Knees the same: thigh + shin.
   Left and right parts are mirrored: the shoulder armour, the tail fins and the rivet clicks face outwards.
2. Push the long axle through the shoulders, the medium one through the pelvis, the short one through the collar.
3. Squeeze an axle end and push the limb on until it clicks. Arms: fist forward. Legs: toe forward.
4. Nose: lay it on the chest, tip down, canopy into the chest pocket, then click both tabs onto the collar axle.
5. Head: push its pin into the hole on top of the collar until it clicks.
6. To take something off again: squeeze the split end with pliers and pull.

## Guesses to verify
- `JOINT_FIT = 0.20`: tolerances in `lib/common.scad` were calibrated PLA-in-PLA; a PETG axle in a PLA hole may
  want 0.10 or 0.30. Use the fit test.

## Safety
Axles, rivets and the head are small parts if pulled off, and the toy has not been tested to any toy standard.
Not for children under 3; check now and then that everything still clicks on firmly.

## Checks done
- Meshes solid; every part has a flat base and no overhang above ~48 deg.
- Collision test in OpenSCAD, 219 poses: nose 0-180 deg against torso and head, head turned 0-180 deg,
  shoulders 0-180 deg x elbows 0-120 deg, hips +/-90 deg x knees 0-120 deg. Only the intended stops touch
  (elbow/knee past ~95 deg and past straight; legs folded behind the back).
- Not test printed yet.

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
