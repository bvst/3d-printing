include <../../lib/common.scad>
include <_dims.scad>
include <_dowel.scad>
// Fit test, print before the halves: a block with one post hole and one dowel hole, plus a post stub and a dowel.
block = [40, 24, 12];
stub  = 25;
difference() {
    cube(block);
    translate([12, 12, 2]) cylinder(d = POST_D + POST_FIT, h = 20, $fn = 96);
    translate([31, 12, block[2] - DOWEL_L/2 - 0.5]) cylinder(d = DOWEL_D + DOWEL_FIT, h = 20, $fn = 48);
}
translate([12, 40, 0]) { cylinder(d = POST_D, h = stub - 1.5, $fn = 128);
    translate([0, 0, stub - 1.5]) cylinder(d1 = POST_D, d2 = POST_D - 3, h = 1.5, $fn = 128); }
translate([26, 40, 0]) dowel();
