// PLA kickstand flap for the Pixel 10a TPU case. Printed flat, no supports.
// Clicks into the case from the outside: hinge pins go into the slots and snap past the narrow neck.
include <../../lib/common.scad>
include <_kickstand_dims.scad>

difference() {
    union() {
        // Flap: hinge edge fully rounded so it can swing in the window
        hull() {
            translate([ks_t/2, 0, ks_t/2]) rotate([90, 0, 0]) cylinder(d = ks_t, h = ks_w, center = true, $fn = 32);
            translate([ks_l - 4, -ks_w/2, 0]) cube([4, ks_w, ks_t]);
        }
        // Hinge pins
        translate([ks_t/2, 0, ks_t/2]) rotate([90, 0, 0])
            cylinder(d = ks_stub_d, h = ks_w + 2*(ks_gap + ks_stub_len), center = true, $fn = 32);
    }
    // Rounded free corners
    for (sy = [-1, 1]) translate([ks_l, sy*ks_w/2, -1])
        difference() { translate([-4, sy > 0 ? -4 : 0, 0]) cube([4.01, 4.01, ks_t + 2]);
                       translate([-4, sy > 0 ? -4 : 4, 0]) cylinder(r = 4, h = ks_t + 2); }
    // Light grip grooves on the outer face for the fingertip
    for (x = [ks_l - 9 : 2.4 : ks_l - 2]) translate([x, -ks_w/2 + 6, -0.01]) cube([1, ks_w - 12, 0.5]);
}
