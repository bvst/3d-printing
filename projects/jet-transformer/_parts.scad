// Jet transformer - shared dimensions and part modules (included by plate.scad etc.)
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

// ---------- Design choices: body ---------------------------------
TORSO_W = 40;  TORSO_H = 44;  TORSO_D = 20;
SH_Y    = TORSO_H - 8;  SH_Z = TORSO_D / 2;       // shoulder axis
HIP_Y   = -8;           HIP_Z = TORSO_D / 2;      // hip axis
PELVIS_W = 14;

NECK_W   = 22;                                     // collar block that carries the nose hinge
HINGE_Y  = TORSO_H + RING_R + 0.5;                 // nose hinge axis: just above the shoulders ...
HINGE_Z  = TORSO_D + PLAY;                         // ... and level with the chest, so the nose folds flat onto it

HEAD_W   = 20;
HEAD_TOP = 18;      // head top, measured from the hinge axis
HEAD_Z0  = 6;  HEAD_Z1 = 17;                       // head back / face

WING_T    = 3;
WING_SPAN = 66;     // per side, outside the torso
WING_ROOT = [3, 30];   // trailing / leading edge y at the root
WING_TIP  = [-12, 2];  // trailing / leading edge y at the tip

// ---------- Design choices: nose ---------------------------------
TAB_T     = 4;      // hinge tab thickness
NOSE_W    = NECK_W + 2 * PLAY + 2 * TAB_T;
NOSE_Y0   = HINGE_Y + RING_R + 0.5;                // rear face (jet mode)
NOSE_BODY = 18;     // straight section that hides the head
NOSE_LEN  = 52;
NOSE_WALL = 2.5;
TIP_R     = 4;      // blunt tip - child safe
CANOPY    = [6, 12, 4];   // half width, half length, height above the nose

// ---------- Design choices: limbs --------------------------------
ARM_W  = 12;  ARM_D = 12;  ARM_LEN = 42;  FIST = [13, 14];   // fist: length, depth
LEG_W  = TORSO_W / 2 - PELVIS_W / 2 - PLAY;
LEG_D  = 15;  SOLE_Y = -70;
FIN_T  = 4;   FIN_TOP_Z = 44;  HEEL_Z = -5;        // foot = tail fin (toe) + ventral fin (heel)
NOZZLE_D = 9;                                       // engine nozzle recess in the sole

// The limb radius that still clears the nose's belly wall when the nose swings: the head must stay inside it.
HEAD_SWEEP_R = norm([NOSE_Y0 - HINGE_Y + 0.2 + NOSE_WALL, HINGE_Z - NOSE_WALL]) - 0.5;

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

// Flatted axle seat through the body along x (centred on x = 0). Flat roof = clean bridge.
module rod_seat(w, y, z) {
    c = FIT_LOOSE + HOLE_COMP;
    translate([0, y, z]) rotate([0, 90, 0]) rotate([0, 0, 90]) linear_extrude(w + 0.02, center = true)
        intersection() {
            circle(d = ROD_D + c);
            square([ROD_D + 2, ROD_FLAT + c], center = true);
        }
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
module shoulder_rod() rod(TORSO_W, ARM_W);
module hip_rod()      rod(PELVIS_W, LEG_W);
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

module head() {
    y0 = HINGE_Y + RING_R - 0.01;
    difference() {
        union() {
            // helmet: clipped by the circle the nose's belly wall sweeps
            intersection() {
                translate([-HEAD_W / 2, y0, HEAD_Z0]) cube([HEAD_W, HINGE_Y + HEAD_TOP - y0, HEAD_Z1 - HEAD_Z0]);
                translate([0, HINGE_Y, HINGE_Z]) rotate([0, 90, 0]) cylinder(r = HEAD_SWEEP_R, h = HEAD_W + 2, center = true, $fn = 120);
            }
            // 45 deg neck wedge so the head prints without support
            translate([-HEAD_W / 2, 0, 0]) yz_extrude(HEAD_W)
                polygon([[y0, 0], [y0 + HEAD_Z0, HEAD_Z0], [y0 + HEAD_Z0, HEAD_Z0 + 1], [y0, HEAD_Z0 + 1]]);
        }
        // visor and mouth plate
        translate([-7, HINGE_Y + HEAD_TOP - 6.5, HEAD_Z1 - 1.2]) cube([14, 3.2, 2]);
        for (i = [-1, 0, 1]) translate([i * 3 - 0.5, y0 + 1.5, HEAD_Z1 - 0.8]) cube([1, 3.5, 2]);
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
            // collar block + hinge barrel
            translate([-NECK_W / 2, TORSO_H - 1, 0]) cube([NECK_W, HINGE_Y + RING_R - TORSO_H + 1, HINGE_Z]);
            translate([0, HINGE_Y, HINGE_Z]) rotate([0, 90, 0]) cylinder(r = RING_R, h = NECK_W, center = true);
            head();
            // pelvis
            translate([-PELVIS_W / 2, 0, 0]) yz_extrude(PELVIS_W) hull() {
                translate([HIP_Y, HIP_Z]) circle(r = LEG_D / 2);
                translate([-1, HIP_Z - LEG_D / 2]) square([2, LEG_D]);
            }
        }
        rod_seat(TORSO_W, SH_Y, SH_Z);
        rod_seat(PELVIS_W, HIP_Y, HIP_Z);
        rod_seat(NECK_W, HINGE_Y, HINGE_Z);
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
        translate([-inner / 2, NOSE_Y0 - 1, NOSE_WALL]) cube([inner, HEAD_TOP - RING_R + 0.5, HINGE_Z - 2 * NOSE_WALL]);
        // belly wall: 45 deg rear edge that follows the neck wedge
        translate([-inner / 2, 0, 0]) yz_extrude(inner)
            polygon([[NOSE_Y0 - 2, -1], [NOSE_Y0 - 0.8, -1], [NOSE_Y0 + 1.2 + NOSE_WALL, NOSE_WALL + 1], [NOSE_Y0 - 2, NOSE_WALL + 1]]);
        for (s = [-1, 1]) scale([s, 1, 1]) limb_hole(inner / 2, TAB_T, HINGE_Y, HINGE_Z);
        // canopy frame line
        translate([-CANOPY[0] - 1, NOSE_Y0 + NOSE_BODY - 3.5, HINGE_Z + 1]) cube([2 * CANOPY[0] + 2, 1, 6]);
    }
}

