# Jet transformer (robot <-> jet plane)

**Type:** accessory (toy)  **Status:** test print  **Material:** PLA body + PETG joint parts  **Printer:** Prusa XL+ 2T HF0.4

| Robot (143 mm tall) | Jet (179 mm long, 176 mm wingspan) |
|---|---|
| ![robot](out/preview_robot.png) | ![jet](out/preview_jet.png) |

## Goal
An original, chunky robot that turns into a jet, for a child (3+) to play with.
No glue, no screws, no supports.

Fixed details, no loose parts: an engine pod on each wing, a missile on each wingtip, a blaster on each forearm.

Surface details are all recessed (panel lines, rivets, vents, chest chevrons, fin stripes, gun ports in the nose),
so they change no outline and need no supports.

Ten joints:
- **Ball joints** in shoulders and hips: turn all the way round, swing out to the side (arms 25-35 deg, legs ~25 deg) and twist a little.
- **Hinges** in elbows and knees: bend one way (about 95 deg) and stop dead when straight, so the robot can stand.
- Head turns all the way round; the nose cone flips 180 deg.

Robot -> jet:
1. Turn the head to face forward, then swing the nose cone up off the chest and over the head.
2. Straighten the arms and lay them back along the body, on top of the wings.
3. Straighten the legs backwards: the toes become the twin tail fins, the soles are the engine nozzles.

## Parts (`_parts.scad`, all dimensions at the top)
| Plate | Material | Parts |
|---|---|---|
| `out/fit_test_ball.3mf` | PETG | short ball bar + three test sockets |
| `out/plate_petg.3mf`   | PETG (black) | shoulder ball bar, hip ball bar, nose axle, 4 rivets, 2 upper arms, 2 thighs, plus the ball fit test |
| `out/fit_test.3mf`     | PLA | bar with three test holes for the rivets and the nose axle |
| `out/plate_color1.3mf` | PLA, colour 1 | torso with wings, engines and missiles; 2 shins/feet |
| `out/plate_color2.3mf` | PLA, colour 2 | nose cone, head, 2 forearms with blasters |

Why two materials: every joint has one part that must flex when it is snapped together - the split
clamp ring around a ball, the split end of an axle or rivet. PETG bends there; PLA is stiffer and more
brittle and cracks or goes slack. So all flexing parts are PETG, and that is why the upper arms and
thighs (the sockets) are PETG too. Everything else is fine, and crisper, in PLA.

How the ball joint is built so it does not break: the balls are solid ends of a bar that goes right
through the body and prints lying down, so the layers run along the ball's neck instead of across it.
The socket is a ring that is split at the top and prints flat, so it opens like a clamp, in the plane of the layers.

## Print order
1. `plate_petg.3mf` (PETG, **Textured** sheet): every PETG part in one print, with the ball-joint fit test
   riding along. Do not rotate the parts. Pop a ball into the real sockets: they should hold a pose but still
   move without force. If they do not, try the three test sockets (1 / 2 / 3 notches = `BALL_FIT`
   0.00 / 0.10 / 0.20), set `BALL_FIT` in `_parts.scad` to the one that feels right, rebuild, and reprint only
   the upper arms and thighs. (`fit_test_ball.3mf` is the same test on its own, if you prefer to test first.)
2. `fit_test.3mf` (PLA, **Satin** sheet). Push the nose axle and a rivet through the three holes
   (1 / 2 / 3 notches = `JOINT_FIT` 0.05 / 0.00 / -0.05; round 2 - in round 1, 0.10 was the best of
   0.10 / 0.20 / 0.30 but a little slack). The right hole clicks on and turns stiffly but
   smoothly. If that is not hole 2, change `JOINT_FIT` and rebuild before printing the body.
   The test bar is as thick as an assembled knee, so it also shows the play along the rivet.
   Rebuild = `scripts/build.sh projects/jet-transformer`.
3. `plate_color1.3mf` and `plate_color2.3mf` (PLA, Satin sheet), each in its own colour.

- Orientation: as laid out on the plates
- Layer height / walls / infill: 0.2 mm / 3 / 20 % (PETG plate: 4 walls, 100 %)
- Supports: none

## Assembly
![parts on the PETG plate](out/guide_parts_petg.png)

![exploded assembly, robot seen from the front](out/guide_assembly.png)

(Picture captions are in Norwegian, for the owner.)

1. Elbows: lay a forearm tongue against an upper-arm tongue, push a rivet in from the inside (the
   countersunk side) until it clicks on the outside. Knees the same: thigh + shin.
   Left and right parts are mirrored: shoulder armour, blasters and tail fins face outwards.
2. Push the long ball bar through the shoulders and the short one through the pelvis (tight slide), centred.
3. Press each socket onto its ball until it pops in. Arms: fist forward. Legs: toe forward.
   The split in the socket points up.
4. Push the nose axle through the collar. Lay the nose on the chest, tip down, canopy into the chest
   pocket, and click both tabs onto the axle.
5. Head: push its pin into the hole on top of the collar until it clicks.
6. A limb that is pulled hard pops off its ball instead of breaking - just press it back on.

## Guesses to verify
- `BALL_FIT = 0.10`: how tightly the socket holds the ball. Use `fit_test_ball`.
- `BAR_FIT = 0.30`: the ball bars should slide into the body with firm thumb pressure and stay put.
  If a bar wanders sideways, lower it; if it will not go in, raise it.
- `JOINT_FIT = 0.00`: rivets and nose axle. Use `fit_test`.
- `LAP_EXTRA = 0.15`: forearm and shin are this much thicker than the rivet was designed for, to take up
  play along the rivet (0.15 mm left). If the rivet will not click through, lower it.
- The head is PLA and keeps its turning pin (no ball): it has to fit inside the nose, and a PLA socket would crack.

## Safety
Rivets, the nose axle and the head are small parts if pulled off, and the toy has not been tested to any toy standard.
Not for children under 3; check now and then that everything still clicks on firmly.

## Checks done
- Meshes solid; every part has a flat base and no overhang above ~48 deg.
- Collision test in OpenSCAD, about 280 poses: nose 0-180 deg against torso and head; head turned 0-180 deg;
  shoulders 0-180 deg x elbows 0-120 deg, and swung 0-35 deg out to the side; hips +/-90 deg x knees 0-120 deg,
  and spread 0-27 deg. Only the intended stops touch: elbow/knee past ~95 deg and past straight, legs folded
  behind the back, a hanging arm against the wing engine at ~30 deg, the ball necks at the end of their swing.
- Not test printed yet.

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
