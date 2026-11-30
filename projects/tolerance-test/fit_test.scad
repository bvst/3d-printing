// Tolerance test for Prusa XL, 0.4 nozzle.
// Two parts on one plate:
//  - Bar with 5 square holes, each with a different clearance (0.1 .. 0.5 mm).
//  - Matching peg (exactly 10.00 x 10.00) to try in each hole.
//  - Row of round holes 3/4/5/6/8 mm WITHOUT compensation, to measure how small holes print.
// After printing: see README.md in this folder for how to read the result.
include <../../lib/common.scad>

peg       = 10;                         // nominal peg size
gaps      = [0.1, 0.2, 0.3, 0.4, 0.5];  // clearance per side total (added to hole size)
round_d   = [3, 4, 5, 6, 8];            // round holes, printed at nominal size
pitch     = 16;
bar_h     = 6;
label_h   = 0.6;                        // embossed label depth

bar_len = len(gaps) * pitch + 4;

module label(t, size = 3.2)
    linear_extrude(label_h + 0.01)
        text(t, size = size, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");

// --- Square-hole bar ---
difference() {
    rounded_box([bar_len, 28, bar_h], r = 2);
    for (i = [0 : len(gaps) - 1]) {
        s = peg + gaps[i];
        translate([4 + pitch/2 - 2 + i * pitch - s/2, 6, -0.01]) cube([s, s, bar_h + 0.02]);
        translate([4 + pitch/2 - 2 + i * pitch, 23, bar_h - label_h])
            label(str(gaps[i]));
    }
}

// --- Round-hole bar (no HOLE_COMP on purpose) ---
translate([0, 34, 0]) difference() {
    rounded_box([bar_len, 22, bar_h], r = 2);
    for (i = [0 : len(round_d) - 1]) {
        translate([4 + pitch/2 - 2 + i * pitch, 8, -0.01]) cylinder(d = round_d[i], h = bar_h + 0.02);
        translate([4 + pitch/2 - 2 + i * pitch, 17.5, bar_h - label_h]) label(str(round_d[i]));
    }
}

// --- Peg (10.00 x 10.00) with a small handle, printed standing ---
translate([bar_len + 8, 6, 0]) {
    rounded_box([20, 20, 3], r = 2);                 // handle / base
    translate([5, 5, 0]) cube([peg, peg, 3 + 12]);   // the peg, 12 mm long
}