// ---------- Arm (same part left and right; modelled on the right side) ----------
module arm() {
    x0 = TORSO_W / 2 + PLAY;
    end = SH_Y - ARM_LEN;
    difference() {
        translate([x0, 0, 0]) yz_extrude(ARM_W) {
            hull() {
                translate([SH_Y, SH_Z]) circle(r = RING_R + 0.3);
                translate([end + 2, SH_Z - ARM_D / 2]) square([2, ARM_D]);
            }
            translate([end, SH_Z - ARM_D / 2 - 0.4]) round2d(2) square(FIST);
        }
        limb_hole(x0, ARM_W, SH_Y, SH_Z);
        // elbow line + finger lines
        translate([x0 - 1, end + FIST[0] + 6, SH_Z + ARM_D / 2 - 0.8]) cube([ARM_W + 2, 1, 2]);
        for (i = [1 : 3]) translate([x0 + i * ARM_W / 4 - 0.4, end - 1, SH_Z + 2]) cube([0.8, 1.8, FIST[1]]);
    }
}

// ---------- Leg (right side; mirror for the left) ------------------
module leg() {
    x0 = PELVIS_W / 2 + PLAY;
    difference() {
        union() {
            translate([x0, 0, 0]) yz_extrude(LEG_W) hull() {
                translate([HIP_Y, HIP_Z]) circle(r = LEG_D / 2);
                translate([SOLE_Y, HIP_Z - LEG_D / 2]) square([2, LEG_D]);
            }
            // foot: toe = tail fin, heel = ventral fin. Thin plate on the outer face.
            translate([x0 + LEG_W - FIN_T, 0, 0]) yz_extrude(FIN_T) round2d(2.5)
                polygon([[SOLE_Y, HEEL_Z], [SOLE_Y, FIN_TOP_Z], [SOLE_Y + 7, FIN_TOP_Z],
                         [SOLE_Y + 36, HIP_Z + LEG_D / 2 - 1], [SOLE_Y + 36, HIP_Z],
                         [SOLE_Y + 16, HIP_Z - LEG_D / 2 + 1], [SOLE_Y + 9, HEEL_Z]]);
        }
        limb_hole(x0, LEG_W, HIP_Y, HIP_Z);
        // engine nozzle
        translate([x0 + (LEG_W - FIN_T) / 2 + 0.4, SOLE_Y - 0.01, HIP_Z]) rotate([-90, 0, 0])
            cylinder(d1 = NOZZLE_D, d2 = NOZZLE_D - 3, h = 4);
        // knee line
        translate([x0 - 1, (HIP_Y + SOLE_Y) / 2 + 4, HIP_Z + LEG_D / 2 - 0.8]) cube([LEG_W - FIN_T + 1, 1, 2]);
    }
}

// ---------- Parts laid down for printing ---------------------------
module arm_print()        translate([0, 0, TORSO_W / 2 + PLAY + ARM_W]) rotate([0, 90, 0]) arm();              // lies on its outer face
module leg_print(left = false) translate([0, 0, TORSO_W / 2]) rotate([0, left ? -90 : 90, 0]) scale([left ? -1 : 1, 1, 1]) leg();   // fin on the bed
