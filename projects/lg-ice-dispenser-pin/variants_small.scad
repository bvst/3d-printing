// Fit-test set 2 (smaller): A-E looked too big. Letters continue F-J so they never mix up.
//   F = 50 %  G = 57 %  H = 64 %  I = 71 %  J = 78 %   (A = 85 % follows J)
include <_pin.scad>

variants = [["F", 0.50], ["G", 0.57], ["H", 0.64], ["I", 0.71], ["J", 0.78]];
gap      = 5;   // between pins on the plate (room for the brim)

// pins lie side by side along Y, spaced by their flange diameters
function ypos(i) = i == 0 ? 0
    : ypos(i - 1) + flange_d * (variants[i-1][1] + variants[i][1]) / 2 + gap;

for (i = [0 : len(variants) - 1])
    translate([0, ypos(i), 0]) pin(s = variants[i][1], tag = variants[i][0]);
