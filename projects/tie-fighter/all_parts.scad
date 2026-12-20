// Everything on one plate (one colour): wings in front, body halves + stand behind.
include <_tie.scad>
gap = 8;
for (s = [-1, 1]) translate([s * (wing_w + gap)/2, 0, 0]) wing();
row_y = wing_h/2 + gap + base_d/2;
translate([-(base_d/2 + gap), row_y, 0]) stand();
translate([ball_r + gap, row_y, 0]) body_half(false);
translate([3*ball_r + 2*gap, row_y, 0]) body_half(true);
