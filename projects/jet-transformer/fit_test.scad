// Fit test for the joints (PLA, like the body): a bar with three holes, 0.05 / 0.00 / -0.05 fit (round 2: 0.10 was best in round 1, but a little slack),
// marked with 1 / 2 / 3 notches. Try a real PETG axle and a rivet from plate_petg in them.
// Pick the hole that snaps on and turns stiffly but smoothly, then set JOINT_FIT in _parts.scad.
include <_parts.scad>
FITS = [0.05, 0.00, -0.05];
T = SHIN_W;  // same thickness as an assembled knee, so the rivet clicks through
difference() {
    rounded_box([3 * 16, 16, T], r = 3);
    for (i = [0 : 2]) translate([8 + i * 16, 8, 0]) {
        translate([0, 0, -0.01]) hole(ROD_D + FITS[i], T + 0.02);
        translate([0, 0, T - 0.59]) cylinder(d1 = ROD_D + FITS[i] + HOLE_COMP, d2 = ROD_D + FITS[i] + HOLE_COMP + 1.2, h = 0.6);
        // countersink for the rivet head, on the bed side as on the real parts
        translate([0, 0, -0.01]) cylinder(d1 = ROD_D + 2 * CSK + 0.8, d2 = ROD_D + 0.5, h = CSK + 0.15);
        for (n = [0 : i]) translate([-3 + n * 2.5, -8.5, T - 1]) cube([1, 2, 2]);
    }
}
