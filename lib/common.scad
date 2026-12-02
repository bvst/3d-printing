// Shared helpers for all projects.  Usage:  include <../../lib/common.scad>
// All dimensions in millimetres.

// ---- Printer / fit tolerances (tune once with a test print, then leave) ----
// Calibrated 2026-12-02: Prusa XL+ 2T HF0.4, Generic PLA, projects/tolerance-test.
// Values are TOTAL extra size (hole = part + FIT), not per side.
NOZZLE       = 0.4;
LAYER        = 0.2;
FIT_PRESS    = 0.10;  // press fit: pushed in, hard to pull out (0.1 goes fully in with force and holds)
FIT_SNUG     = 0.25;  // snug slide fit, no wobble               (0.2 steady but tight, 0.3 slight play)
FIT_LOOSE    = 0.35;  // moves freely (hinges, lids)             (0.3 slight play, 0.4 clearly loose)
HOLE_COMP    = 0.30;  // printed holes come out small; add this to diameter (4 and 5 mm holes printed ~3.7/4.7: 4.0/5.0 drill won't pass, 3.5/4.5 pass with play)

$fn = 64;

// Hole that prints at its real diameter.
module hole(d, h, center=false) cylinder(d = d + HOLE_COMP, h = h, center = center);

// Box with rounded vertical edges (r) -- good default for brackets/cases.
module rounded_box(size, r = 2) {
    r = min(r, size[0]/2 - 0.01, size[1]/2 - 0.01);
    translate([r, r, 0]) linear_extrude(size[2])
        offset(r = r) square([size[0] - 2*r, size[1] - 2*r]);
}

// Metric screw clearance + head pocket. Points down -Z from z=0.
// head = "flat" (countersunk) or "cap" (socket head counterbore).
M_CLEAR = [[2, 2.4], [2.5, 2.9], [3, 3.4], [4, 4.5], [5, 5.5], [6, 6.6]];
function m_clear(m) = [for (p = M_CLEAR) if (p[0] == m) p[1]][0];

module screw_hole(m = 3, len = 20, head = "flat", head_depth = 3) {
    translate([0, 0, -len]) hole(m_clear(m), len + 0.01);
    if (head == "flat")
        translate([0, 0, -m * 0.6]) cylinder(d1 = m_clear(m), d2 = m * 2 + 0.4, h = m * 0.6 + 0.01);
    else
        translate([0, 0, -head_depth]) hole(m * 1.8 + 0.4, head_depth + 0.01);
}

// Hex nut trap (across flats). Default M3 nut = 5.5 mm AF.
module nut_trap(af = 5.5, h = 2.6) cylinder(d = (af + FIT_SNUG) / cos(30), h = h, $fn = 6);

// Pocket for a brass heat-set insert (common M3 short: 4.0 dia x 4.0).
module heatset_hole(d = 4.0, h = 4.5) cylinder(d = d, h = h);

// Fillet a 2D shape's corners: offset(r) offset(-r).
module round2d(r) offset(r = r) offset(delta = -r) children();
