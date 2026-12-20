// Preview only (not printed): the assembled toy.  Not built by build.sh (leading "_").
//   openscad -D 'MODE="robot"' ...   or   MODE="jet"
include <_parts.scad>
MODE = "robot";
JET = MODE == "jet";
nose_a  = JET ? 0 : 180;
arm_a   = JET ? 0 : [-20, -50];
side_a  = JET ? 0 : [12, 25];     // arms out to the side (ball joint)
splay_a = JET ? 0 : [6, 6];       // legs apart (ball joint)   // right, left shoulder (negative = forward)
elbow_a = JET ? 0 : [-25, -70];   // negative = hand forward
hip_a   = JET ? 0 : [0, 0];
knee_a  = JET ? 0 : [0, 0];       // positive = foot back
head_a  = JET ? 0 : 20;
STAND   = JET ? 0 : 90;           // robot stands up in the preview
C1 = "#d33"; C2 = "#eee"; C3 = "#339"; CB = "#222";

function pick(v, i) = is_list(v) ? v[i] : v;
module swing(y, z, a) translate([0, y, z]) rotate([a, 0, 0]) translate([0, -y, -z]) children();
module at_rod(mid, grip, y, z) translate([0, y, z - ROD_FLAT / 2]) rod(mid, grip);

rotate([STAND, 0, 0]) {
    color(C1) torso();
    color(C3) translate([0, 0, NECK_Z]) rotate([0, head_a, 0]) translate([0, 0, -NECK_Z]) head();
    color(C2) about_hinge(nose_a) nose();
    for (i = [0, 1]) scale([i ? -1 : 1, 1, 1]) {
        translate([ARM_X0 + BALL_IN, SH_Y, SH_Z]) rotate([pick(arm_a, i), 0, 0]) rotate([0, 0, pick(side_a, i)]) translate([-ARM_X0 - BALL_IN, -SH_Y, -SH_Z]) {
            color(CB) upper_arm();
            swing(ELBOW_Y, SH_Z, pick(elbow_a, i)) color(C2) forearm();
            color(CB) translate([ARM_X0, ELBOW_Y, SH_Z - ROD_FLAT / 2]) rivet();
        }
        translate([LEG_X0 + BALL_IN, HIP_Y, HIP_Z]) rotate([pick(hip_a, i), 0, 0]) rotate([0, 0, pick(splay_a, i)]) translate([-LEG_X0 - BALL_IN, -HIP_Y, -HIP_Z]) {
            color(CB) thigh();
            swing(KNEE_Y, HIP_Z, pick(knee_a, i)) color(C3) shin();
            color(CB) translate([LEG_X0, KNEE_Y, HIP_Z - ROD_FLAT / 2]) rivet();
        }
    }
    color(CB) { translate([0, SH_Y, SH_Z - BAR_T / 2]) shoulder_bar(); translate([0, HIP_Y, HIP_Z - BAR_T / 2]) hip_bar(); at_rod(NECK_W, TAB_T, HINGE_Y, HINGE_Z); }
}
