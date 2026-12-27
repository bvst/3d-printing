include <../../lib/common.scad>
include <_dims.scad>
$fn = 128;
// ---------- Design choices --------------------------------------
base_h   = 8;
base_d   = 140;
edge     = 2;      // chamfer on the base
flare_d  = 34;     // post is thickest where it meets the base (highest bending load)
flare_h  = 16;
tip      = 1.5;    // chamfer on the post tip

r_eq     = GLOBE_D / 2;
r_pol    = r_eq * EARTH_B_M / EARTH_A_M;
centre   = (base_h + BASE_GAP + r_eq) / cos(AXIS_TILT);  // post root -> globe centre, along the axis
post_l   = centre - r_pol + POST_IN;                      // the globe rests on the bottom of its hole
base_x   = centre * sin(AXIS_TILT) * 0.85;                // base sits under the globe's centre of gravity

translate([base_x, 0, 0]) {
    cylinder(d = base_d, h = base_h - edge);
    translate([0, 0, base_h - edge]) cylinder(d1 = base_d, d2 = base_d - 2*edge, h = edge);
}
difference() {
    rotate([0, AXIS_TILT, 0]) {
        cylinder(d = POST_D, h = post_l - tip);
        translate([0, 0, post_l - tip]) cylinder(d1 = POST_D, d2 = POST_D - 2*tip, h = tip);
        cylinder(d1 = flare_d, d2 = POST_D, h = flare_h);
    }
    translate([-100, -100, -50]) cube([200, 200, 50]);
}
