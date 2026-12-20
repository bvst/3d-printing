// Fit-test set 3: F body (50 %) with a bigger cross hole for the roll pin, and a D end
// that is 0 / 0.2 / 0.4 mm thinner in case it still will not enter the block.
//   K = F, hole 2.8      L = F, hole 2.8, D end -0.2      M = F, hole 2.8, D end -0.4
include <_pin.scad>

base_s   = 0.50;   // F fitted the round part (dad, Dec 2026)
roll_pin = 2.8;    // test set as printed; splint_test showed 2.6 fits best
variants = [["K", 0.0], ["L", 0.2], ["M", 0.4]];
gap      = 5;

for (i = [0 : len(variants) - 1])
    translate([0, i * (flange_d * base_s + gap), 0])
        pin(s = base_s, tag = variants[i][0], hole_abs = roll_pin, d_shrink = variants[i][1]);
