// Jet transformer - shared dimensions and part modules (included by plate_*.scad, fit_test.scad)
//
// Body frame used by every module (parts are modelled in JET mode, in place):
//   x = sideways, y = robot up / jet forward, z = robot front / jet up.
//   z = 0 is the robot's back = the jet's belly = the print bed for the torso.
include <../../lib/common.scad>

// ---------- Measured dimensions ----------------------------------
// None: this is a free design, nothing has to fit an existing object.

// ---------- Design choices: joints -------------------------------
ROD_D     = 7;      // axle diameter (arcs carry the rotating limb)
ROD_FLAT  = 5.2;    // axle thickness across the flats (prints lying on a flat, locks in the body)
JOINT_FIT = 0.20;   // GUESS - verify with fit_test: limb hole = ROD_D + this. Smaller = stiffer joint
LIP       = 0.40;   // snap lip height (per side) that keeps a limb on the axle
LIP_LEN   = 2.5;    // length of the lip / lead-in cone
SLIT_W    = 2.2;    // slit that lets the axle end squeeze together
SLIT_LEN  = 12;     // slit length inboard of the lip
PLAY      = 0.3;    // sideways gap between moving parts
RING_WALL = 2.4;    // material around a limb hole
RING_R    = (ROD_D + JOINT_FIT + HOLE_COMP) / 2 + RING_WALL;   // outer radius of a joint eye

// Ball joints (shoulders, hips): solid balls on the ends of a PETG bar through the body;
// the socket is a split clamp ring in the upper arm / thigh (PETG too: it is the part that flexes).
BALL_D    = 10;
BALL_FIT  = 0.10;   // GUESS - verify with fit_test_ball: socket sphere = BALL_D + this. Smaller = stiffer joint
BALL_LIP  = 0.30;   // how much smaller (per side) the socket mouth is than the ball
BAR_W     = BALL_D; // bar through the body: as wide as the ball so the ball passes through the seat
BAR_T     = 7;      // bar thickness = print height; the ball is flattened to this
BAR_FIT   = 0.30;   // GUESS - verify: bar seat clearance (tight slide, the bar must not wander sideways)
NECK      = [5.5, 2];   // ball neck: width, corner chamfer
SOCKET_WALL = 2.6;
SOCKET_SLOT = 1.6;  // split in the clamp ring
ARM_GAP   = 4;      // gap body-arm: lets the arm swing ~35 deg out to the side
LEG_GAP   = 3;      // gap pelvis-leg: ~27 deg
SOCKET_RS = (BALL_D + BALL_FIT + HOLE_COMP) / 2;            // socket sphere radius as modelled
MOUTH_D   = BALL_D - 2 * BALL_LIP + HOLE_COMP;              // socket mouth as modelled
BALL_IN   = sqrt(pow(SOCKET_RS, 2) - pow(MOUTH_D / 2, 2));  // ball centre this far inside the limb's inner face
SOCKET_R  = SOCKET_RS + SOCKET_WALL;                        // outer radius of the clamp ring

// ---------- Design choices: body ---------------------------------
TORSO_W = 40;  TORSO_H = 44;  TORSO_D = 20;
SH_Y    = TORSO_H - 8;  SH_Z = 11.5;              // shoulder axis (high enough that a bent elbow clears the wing)
HIP_Y   = -12;          HIP_Z = TORSO_D / 2;      // hip axis
PELVIS_W = 10;

NECK_W   = 22;                                     // collar block that carries the nose hinge
HINGE_Y  = TORSO_H + RING_R + 0.5;                 // nose hinge axis: just above the shoulders ...
HINGE_Z  = TORSO_D + PLAY;                         // ... and level with the chest, so the nose folds flat onto it

HEAD_W   = 15;     // head core; ears add EAR_T per side
EAR_T    = 3.2;
FACE_Z   = 16;     // face plane; brow and crest stand 1 mm proud (= HEAD_Z1)
HEAD_TOP = 22;      // head top, measured from the hinge axis
HEAD_Z0  = 4;  HEAD_Z1 = 17;                       // head back / face

WING_T    = 3;
WING_SPAN = 66;     // per side, outside the torso
WING_ROOT = [3, 30];   // trailing / leading edge y at the root
WING_TIP  = [-12, 2];  // trailing / leading edge y at the tip

