// Measuring gauge for people without calipers: print it, then try the original pieces.
//   top edge  : 180 mm ruler           -> lengths (flange thickness, shaft length, D length, hole position)
//   hole row  : round holes 10-15 mm   -> shaft and flange: smallest hole the original shaft slides into
//   peg row   : pegs 3-6 mm            -> cross hole: largest peg that goes into the hole
//   slot comb : slots 7-12 mm          -> D end: narrowest slot the D end slides into flat-to-round
// Values are the real printed size (holes/slots get HOLE_COMP). Print in PLA, it is only a measuring tool.
include <../../lib/common.scad>

// ---------- Design choices ----------------------------------------
t        = 3;      // plate thickness
pitch    = 17;     // spacing of holes / pegs / slots
margin   = 6;
n        = 11;     // number of steps per row
hole_min = 10.0;   // shaft holes 10.0 .. 15.0
slot_min =  7.0;   // D slots     7.0 .. 12.0
peg_min  =  3.0;   // pegs        3.0 .. 6.0
n_peg    =  7;
step     =  0.5;
slot_depth = 8;
peg_h    =  7;
ruler_len = 180;
engrave  = 0.6;
font     = "DejaVu Sans:style=Bold";

W = 2*margin + n*pitch + 2;
H = 72;
function cx(i) = margin + pitch/2 + i*pitch;
function lbl(v) = str(v);

module label(s, size = 3.2) linear_extrude(engrave + 0.01)
    text(s, size = size, font = font, halign = "center", valign = "baseline");

difference() {
    rounded_box([W, H, t], r = 2);
    // shaft holes + labels
    for (i = [0 : n-1]) {
        translate([cx(i), 46, -1]) hole(hole_min + i*step, t + 2);
        translate([cx(i), 34, t - engrave]) label(lbl(hole_min + i*step));
    }
    // D slots in the bottom edge + labels
    for (i = [0 : n-1]) {
        w = slot_min + i*step + HOLE_COMP;
        translate([cx(i) - w/2, -1, -1]) cube([w, slot_depth + 1, t + 2]);
        translate([cx(i), slot_depth + 2, t - engrave]) label(lbl(slot_min + i*step), 2.8);
    }
    // peg labels
    for (i = [0 : n_peg-1])
        translate([cx(i) + 7, 18.5, t - engrave]) label(lbl(peg_min + i*step), 2.6);
    // row titles (right of the pegs)
    translate([cx(n_peg) + 30, 24, t - engrave]) label("PEG = HULL", 3);
    translate([cx(n_peg) + 30, 18, t - engrave]) label("HOLE = SKAFT", 3);
    // ruler along the top edge, 0 at x = margin
    for (mm = [0 : ruler_len]) {
        L = mm % 10 == 0 ? 6 : (mm % 5 == 0 ? 4 : 2.5);
        translate([margin + mm - 0.2, H - L, t - engrave]) cube([0.4, L + 1, engrave + 0.01]);
        if (mm % 10 == 0) translate([margin + mm, H - 11, t - engrave]) label(str(mm / 10), 3);
    }
}
// pegs for the cross hole
for (i = [0 : n_peg-1])
    translate([cx(i), 22, t - 0.01]) cylinder(d = peg_min + i*step, h = peg_h);
