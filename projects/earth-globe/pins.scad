include <../../lib/common.scad>
include <_dims.scad>
include <_dowel.scad>
// Three dowels + 1 spare
for (i = [0:3]) translate([0, i * (DOWEL_D + 6), 0]) dowel();