// ---------- Design choices: engines and weapons (all fixed, no loose parts) ----
ENGINE   = [11, 12, 32];   // wing engine pod: width, height, length
ENGINE_X = 60;             // pod centre: a hanging arm can still swing ~20 deg out before it touches
ENGINE_Y = 26;             // pod front (intake)
MISSILE  = [5, 5.5, 24];   // wingtip missile: width, height, length
BLASTER  = [3.9, 17];      // forearm blaster: barrel height, length (longer and it blocks the elbow)

// ---------- Design choices: nose ---------------------------------
TAB_T     = 4;      // hinge tab thickness
NOSE_W    = NECK_W + 2 * PLAY + 2 * TAB_T;
NOSE_Y0   = HINGE_Y + RING_R + 0.5;                // rear face (jet mode)
NOSE_BODY = 18;     // straight section that hides the head
NOSE_LEN  = 52;
NOSE_WALL = 2.5;
BELLY_Y0  = 14;     // the belly wall starts this far ahead of the hinge: the later it starts, the taller the head can be
TIP_R     = 4;      // blunt tip - child safe
CANOPY    = [6, 12, 3.2];   // half width, half length, height above the nose

// ---------- Design choices: limbs --------------------------------
LEG_W  = 12.7;
ARM_W  = LEG_W;   // same as the leg, so elbows and knees share one rivet
ARM_D  = 12;  ARM_LEN = 42;  FIST = [13, 14];   // fist: length, depth
PAD    = 2;       // shoulder armour, extra thickness on the outside
ELBOW_Y = SH_Y - 20;
KNEE_Y  = HIP_Y - 26;
HALF_GAP = PLAY;  // gap between the two halves of a lap joint
CSK    = 1.5;     // countersunk rivet head
LEG_D  = 15;  SOLE_Y = -70;
FIN_T  = 4;   FIN_TOP_Z = 44;  HEEL_Z = -5;        // foot = tail fin (toe) + ventral fin (heel)
TOE    = [9, 9];  // boot toe: length forward, height
NOZZLE_D = 9;                                       // engine nozzle recess in the sole

// The limb radius that still clears the nose's belly wall when the nose swings: the head must stay inside it.
HEAD_SWEEP_R = norm([BELLY_Y0, HINGE_Z - NOSE_WALL]) - 0.5;
NECK_Z   = HEAD_Z0 + ROD_FLAT / 2;                 // neck pin axis: the pin's flat is the head's back = its print bed
NECK_LEN = 7;                                       // neck pin bearing length in the collar
COLLAR_TOP = HINGE_Y + RING_R;

// ---------- Helpers ----------------------------------------------
// Extrude a 2D profile drawn in (y, z) along +x.
module yz_extrude(h) rotate([90, 0, 90]) linear_extrude(h) children();

// Round limb hole along x through a part, chamfered both ends (elephant foot, easy start for the lip).
module limb_hole(x0, w, y, z) {
    d = ROD_D + JOINT_FIT;
    translate([x0, y, z]) rotate([0, 90, 0]) {
        translate([0, 0, -0.01]) hole(d, w + 0.02);
        for (e = [0, 1]) translate([0, 0, e * w]) mirror([0, 0, e])
            translate([0, 0, -0.01]) cylinder(d1 = d + HOLE_COMP + 1.2, d2 = d + HOLE_COMP, h = 0.6);
    }
}

// Countersink for a rivet head, on the face x = x0 looking +x.
module csk_hole(x0, y, z) translate([x0 - 0.01, y, z]) rotate([0, 90, 0])
    cylinder(d1 = ROD_D + 2 * CSK + 0.8, d2 = ROD_D + 0.5, h = CSK + 0.15);

// 2D (y, z) end of a lap-joint tongue around pivot [y, z]: round, except one corner left (nearly)
// square so the joint stops dead when straight.  sy / sz = which corner (+1 / -1).
module lap_end(y, z, r, sy, sz) translate([y, z]) {
    circle(r = r);
    intersection() { translate([sy > 0 ? 0 : -r, sz > 0 ? 0 : -r]) square(r); circle(r = r + 1.8); }
}

