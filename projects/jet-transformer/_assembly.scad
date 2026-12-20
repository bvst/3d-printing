// Preview only (not printed): the assembled toy.  Not built by build.sh (leading "_").
//   openscad -D 'MODE="robot"' ...   or   MODE="jet"
include <_parts.scad>
MODE = "robot";
nose_a = MODE == "jet" ? 0 : 180;
arm_a  = MODE == "jet" ? 0 : -25;    // negative = hands forward
leg_a  = 0;
STAND  = MODE == "jet" ? 0 : 90;   // robot stands up in the preview

module at_rod(mid, grip, y, z) translate([0, y, z - ROD_FLAT / 2]) rod(mid, grip);
module swing(y, z, a) translate([0, y, z]) rotate([a, 0, 0]) translate([0, -y, -z]) children();

rotate([STAND, 0, 0]) {
color("#d33") torso();
color("#eee") about_hinge(nose_a) nose();
color("#eee") for (s = [-1, 1]) scale([s, 1, 1]) swing(SH_Y, SH_Z, arm_a) arm();
color("#339") for (s = [-1, 1]) scale([s, 1, 1]) swing(HIP_Y, HIP_Z, leg_a) leg();
color("#444") { at_rod(TORSO_W, ARM_W, SH_Y, SH_Z); at_rod(PELVIS_W, LEG_W, HIP_Y, HIP_Z); at_rod(NECK_W, TAB_T, HINGE_Y, HINGE_Z); }
}
