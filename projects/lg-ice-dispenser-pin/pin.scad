// LG GR-L207 side-by-side: white plastic pin on the ice dispenser motor housing
// (cube-ice solenoid / shutter linkage, service manual pos. 606A/614A).
// Shape: round flange - round shaft - D-flat end with cross hole.
// The D-flat passes through a keyed hole; the step from round to D is the stop.
// The original broke at that step.
include <../../lib/common.scad>

// ---------- Measured (estimated from photo, see README) ----------
// No calipers yet: scaled from a photo using a screw as reference (+-15-20 %).
// Measure with gauge.scad and replace these values before the final print.
flange_d     = 20.8;  // GUESS - verify (gauge: ruler)
flange_t     =  4.3;  // GUESS - verify (gauge: ruler)
shaft_d      = 12.3;  // GUESS - verify (gauge: hole row "SHAFT")
shaft_len    = 40.8;  // GUESS - verify: flange face -> start of D-flat
d_len        = 22.2;  // GUESS - verify: length of the D-flat end piece
d_width      =  9.5;  // GUESS - verify: flat face -> opposite round side (gauge: slot comb "D")
hole_d       =  4.6;  // GUESS - verify (gauge: peg row "HOLE")
hole_from_end=  7.3;  // GUESS - verify: tip of pin -> centre of cross hole

// ---------- Design choices ----------------------------------------
fit          = FIT_SNUG; // shaft and D end slide through holes in the mating parts
step_fillet  = 0.6;  // fillet at the round->D step (where the original cracked)
tip_chamfer  = 0.6;  // eases the D end into its keyed hole
bed_flat     = 0.4;  // flat along the bottom so it prints lying down without supports

// ---------- Derived -----------------------------------------------
r    = (shaft_d - fit) / 2;
fz   = d_width - fit - r;          // height of the D-flat above the axis
x_d  = flange_t + shaft_len;       // start of the D-flat
L    = x_d + d_len;                // total length
eps  = 0.01;

// Pin along +X, D-flat facing up (+Z) so the cross hole prints vertical (round).
module pin_body() {
    // flange
    rotate([0, 90, 0]) cylinder(d = flange_d, h = flange_t + eps);
    // round shaft
    translate([flange_t, 0, 0]) rotate([0, 90, 0]) cylinder(r = r, h = shaft_len + eps);
    // D end with chamfered tip
    intersection() {
        translate([x_d, 0, 0]) rotate([0, 90, 0]) union() {
            cylinder(r = r, h = d_len - tip_chamfer);
            translate([0, 0, d_len - tip_chamfer])
                cylinder(r1 = r, r2 = r - tip_chamfer, h = tip_chamfer);
        }
        translate([x_d - eps, -r - 1, -r - 1]) cube([d_len + 2*eps, 2*r + 2, fz + r + 1]);
    }
    // fillet in the corner between the step face and the flat
    w = 2 * sqrt(r*r - fz*fz);     // width of the flat
    intersection() {
        translate([x_d, 0, fz]) rotate([90, 0, 0]) linear_extrude(w + 2, center = true)
            difference() {
                square(step_fillet);
                translate([step_fillet, step_fillet]) circle(r = step_fillet, $fn = 32);
            }
        translate([x_d - eps, 0, 0]) rotate([0, 90, 0]) cylinder(r = r, h = step_fillet + 2*eps);
    }
}

module pin() {
    // sit on the bed: cut a thin flat at the bottom of the round shaft;
    // the flange is cut on the same plane (it still cannot pass a shaft-size hole)
    z_bed = -r + bed_flat;
    translate([0, 0, -z_bed]) difference() {
        pin_body();
        translate([-1, -flange_d, z_bed - flange_d]) cube([L + 2, 2*flange_d, flange_d]);
        translate([L - hole_from_end, 0, -r - 1]) hole(hole_d, 2*r + 2);
    }
}

pin();
