// Both parts on one plate, print orientation (cap upside down).
include <_part.scad>
translate([0, 0, cap_h]) rotate([0, 180, 0]) cap();
translate([0, strip_d + 8, 0]) strip();
