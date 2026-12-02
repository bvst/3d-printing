// Paris lithophane panel - the photo. Print UPRIGHT in WHITE PLA (see README).
// Geometry comes from heightmap.png (made by make_heightmap.py from photo.jpg).
include <_litho_dims.scad>

// Design
FILE = "heightmap.png";
N    = PANEL_N;

// surface(): image in XY, relief up (+Z), flat at z=0, 0..100 units for black..white.
// Pixel value v -> thickness v/255 * T_FRAME, so z scale = T_FRAME / 100.
// rotate([90,0,0]) stands it up: image top -> +Z, flat side -> +Y, relief -> -Y.
module litho(file, n)
    translate([-(n - 1) * PIX_MM / 2, 0, 0])
        rotate([90, 0, 0]) scale([PIX_MM, PIX_MM, T_FRAME / 100]) surface(file = file);

litho(FILE, N);
