// Fit-test set: the same pin at 5 sizes, letter engraved on the flange head.
// The photo scale is the big unknown, so every measured value is scaled together.
//   A = 85 %  B = 92 %  C = 100 % (estimate)  D = 108 %  E = 116 %
include <_pin.scad>

variants = [["A", 0.85], ["B", 0.92], ["C", 1.00], ["D", 1.08], ["E", 1.16]];
gap      = 4;   // between pins on the plate

// pins lie side by side along Y, spaced by their flange diameters
function ypos(i) = i == 0 ? 0
    : ypos(i - 1) + flange_d * (variants[i-1][1] + variants[i][1]) / 2 + gap;

for (i = [0 : len(variants) - 1])
    translate([0, ypos(i), 0]) pin(s = variants[i][1], tag = variants[i][0]);
