// Print-in-place joint for bendy figures (dragon, snake, fish, lizard ...).
// Prints assembled, flat on the bed, no supports. Turns sideways, with a little up/down play.
//
//   include <../../lib/common.scad>
//   include <../../lib/flex_joint.scad>
//
// HOW IT WORKS
//   One piece has a KNOB on a neck, the next has a SOCKET around it. The joint axis is vertical (Z).
//   - The knob is narrower at the bed (JOINT_LIP) and at the top, both at 45 deg, so it can't drop out or lift
//     out, and nothing needs support.
//   - The full-width part of the knob reaches ABOVE the neck slot, so the socket's front wall holds it when pulled.
//   - The socket has a roof, which ties its two arms together.
//
// HOW TO USE IT (chain along X, front = +X)
//   difference() {
//       your_body();                                  // solid, flat bottom, at least joint_h(R) high at the socket
//       joint_front_cut(R_front);                     // round hollow so the neighbour can turn; axis at the origin
//       translate([-p, 0, 0]) joint_socket_cut(R_rear);
//   }
//   joint_knob(R_front);                              // knob at the origin, neck reaches back into your body
//   p = joint_pitch(R_front, R_rear) = distance to the next axis.
//   The body around the socket must be round: cylinder of radius joint_ro(R) on the axis, or slimmer decoration.
//   projects/articulated-dragon is a full example. Its check_joints.py tests a chain on the computer.
//
// TEST RESULTS: Prusa XL+ 2T, HF 0.4, 0.20 mm, Clas Ohlson PLA at 220 C, Satin
//   | Letter | gap per side | lip | bend | R   | Result                                              |
//   |--------|--------------|-----|------|-----|-----------------------------------------------------|
//   | A      | 0.30         | 2.0 | 20   | 5.4 | printed, owner did not comment on it                |
//   | B      | 0.40         | 2.0 | 20   | 5.4 | seems strong enough, but too little movement        |
//   | C      | 0.50         | 2.0 | 20   | 5.4 | great movement, but fell off after some use         |
//   | D E F  | 0.40/45/50   | 2.8 | 30   | 5.4 | NOT PRINTED YET (stronger lock, more bend)          |
//   A-C also had the knob's full width ending below the top of the neck slot: a weak lock. Don't go back to that.
//
// RULES OF THUMB
//   - R >= 5.4 (the smallest size tested). Smaller knobs have less ledge left.
//   - Not every joint needs the same movement: loose neck (0.50, 30 deg), stiffer body (0.40, 18 deg), tail in between.
//   - Other material, nozzle or brand: print a new ladder first (see fit_test_def.scad in the dragon project).
//   - No supports, no brim inside the joints. Let the bed cool, then work each joint loose gently.

JOINT_GAP  = 0.45;  // clearance per side. GUESS - verify: "E", chosen before the D/E/F ladder was printed
JOINT_LIP  = 2.8;   // ledge that keeps the knob from dropping out
JOINT_BEND = 30;    // degrees to each side
JOINT_WALL = 2.4;   // wall around the socket
JOINT_FACE = 1.2;   // clearance between neighbouring bodies
JOINT_CORE = 4;     // solid length between a piece's front face and its socket

function joint_ro(R)    = R + JOINT_GAP + JOINT_WALL;       // outer radius of a socket
function joint_h(R)     = 2.7 * R;                          // body height that leaves a proper roof
function joint_pitch(Rf, Rr) = joint_ro(Rf) + JOINT_FACE + JOINT_CORE + Rr + JOINT_GAP;
function joint_neck_w(R) = R * 0.8;
function joint_neck_h(R) = R + 0.5;
function joint_belt(R)   = R + 2.2;                         // top of the knob's full-width part: well above the neck

module joint_profile(R) polygon([
    [-(R - JOINT_LIP), 0], [R - JOINT_LIP, 0], [R, JOINT_LIP], [R, joint_belt(R)], [1.5, joint_belt(R) + R - 1.5],
    [-1.5, joint_belt(R) + R - 1.5], [-R, joint_belt(R)], [-R, JOINT_LIP]]);
module joint_spin() rotate_extrude() intersection() { children(); translate([0, -5]) square([50, 100]); }

module joint_knob(R) {
    joint_spin() joint_profile(R);
    len = joint_ro(R) + JOINT_FACE + JOINT_CORE / 2;
    translate([-len, -joint_neck_w(R) / 2, 0]) cube([len, joint_neck_w(R), joint_neck_h(R)]);
}

// gap and bend can differ per joint: e.g. a loose neck and a stiffer body.
module joint_socket_cut(R, gap = JOINT_GAP, bend = JOINT_BEND) {
    joint_spin() offset(delta = gap) joint_profile(R);
    translate([0, 0, -1]) cylinder(r = R - JOINT_LIP + gap + 0.5, h = 1.4);   // first layers squash outwards
    w = joint_neck_w(R) / 2 + gap;
    L = (joint_ro(R) + 1) / cos(bend) + 3;
    translate([0, 0, -1]) linear_extrude(joint_neck_h(R) + gap + 0.2 + 1)
        hull() for (a = [-bend, bend]) rotate(a) translate([-L, -w]) square([L, 2 * w]);
}

module joint_front_cut(R) translate([0, 0, -1]) cylinder(r = joint_ro(R) + JOINT_FACE, h = 80);
