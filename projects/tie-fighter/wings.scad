// Both wings, inner face on the bed (ribs up).
include <_tie.scad>
gap = 8;
for (s = [-1, 1]) translate([s * (wing_w + gap)/2, 0, 0]) wing();
