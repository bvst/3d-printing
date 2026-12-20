// Everything for one toy, laid out for one print. No supports.
include <_parts.scad>
torso();
translate([-50, -10, 0]) nose();                                 // belly down
for (i = [0, 1]) translate([30 + i * 18, 36, 0]) arm_print();
translate([ 12, -22, 0]) leg_print();
translate([-12, -22, 0]) leg_print(left = true);
translate([0, -100, 0]) shoulder_rod();
translate([0, -109, 0]) hip_rod();
translate([0, -118, 0]) nose_rod();
