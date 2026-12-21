// Ring gauge for the rear-leg tube: the smallest ring that slides over the bare tube end = tube OD.
// Print in PLA (rigid). Each ring has a tab with its letter and real hole size engraved.
include <../../lib/common.scad>

// ---------- Measured (photo + tape measure only: unreliable) -------
tube_d_est_min = 18.5;  // GUESS - verify: tube-end photos read ~19, original cap bore ~19-20
tube_d_est_max = 19.5;  // GUESS - verify (19.05 = 3/4" tube is the likely nominal size)

// ---------- Design choices ----------------------------------------
d_min   = 18.0;   // first ring (below the lowest estimate)
step    = 0.25;
n       = 9;      // 18.0 .. 20.0
ring_w  = 3;      // ring wall
ring_h  = 4;      // ring height
tab_l   = 15;     // label tab length (outside the ring)
tab_w   = 9;
engrave = 0.6;
gap     = 3;      // spacing between rings on the bed
cols    = 3;
font    = "DejaVu Sans:style=Bold";
letters = "ABCDEFGHI";

module ring(d, tag) {
    od = d + 2*ring_w;
    difference() {
        union() {
            cylinder(d = od, h = ring_h);
            translate([0, -tab_w/2, 0]) cube([od/2 + tab_l, tab_w, ring_h]);
        }
        translate([0, 0, -1]) hole(d, ring_h + 2);
        translate([od/2 + tab_l/2, 0, ring_h - engrave])
            linear_extrude(engrave + 0.01) {
                translate([0, 0.4]) text(tag, size = 3.6, font = font, halign = "center", valign = "bottom");
                translate([0, -0.4]) text(str(d), size = 3, font = font, halign = "center", valign = "top");
            }
    }
}

pitch_x = d_min + (n-1)*step + 2*ring_w + tab_l + gap;
pitch_y = d_min + (n-1)*step + 2*ring_w + gap;
for (i = [0 : n-1])
    translate([(i % cols) * pitch_x, -floor(i / cols) * pitch_y, 0])
        ring(d_min + i*step, letters[i]);
