// Dowel lying down, flat on the bed so it needs no support. Needs _dims.scad.
bed_flat = 0.4;
chamfer  = 0.8;
module dowel() translate([0, 0, DOWEL_D/2 - bed_flat]) difference() {
    rotate([0, 90, 0]) union() {
        cylinder(d1 = DOWEL_D - 2*chamfer, d2 = DOWEL_D, h = chamfer);
        translate([0, 0, chamfer]) cylinder(d = DOWEL_D, h = DOWEL_L - 2*chamfer);
        translate([0, 0, DOWEL_L - chamfer]) cylinder(d1 = DOWEL_D, d2 = DOWEL_D - 2*chamfer, h = chamfer);
    }
    translate([-1, -DOWEL_D, -DOWEL_D - DOWEL_D/2 + bed_flat]) cube([DOWEL_L + 2, 2*DOWEL_D, DOWEL_D]);
}