// One snap end, along +x from x = 0: shaft of length len, then the lip. Centred on the axis, flats in z.
module snap_end(len, root = 0, lip = LIP) intersection() {
    union() {
        translate([-root, 0, 0]) rotate([0, 90, 0]) cylinder(d = ROD_D, h = len + root + 0.01);
        translate([len, 0, 0]) rotate([0, 90, 0]) cylinder(r1 = ROD_D / 2 + lip, r2 = ROD_D / 2 - 0.5, h = LIP_LEN);
    }
    translate([-root - 1, -ROD_D, -ROD_FLAT / 2]) cube([len + root + LIP_LEN + 2, 2 * ROD_D, ROD_FLAT]);
}
module snap_slit(len, slit) {
    translate([len + LIP_LEN - slit, -SLIT_W / 2, -ROD_FLAT]) cube([slit + 1, SLIT_W, 2 * ROD_FLAT]);
    translate([len + LIP_LEN - slit, 0, 0]) cylinder(d = SLIT_W, h = 2 * ROD_FLAT, center = true, $fn = 24);
}

// Flatted axle seat through the body along x (centred on x = 0). Flat roof = clean bridge.
module rod_seat(w, y, z) {
    c = FIT_LOOSE + HOLE_COMP;
    translate([0, y, z]) rotate([0, 90, 0]) rotate([0, 0, 90]) linear_extrude(w + 0.02, center = true)
        intersection() {
            circle(d = ROD_D + c);
            square([ROD_D + 2, ROD_FLAT + c], center = true);
        }
}

// Seat for a ball bar through the body along x. Flat roof = clean bridge.
module bar_seat(w, y, z) translate([0, y, z])
    cube([w + 0.02, BAR_W + BAR_FIT + HOLE_COMP, BAR_T + BAR_FIT + HOLE_COMP], center = true);

// Ball bar: lying on its flat, along x, centred. mid = body width, gap = body-to-limb gap.
module ball_bar(mid, gap) translate([0, 0, BAR_T / 2]) {
    xc = mid / 2 + gap + BALL_IN;
    cube([mid, BAR_W, BAR_T], center = true);
    for (s = [-1, 1]) scale([s, 1, 1]) {
        translate([mid / 2 - 0.01, 0, 0]) rotate([90, 0, 90]) linear_extrude(xc - mid / 2)
            polygon([for (q = [[1, 1], [-1, 1], [-1, -1], [1, -1]], k = [0, 1])
                let (a = (q[0] * q[1] > 0) ? k : 1 - k)
                [q[0] * (NECK[0] / 2 - a * NECK[1] / 2), q[1] * (BAR_T / 2 - (1 - a) * NECK[1] / 2)]]);
        translate([xc, 0, 0]) intersection() {
            sphere(d = BALL_D, $fn = 64);
            cube([2 * BALL_D, 2 * BALL_D, BAR_T], center = true);
        }
    }
}
module shoulder_bar() ball_bar(TORSO_W, ARM_GAP);
module hip_bar()      ball_bar(PELVIS_W, LEG_GAP);

// Socket cut into a limb whose inner face is x = x0: sphere, through bore, and the split (towards +y).
module socket_cut(x0, w, y, z, fit = BALL_FIT) {
    rs = (BALL_D + fit + HOLE_COMP) / 2;
    inn = sqrt(pow(rs, 2) - pow(MOUTH_D / 2, 2));
    translate([x0, y, z]) {
        translate([inn, 0, 0]) sphere(r = rs, $fn = 64);
        translate([-0.01, 0, 0]) rotate([0, 90, 0]) cylinder(d = MOUTH_D, h = inn);
        translate([-0.01, 0, 0]) rotate([0, 90, 0]) cylinder(d1 = MOUTH_D + 0.8, d2 = MOUTH_D, h = 0.4);   // elephant foot
        translate([inn, 0, 0]) rotate([0, 90, 0]) cylinder(d = MOUTH_D + 0.2, h = w);                      // bore to the outside
        translate([-1, 0, -SOCKET_SLOT / 2]) cube([w + 2, SOCKET_R + 3, SOCKET_SLOT]);
    }
}

// Round-topped bar standing on the bed, running from y = 0 towards -y (prints without support).
module tunnel(w, h, len) rotate([90, 0, 0]) linear_extrude(len) {
    translate([-w / 2, 0]) square([w, h - w / 2]);
    translate([0, h - w / 2]) circle(d = w);
}

