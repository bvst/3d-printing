// Final pins (PETG), two on one plate; the only difference is the length of the round shaft.
//   N = shaft length of G (matches the proportions of the original in ref_broken_pin.jpg)
//   O = shaft length of M (the length that has been in the machine)
// Values from the fit tests at the fridge, Dec 2026:
//   flange  : G (57 %) fits the spring bore, H is too big; it must be round to push the spring
//   shaft   : F/M (50 %) fits the round part and the block
//   D end   : M (-0.4 mm) fits the block, 2.6 mm cross hole fits the roll pin
include <_pin.scad>

gap = 8;   // room for brim and supports

module final(tag, len_s) pin(s = 0.50, tag = tag, hole_abs = 2.6, d_shrink = 0.4,
                             flange_s = 0.57, len_s = len_s, round_flange = true);
final("N", 0.57);
translate([0, flange_d * 0.57 + gap, 0]) final("O", 0.50);
