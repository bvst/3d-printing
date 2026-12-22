// End cap for the rear-leg tube of the JYSK VOEL folding chair. TPU, grips by stretch.
// The floor face is slanted like the original (the leg meets the floor at an angle).
// Modelled lying on that slanted face, which is also the print orientation: no supports.
include <../../lib/common.scad>

module cap(tube_d,            // tube outer diameter
           floor_a   = 20,    // angle between floor face and a square cut (= leg tilt from vertical)
           squeeze   = 0.6,   // bore is this much SMALLER than the tube (TPU stretches)
           depth     = 25,    // how far the tube goes in
           wall      = 2.4,
           pad       = 3,     // TPU between tube end and floor at the thinnest point
           rib_n     = 3,     // internal grip ribs; the last one sits just inside the mouth to hold the lip closed
           rib_h     = 0.4,   // rib height into the bore
           rib_w     = 1.6,
           lead_in   = 0.8) { // entry chamfer so the cap starts on the tube (v1 had 1.2: lip flared)
    bore  = tube_d - squeeze;
    od    = tube_d + 2*wall;
    extra = od * tan(floor_a);          // pad growth across the diameter
    // tube end sits at z = 0 before the final rotate
    rotate([0, -floor_a, 0]) translate([od/2, 0, pad])
    difference() {
        translate([0, 0, -pad - extra]) cylinder(d = od, h = pad + extra + depth);
        // slanted floor face: pad thick at x = -od/2, pad + extra at x = +od/2
        translate([-od/2, 0, -pad]) rotate([0, floor_a, 0])
            translate([-od, -od, -2*od]) cube([3*od, 2*od, 2*od]);
        // bore, with ribs left standing (45 deg flanks)
        difference() {
            cylinder(d = bore, h = depth + 1);
            for (i = [1 : rib_n])
                translate([0, 0, i * (depth - lead_in - rib_w/2 - rib_h) / rib_n]) rotate_extrude()
                    translate([bore/2, 0]) polygon([[0.01, -rib_w/2 - rib_h], [-rib_h, -rib_w/2],
                                                    [-rib_h, rib_w/2], [0.01, rib_w/2 + rib_h]]);
        }
        translate([0, 0, depth - lead_in])
            cylinder(d1 = bore, d2 = bore + 2*lead_in, h = lead_in + 0.01);
    }
}