// Swing something about the nose hinge. 0 = jet, 180 = folded onto the chest (robot).
module about_hinge(a) translate([0, HINGE_Y, HINGE_Z]) rotate([a, 0, 0]) translate([0, -HINGE_Y, -HINGE_Z]) children();

// ---------- Axle --------------------------------------------------
// mid = width of the body it passes through, grip = limb thickness per side.
// Modelled lying on its flat, along x, centred.
module rod(mid, grip) {
    half = mid / 2 + grip + 2 * PLAY;          // inboard face of the lip
    translate([0, 0, ROD_FLAT / 2]) difference() {
        intersection() {
            union() {
                rotate([0, 90, 0]) cylinder(d = ROD_D, h = 2 * half, center = true);
                for (s = [-1, 1]) scale([s, 1, 1]) translate([half, 0, 0]) rotate([0, 90, 0])
                    cylinder(r1 = ROD_D / 2 + LIP, r2 = ROD_D / 2 - 0.5, h = LIP_LEN);
            }
            cube([2 * (half + LIP_LEN), ROD_D + 4, ROD_FLAT], center = true);
        }
        for (s = [-1, 1]) scale([s, 1, 1]) {
            translate([half - SLIT_LEN, -SLIT_W / 2, -ROD_FLAT]) cube([SLIT_LEN + LIP_LEN + 1, SLIT_W, 2 * ROD_FLAT]);
            translate([half - SLIT_LEN, 0, 0]) cylinder(d = SLIT_W, h = 2 * ROD_FLAT, center = true, $fn = 24);
        }
    }
}
// Elbow / knee rivet: countersunk head, snap lip at the other end. Lying on its flat, along +x.
module rivet(grip = LEG_W) translate([0, 0, ROD_FLAT / 2]) difference() {
    union() {
        snap_end(grip + PLAY);
        intersection() {
            rotate([0, 90, 0]) cylinder(d1 = ROD_D + 2 * CSK, d2 = ROD_D, h = CSK);
            cube([4 * CSK, 4 * ROD_D, ROD_FLAT], center = true);
        }
    }
    snap_slit(grip + PLAY, grip - 1.5);
}
module nose_rod()     rod(NECK_W, TAB_T);

// ---------- Canopy (on the nose; also used to cut its pocket in the chest) ----------
module canopy(grow = 0) {
    yc = NOSE_Y0 + NOSE_BODY - 3;
    hull() for (dz = [0, -6])
        translate([0, yc, HINGE_Z - 0.5 + dz])
            scale([CANOPY[0] + grow, CANOPY[1] + grow, CANOPY[2] + 0.5 + grow]) sphere(1, $fn = 48);
}

// ---------- Torso (with head, wings, collar and pelvis) -----------
module wing_2d() offset(r = 2) offset(delta = -2)
    polygon([[TORSO_W / 2 - 4, WING_ROOT[0]], [TORSO_W / 2 - 4, WING_ROOT[1]],
             [TORSO_W / 2 + WING_SPAN, WING_TIP[1]], [TORSO_W / 2 + WING_SPAN, WING_TIP[0]]]);

