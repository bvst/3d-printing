// Both cockpit-ball halves with pylons. Seam face on the bed, pylons pointing up.
include <_tie.scad>
gap = 8;
translate([-(ball_r + gap/2), 0, 0]) body_half(false);
translate([ (ball_r + gap/2), 0, 0]) body_half(true);
