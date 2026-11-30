// Replacement knob for a D-shaft (stove, radio, amp, fan...).
// Change the measured values below, run scripts/build.sh, print.
include <../../lib/common.scad>

// ---------- Measured (calipers) ----------
shaft_d     = 6.0;   // round part of the shaft
shaft_flat  = 4.5;   // from the flat face to the far side of the round
shaft_depth = 12;    // how far the shaft goes into the knob

// ---------- Design ----------
knob_d      = 30;
knob_h      = 18;
grip_ribs   = 24;
pointer     = true;

module d_shaft(fit = FIT_SNUG) {
    intersection() {
        cylinder(d = shaft_d + fit, h = shaft_depth + 0.01);
        translate([-(shaft_d + fit)/2, -(shaft_d + fit)/2, 0])
            cube([shaft_flat + fit, shaft_d + fit, shaft_depth + 0.01]);
    }
}

difference() {
    union() {
        cylinder(d = knob_d, h = knob_h);
        for (i = [0 : grip_ribs - 1])
            rotate(i * 360 / grip_ribs) translate([knob_d/2, 0, 0])
                cylinder(d = 1.6, h = knob_h, $fn = 12);
    }
    d_shaft();
    // Pointer groove on top
    if (pointer) translate([knob_d/2 - 9, -0.8, knob_h - 1]) cube([8, 1.6, 1.01]);
    // Chamfer at the bottom so the hole is easy to start on the shaft
    translate([0, 0, -0.01]) cylinder(d1 = shaft_d + 1.2, d2 = shaft_d, h = 0.8);
}