// Head: separate part, turns on a snap pin in the collar. Modelled in place, facing forward.
module head() {
    y0 = COLLAR_TOP + PLAY;
    top = HINGE_Y + HEAD_TOP;
    difference() {
        union() {
            intersection() {
                union() {
                    // skull with a tapered chin
                    translate([0, 0, HEAD_Z0]) linear_extrude(FACE_Z - HEAD_Z0)
                        polygon([[-HEAD_W / 2 + 2.5, y0], [HEAD_W / 2 - 2.5, y0], [HEAD_W / 2, y0 + 4],
                                 [HEAD_W / 2, top - 2], [-HEAD_W / 2, top - 2], [-HEAD_W / 2, y0 + 4]]);
                    // brow + centre crest + cheek guards, 1 mm proud of the face
                    translate([-HEAD_W / 2, top - 5.2, HEAD_Z0]) cube([HEAD_W, 3.2, HEAD_Z1 - HEAD_Z0]);
                    translate([-1.6, top - 5.2, HEAD_Z0]) cube([3.2, 5.2, HEAD_Z1 - HEAD_Z0]);
                    for (s = [-1, 1]) translate([s * (HEAD_W / 2 - 1) - 1, y0 + 4, HEAD_Z0]) cube([2, 4, HEAD_Z1 - HEAD_Z0]);
                    // ears / antennas
                    for (s = [-1, 1]) scale([s, 1, 1]) translate([HEAD_W / 2 - 0.01, y0 + 3.5, HEAD_Z0]) {
                        cube([EAR_T, top - y0 - 3.5, 5]);
                        translate([0, 1, 0]) cube([EAR_T, 5.5, 8]);
                    }
                }
                // nothing may stick out of the circle the nose's belly wall sweeps
                translate([0, HINGE_Y, HINGE_Z]) rotate([0, 90, 0]) cylinder(r = HEAD_SWEEP_R, h = 60, center = true, $fn = 120);
            }
            translate([0, y0, NECK_Z]) rotate([0, 0, -90]) snap_end(NECK_LEN + PLAY, root = 2);
        }
        translate([0, y0, NECK_Z]) rotate([0, 0, -90]) snap_slit(NECK_LEN + PLAY, NECK_LEN + LIP_LEN + 4);
        // eyes (visor split by a nose guard) and mouth grille
        for (s = [-1, 1]) translate([s * 3.4 - 2.2, top - 8.4, FACE_Z - 1.2]) cube([4.4, 2.6, 3]);
        for (i = [-1, 0, 1]) translate([i * 2.2 - 0.5, y0 + 1.2, FACE_Z - 0.8]) cube([1, 3.6, 3]);
    }
}

module torso() {
    difference() {
        union() {
            translate([-TORSO_W / 2, 0, 0]) rounded_box([TORSO_W, TORSO_H, TORSO_D], r = 2);
            // wings: flat on the bed, top edge chamfered
            for (s = [-1, 1]) scale([s, 1, 1]) hull() {
                linear_extrude(WING_T / 2) wing_2d();
                linear_extrude(WING_T) offset(delta = -WING_T / 2) wing_2d();
            }
            for (s = [-1, 1]) scale([s, 1, 1]) {
                // engine pod on top of the wing, tapered exhaust
                translate([ENGINE_X, ENGINE_Y, 0]) tunnel(ENGINE[0], ENGINE[1], ENGINE[2]);
                hull() {
                    translate([ENGINE_X, ENGINE_Y - ENGINE[2] + 0.01, 0]) tunnel(ENGINE[0], ENGINE[1], 0.02);
                    translate([ENGINE_X, ENGINE_Y - ENGINE[2] - 5, 0]) tunnel(ENGINE[0] - 3, ENGINE[1] - 2.5, 0.02);
                }
                // wingtip missile, blunt nose
                translate([TORSO_W / 2 + WING_SPAN - 0.5, 10, 0]) {
                    tunnel(MISSILE[0], MISSILE[1], MISSILE[2]);
                    hull() { tunnel(MISSILE[0], MISSILE[1], 0.02); translate([0, 4, 0]) tunnel(MISSILE[0] - 2, MISSILE[1] - 2, 0.02); }
                    translate([0, -MISSILE[2] + 5, 0]) tunnel(MISSILE[0] + 2.4, 2.4, 4);   // tail fins
                }
            }
            // collar block + hinge barrel
            translate([-NECK_W / 2, TORSO_H - 1, 0]) cube([NECK_W, HINGE_Y + RING_R - TORSO_H + 1, HINGE_Z]);
            translate([0, HINGE_Y, HINGE_Z]) rotate([0, 90, 0]) cylinder(r = RING_R, h = NECK_W, center = true);
            // pelvis
            translate([-PELVIS_W / 2, 0, 0]) yz_extrude(PELVIS_W)
                translate([HIP_Y - 8, HIP_Z - 8]) round2d(3) square([9 - HIP_Y, 16]);
        }
        bar_seat(TORSO_W, SH_Y, SH_Z);
        bar_seat(PELVIS_W, HIP_Y, HIP_Z);
        rod_seat(NECK_W, HINGE_Y, HINGE_Z);
        // neck: round hole for the head's pin, and a pocket (open to the back) where its lip snaps in
        translate([0, COLLAR_TOP + 0.01, NECK_Z]) rotate([90, 0, 0]) hole(ROD_D + JOINT_FIT, NECK_LEN + 1);
        translate([-ROD_D / 2 - LIP - 1.2, COLLAR_TOP - NECK_LEN - LIP_LEN - 1.2, -0.01])
            cube([ROD_D + 2 * LIP + 2.4, LIP_LEN + 1.2, NECK_Z + ROD_D / 2 + 0.6]);
        for (s = [-1, 1]) scale([s, 1, 1]) {
            // engine intake and exhaust
            translate([ENGINE_X, ENGINE_Y + 0.01, ENGINE[1] - ENGINE[0] / 2]) rotate([90, 0, 0]) cylinder(d1 = ENGINE[0] - 3, d2 = 3, h = 5);
            translate([ENGINE_X, ENGINE_Y - ENGINE[2] - 5.01, ENGINE[1] - ENGINE[0] / 2 - 1.2]) rotate([-90, 0, 0]) cylinder(d1 = 5, d2 = 3, h = 3);
            // band around the pod
            translate([ENGINE_X - ENGINE[0] / 2 - 1, ENGINE_Y - 9, ENGINE[1] - 0.6]) cube([ENGINE[0] + 2, 1, 2]);
        }
        // vents on the lower chest
        for (s = [-1, 1], i = [0 : 2]) translate([s * 13.5 - 3, 4 + i * 3, TORSO_D - 0.8]) cube([6, 1.2, 2]);
        // pocket that swallows the canopy when the nose lies on the chest
        for (a = [150 : 5 : 180]) about_hinge(a) canopy(grow = 0.6);
        // panel lines on the wings
        for (s = [-1, 1]) scale([s, 1, 1]) translate([TORSO_W / 2 + 12, -20, WING_T - 0.6]) cube([1, 60, 1]);
    }
}

