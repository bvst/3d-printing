// A plate of caps: n_chairs chairs x 2 rear legs. Same part as cap.scad.
include <cap.scad>

// ---------- Design choices ----------------------------------------
n_chairs = 2;
cols     = 2;
pitch_x  = 48;   // cap footprint is ~40 x 24 mm
pitch_y  = 32;

for (i = [1 : 2*n_chairs - 1])
    translate([(i % cols) * pitch_x, floor(i / cols) * pitch_y, 0]) cap(tube_d, floor_a, squeeze = squeeze, depth = depth);
