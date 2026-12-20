// PLA, colour 2: nose cone, head, forearms, thighs. No supports.
include <_parts.scad>
translate([0, -77, 0]) nose();          // belly down
translate([32, -50, 0]) head_print();   // on the back of the head, face up
for (l = [false, true]) translate([l ? -50 : -45, 0, 0]) forearm_print(l);
for (l = [false, true]) translate([70, 20, 0]) thigh_print(l);
