// Test piece: just the two faces, 46 x 46 mm, same thickness mapping as the full panel.
// Print it first (~40 min), hold it up to the LED tealight / a window, then tune make_heightmap.py.
include <_litho_dims.scad>

FILE = "heightmap_test.png";
N    = TEST_N;

translate([-(N - 1) * PIX_MM / 2, 0, 0])
    rotate([90, 0, 0]) scale([PIX_MM, PIX_MM, T_FRAME / 100]) surface(file = FILE);
