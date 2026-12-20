// PLA, colour 1: torso (with wings, engines, missiles) and shins/feet. No supports.
include <_parts.scad>
torso();
for (l = [false, true]) translate([l ? -12 : 12, -2, 0]) shin_print(l);