// ---------- Nose cone (jet position) ------------------------------
module nose() {
    inner = NECK_W + 2 * PLAY;
    r = 5;   // top edge rounding
    difference() {
        union() {
            hull() {
                // straight section, rounded top edges
                for (s = [-1, 1]) translate([s * (NOSE_W / 2 - r), NOSE_Y0, HINGE_Z - r])
                    rotate([-90, 0, 0]) cylinder(r = r, h = NOSE_BODY);
                translate([-NOSE_W / 2, NOSE_Y0, 0]) cube([NOSE_W, NOSE_BODY, 1]);
                // blunt tip
                translate([0, NOSE_Y0 + NOSE_LEN - TIP_R, 0]) cylinder(r1 = TIP_R, r2 = TIP_R - 1.2, h = 7);
            }
            // hinge tabs
            for (s = [-1, 1]) scale([s, 1, 1]) translate([inner / 2, 0, 0]) {
                translate([0, HINGE_Y, HINGE_Z]) rotate([0, 90, 0]) cylinder(r = RING_R, h = TAB_T);
                // web below the hinge plane only, so the folded nose lies flat on the chest
                hull() {
                    translate([0, HINGE_Y - RING_R, HINGE_Z - RING_R]) rotate([0, 90, 0]) rotate([0, 0, 90])
                        linear_extrude(TAB_T) intersection() {
                            translate([RING_R, RING_R]) circle(r = RING_R);
                            square([2 * RING_R, RING_R]);
                        }
                    translate([0, NOSE_Y0, 0]) cube([TAB_T, 8, HINGE_Z]);
                }
            }
            canopy();
        }
        // head cavity (open to the rear)
        translate([-inner / 2, NOSE_Y0 - 1, NOSE_WALL]) cube([inner, HEAD_TOP - RING_R + 1, HINGE_Z - 2 * NOSE_WALL]);
        // notch in the belly wall behind the head
        translate([-inner / 2, NOSE_Y0 - 1, -1]) cube([inner, HINGE_Y + BELLY_Y0 - NOSE_Y0 + 1, NOSE_WALL + 2]);
        for (s = [-1, 1]) scale([s, 1, 1]) limb_hole(inner / 2, TAB_T, HINGE_Y, HINGE_Z);
        // canopy frame line
        translate([-CANOPY[0] - 1, NOSE_Y0 + NOSE_BODY - 3.5, HINGE_Z + 1]) cube([2 * CANOPY[0] + 2, 1, 6]);
    }
}

