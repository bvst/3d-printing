// PLA, colour 1: torso (with wings), upper arms, shins/feet. No supports.
include <_parts.scad>
torso();
for (l = [false, true]) translate([l ? -45 : 45, 22, 0]) upper_arm_print(l);
for (l = [false, true]) translate([l ? -12 : 12, -2, 0]) shin_print(l);
