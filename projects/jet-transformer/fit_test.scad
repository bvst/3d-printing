// Fit test for the joints: one short axle + a bar with three limb holes (0.10 / 0.20 / 0.30 fit,
// marked with 1 / 2 / 3 notches). Pick the hole that snaps on and turns stiffly but smoothly,
// then set JOINT_FIT in _parts.scad to that value.
include <_parts.scad>
FITS = [0.10, 0.20, 0.30];
T = 12;   // same thickness as an arm
difference() {
    rounded_box([3 * 16, 16, T], r = 3);
    for (i = [0 : 2]) translate([8 + i * 16, 8, 0]) {
        translate([0, 0, -0.01]) hole(ROD_D + FITS[i], T + 0.02);
        for (e = [0, 1]) translate([0, 0, e * T]) mirror([0, 0, e]) translate([0, 0, -0.01])
            cylinder(d1 = ROD_D + FITS[i] + HOLE_COMP + 1.2, d2 = ROD_D + FITS[i] + HOLE_COMP, h = 0.6);
        for (n = [0 : i]) translate([-3 + n * 2.5, -8.5, T - 1]) cube([1, 2, 2]);
    }
}
translate([24, -8, 0]) rod(6, T);