// ---------- Arms (right side; mirror for the left) -----------------
// Lap joints: the upper part keeps the inner half, the lower part the outer half.
function half_w(w) = (w - HALF_GAP) / 2;
ARM_X0 = TORSO_W / 2 + ARM_GAP;
LEG_X0 = PELVIS_W / 2 + LEG_GAP;
ARM_R  = ARM_D / 2;
LEG_R  = LEG_D / 2;

module upper_arm() {
    step = ELBOW_Y + ARM_R + PLAY;
    difference() {
        union() {
            translate([ARM_X0, 0, 0]) yz_extrude(ARM_W) hull() {
                translate([SH_Y, SH_Z]) circle(r = SOCKET_R);
                translate([step, SH_Z - ARM_R]) square([1, ARM_D]);
            }
            // shoulder armour
            translate([ARM_X0 + ARM_W - 0.01, 0, 0]) yz_extrude(PAD) hull() {
                translate([SH_Y, SH_Z]) circle(r = SOCKET_R);
                translate([SH_Y - 9, SH_Z - ARM_R + 1.5]) square([1, ARM_D - 3]);
            }
            // tongue (inner half): elbow bends forward only
            translate([ARM_X0, 0, 0]) yz_extrude(half_w(ARM_W)) {
                lap_end(ELBOW_Y, SH_Z, ARM_R, -1, -1);
                translate([ELBOW_Y, SH_Z - ARM_R]) square([step - ELBOW_Y + 0.5, ARM_D]);
            }
        }
        socket_cut(ARM_X0, ARM_W + PAD, SH_Y, SH_Z);
        limb_hole(ARM_X0, ARM_W, ELBOW_Y, SH_Z);
        csk_hole(ARM_X0, ELBOW_Y, SH_Z);
        // armour lines
        for (i = [0, 1]) translate([ARM_X0 + ARM_W + PAD - 0.6, SH_Y - 10.5 + i * 2.2, SH_Z - 3]) cube([1, 1, 6]);
    }
}

module forearm() {
    end = SH_Y - ARM_LEN;
    step = ELBOW_Y - ARM_R - PLAY;
    xo = ARM_X0 + half_w(ARM_W) + HALF_GAP;
    difference() {
        union() {
            translate([ARM_X0, 0, 0]) yz_extrude(ARM_W) {
                translate([end + 2, SH_Z - ARM_R]) square([step - end - 2, ARM_D]);
                translate([end, SH_Z - ARM_R - 0.4]) round2d(2) square(FIST);
            }
            // blaster: along the front of the forearm, muzzle past the fist
            translate([xo, 0, 0]) yz_extrude(half_w(ARM_W)) {
                top = SH_Z - ARM_R - 0.4 + FIST[1];
                translate([end - 5, top - 0.01]) square([BLASTER[1], BLASTER[0]]);
                translate([end + 6, top + BLASTER[0] - 0.01]) square([4, 1.5]);    // sight
            }
            translate([xo, 0, 0]) yz_extrude(half_w(ARM_W)) {
                lap_end(ELBOW_Y, SH_Z, ARM_R, 1, -1);
                translate([step - 0.5, SH_Z - ARM_R]) square([ELBOW_Y - step + 0.5, ARM_D]);
            }
        }
        limb_hole(ARM_X0, ARM_W, ELBOW_Y, SH_Z);
        // muzzle
        translate([xo + half_w(ARM_W) / 2, end - 5.01, SH_Z - ARM_R - 0.4 + FIST[1] + BLASTER[0] / 2]) rotate([-90, 0, 0]) cylinder(d = 2.4, h = 5, $fn = 20);
        // wrist line + finger lines
        translate([ARM_X0 - 1, end + FIST[0] + 1.5, SH_Z + ARM_R - 0.8]) cube([ARM_W + 2, 1, 2]);
        for (i = [1 : 3]) translate([ARM_X0 + i * ARM_W / 4 - 0.4, end - 1, SH_Z + 2]) cube([0.8, 1.8, FIST[1]]);
    }
}

