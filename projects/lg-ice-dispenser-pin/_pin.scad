// Shared geometry for the LG ice dispenser pin (included by pin.scad and variants.scad).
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
shaft_d      = 12.3;  // GUESS - verify (gauge: hole row "SKAFT")
shaft_len    = 40.8;  // GUESS - verify: flange face -> start of D-flat
d_len        = 22.2;  // GUESS - verify: length of the D-flat end piece
d_width      =  9.5;  // GUESS - verify: flat face -> opposite round side (gauge: slot comb)
hole_d       =  4.6;  // GUESS - verify (gauge: peg row "HULL")
hole_from_end=  7.3;  // GUESS - verify: tip of pin -> centre of cross hole

// ---------- Design choices ----------------------------------------
// Frozen at the values the fit tests (F, K-M, splint_test) were printed with, Dec 2026.
// lib/common.scad was recalibrated afterwards (FIT_SNUG 0.25, HOLE_COMP 0.30); using those here
// would change the proven part. Only change these together with a new fit test.
fit           = 0.20;  // was FIT_SNUG: shaft and D end slide through holes in the mating parts
pin_hole_comp = 0.20;  // was HOLE_COMP: added to the cross-hole diameter
step_fillet  = 0.6;  // fillet at the round->D step (where the original cracked)
tip_chamfer  = 0.6;  // eases the D end into its keyed hole
bed_flat     = 0.4;  // flat along the bottom so it prints lying down without supports
tag_depth    = 0.8;  // engraved letter on the outer flange face
tag_font     = "DejaVu Sans:style=Bold";
eps          = 0.01;

// s scales every measured value (the photo scale is the big unknown); fit/fillets do not scale.
// Pin along +X, D-flat facing up (+Z) so the cross hole prints vertical (round).
// hole_abs > 0: absolute cross-hole diameter (e.g. measured roll pin), else hole_d * s.
// d_shrink: make only the D end this much thinner (it must pass through the keyed hole).
// flange_s / len_s > 0: separate scale for the flange / the round shaft's length.
// round_flange: full round flange (it must fill the spring bore). The shaft then hangs above
// the bed, so the part needs supports (see slicer.ini).
module pin(s = 1, tag = "", hole_abs = 0, d_shrink = 0, flange_s = 0, len_s = 0, round_flange = false) {
    fs = flange_s > 0 ? flange_s : s;
    fd = flange_d * fs;  ft = flange_t * fs;  sd = shaft_d * s;
    sl = shaft_len * (len_s > 0 ? len_s : s);
    dl = d_len * s;     dw = d_width * s;   hd = hole_abs > 0 ? hole_abs : hole_d * s;   he = hole_from_end * s;
    r  = (sd - fit) / 2;
    rd = r - d_shrink / 2;        // radius of the D end
    zc = -d_shrink / 2;           // D end sits low so its bottom stays on the bed
    fz = dw - fit - r - d_shrink; // height of the D-flat above the shaft axis
    xd = ft + sl;                 // start of the D-flat
    L  = xd + dl;
    zb = -r + bed_flat;           // flat under the shaft
    zf = round_flange ? -fd/2 + bed_flat : zb;  // flat under the flange = bed plane
    w  = 2 * sqrt(rd*rd - (fz-zc)*(fz-zc)); // width of the flat
    translate([0, 0, -zf]) difference() {
        union() {
            rotate([0, 90, 0]) cylinder(d = fd, h = ft + eps);
            translate([ft, 0, 0]) rotate([0, 90, 0]) cylinder(r = r, h = sl + eps);
            intersection() {
                translate([xd, 0, zc]) rotate([0, 90, 0]) union() {
                    cylinder(r = rd, h = dl - tip_chamfer);
                    translate([0, 0, dl - tip_chamfer])
                        cylinder(r1 = rd, r2 = rd - tip_chamfer, h = tip_chamfer);
                }
                translate([xd - eps, -r - 1, -r - 1]) cube([dl + 2*eps, 2*r + 2, fz + r + 1]);
            }
            intersection() {   // fillet between step face and flat
                translate([xd, 0, fz]) rotate([90, 0, 0]) linear_extrude(w + 2, center = true)
                    difference() {
                        square(step_fillet);
                        translate([step_fillet, step_fillet]) circle(r = step_fillet, $fn = 32);
                    }
                translate([xd - eps, 0, zc]) rotate([0, 90, 0]) cylinder(r = rd, h = step_fillet + 2*eps);
            }
        }
        // flat bottom under the flange and under the shaft (same plane unless round_flange)
        translate([-1, -fd, zf - fd]) cube([ft + 1, 2*fd, fd]);
        translate([ft, -fd, zb - fd]) cube([L + 1, 2*fd, fd]);
        // cross hole
        translate([L - he, 0, -r - 1]) cylinder(d = hd + pin_hole_comp, h = 2*r + 2);
        // letter on the outer flange face, readable when looking at the head
        if (tag != "")
            translate([tag_depth, 0, (fd/2 + zf) / 2]) rotate([90, 0, -90])
                linear_extrude(tag_depth + eps)
                    text(tag, size = (fd/2 - zf) * 0.45, font = tag_font,
                         halign = "center", valign = "center");
    }
}
