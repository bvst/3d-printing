// Preview only (not printed): the assembled toy.  Not built by build.sh (leading "_").
//   openscad -D 'MODE="robot"' ...   or   MODE="jet"
include <_parts.scad>
MODE = "robot";
JET = MODE == "jet";
nose_a  = JET ? 0 : 180;
arm_a   = JET ? 0 : [-20, -50];   // right, left shoulder (negative = forward)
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
    color(C2) translate([0, 0, NECK_Z]) rotate([0, head_a, 0]) translate([0, 0, -NECK_Z]) head();
    color(C2) about_hinge(nose_a) nose();
    for (i = [0, 1]) scale([i ? -1 : 1, 1, 1]) {
        swing(SH_Y, SH_Z, pick(arm_a, i)) {
            color(C1) upper_arm();
            swing(ELBOW_Y, SH_Z, pick(elbow_a, i)) color(C2) forearm();
            color(CB) translate([ARM_X0, ELBOW_Y, SH_Z - ROD_FLAT / 2]) rivet();
        }
        swing(HIP_Y, HIP_Z, pick(hip_a, i)) {
            color(C2) thigh();
            swing(KNEE_Y, HIP_Z, pick(knee_a, i)) color(C3) shin();
            color(CB) translate([LEG_X0, KNEE_Y, HIP_Z - ROD_FLAT / 2]) rivet();
        }
    }
    color(CB) { at_rod(TORSO_W, ARM_W + PAD, SH_Y, SH_Z); at_rod(PELVIS_W, LEG_W, HIP_Y, HIP_Z); at_rod(NECK_W, TAB_T, HINGE_Y, HINGE_Z); }
}