// ---------- Legs (right side; mirror for the left) ------------------
module thigh() {
    step = KNEE_Y + LEG_R + PLAY;
    difference() {
        union() {
            translate([LEG_X0, 0, 0]) yz_extrude(LEG_W) hull() {
                translate([HIP_Y, HIP_Z]) circle(r = LEG_R);
                translate([step, HIP_Z - LEG_R]) square([1, LEG_D]);
            }
            // tongue (inner half): knee bends backward only, and locks straight so the robot can stand
            translate([LEG_X0, 0, 0]) yz_extrude(half_w(LEG_W)) {
                lap_end(KNEE_Y, HIP_Z, LEG_R, -1, 1);
                translate([KNEE_Y, HIP_Z - LEG_R]) square([step - KNEE_Y + 0.5, LEG_D]);
            }
        }
        socket_cut(LEG_X0, LEG_W, HIP_Y, HIP_Z);
        limb_hole(LEG_X0, LEG_W, KNEE_Y, HIP_Z);
        csk_hole(LEG_X0, KNEE_Y, HIP_Z);
        for (i = [0, 1]) translate([LEG_X0 - 1, HIP_Y - 9 - i * 2.4, HIP_Z + LEG_R - 0.8]) cube([LEG_W + 2, 1, 2]);
    }
}

module shin() {
    step = KNEE_Y - LEG_R - PLAY;
    xo = LEG_X0 + half_w(LEG_W) + HALF_GAP;
    difference() {
        union() {
            translate([LEG_X0, 0, 0]) yz_extrude(LEG_W) {
                translate([SOLE_Y, HIP_Z - LEG_R]) square([step - SOLE_Y, LEG_D]);
                // boot toe, sloped top
                polygon([[SOLE_Y, HIP_Z], [SOLE_Y, HIP_Z + LEG_R + TOE[0]], [SOLE_Y + 3, HIP_Z + LEG_R + TOE[0]],
                         [SOLE_Y + TOE[1] + 4, HIP_Z + LEG_R - 0.01], [SOLE_Y + TOE[1] + 4, HIP_Z]]);
            }
            translate([xo, 0, 0]) yz_extrude(half_w(LEG_W)) {
                lap_end(KNEE_Y, HIP_Z, LEG_R, 1, 1);
                translate([step - 0.5, HIP_Z - LEG_R]) square([KNEE_Y - step + 0.5, LEG_D]);
            }
            // tail fin (toe side) + ventral fin (heel side): thin plate on the outer face
            translate([LEG_X0 + LEG_W - FIN_T, 0, 0]) yz_extrude(FIN_T) round2d(2.5)
                polygon([[SOLE_Y, HEEL_Z], [SOLE_Y, FIN_TOP_Z], [SOLE_Y + 7, FIN_TOP_Z],
                         [SOLE_Y + 28, HIP_Z + LEG_R - 1], [SOLE_Y + 28, HIP_Z],
                         [SOLE_Y + 16, HIP_Z - LEG_R + 1], [SOLE_Y + 9, HEEL_Z]]);
        }
        limb_hole(LEG_X0, LEG_W, KNEE_Y, HIP_Z);
        // engine nozzle
        translate([LEG_X0 + (LEG_W - FIN_T) / 2 + 0.4, SOLE_Y - 0.01, HIP_Z]) rotate([-90, 0, 0])
            cylinder(d1 = NOZZLE_D, d2 = NOZZLE_D - 3, h = 4);
        // ankle line + toe line
        translate([LEG_X0 - 1, SOLE_Y + TOE[1] + 7, HIP_Z + LEG_R - 0.8]) cube([LEG_W - FIN_T + 1, 1, 2]);
        translate([LEG_X0 + (LEG_W - FIN_T) / 2 - 0.5, SOLE_Y - 1, HIP_Z + LEG_R + 2]) cube([1, 5, TOE[0]]);
    }
}

// ---------- Parts laid down for printing ---------------------------
// Right-hand part onto its inner face (x = xi) or outer face (x = xo); mirror the result for the left.
module on_inner(xi, left = false) scale([left ? -1 : 1, 1, 1]) translate([0, 0, -xi]) rotate([0, -90, 0]) children();
module on_outer(xo, left = false) scale([left ? -1 : 1, 1, 1]) translate([0, 0, xo]) rotate([0, 90, 0]) children();
module upper_arm_print(left = false) on_inner(ARM_X0, left) upper_arm();
module forearm_print(left = false)   on_outer(ARM_X0 + ARM_W, left) forearm();
module thigh_print(left = false)     on_inner(LEG_X0, left) thigh();
module shin_print(left = false)      on_outer(LEG_X0 + LEG_W, left) shin();
module head_print()                  translate([0, 0, -HEAD_Z0]) head();
