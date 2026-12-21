// Square tile, rebuilt from the supplied original_tile.stl (its mesh had holes in the pocket).
// The original is in arbitrary units: 4960 x 4960 x 780, Y-up. Everything below is taken
// from it and scaled uniformly so the tile is `width` mm wide.

// ---------- Measured (from original_tile.stl, in its own units) ----------
SRC_W        = 4960;   // outer width = depth
SRC_T        = 780;    // thickness
SRC_CORNER_R = 189;    // radius of the 4 vertical corners (0.72 mm at 19 mm)
SRC_POCKET_D = 3600;   // round pocket in the bottom face, centred (13.8 mm at 19 mm)
SRC_POCKET_H = 109;    // pocket depth (0.42 mm at 19 mm; the pocket wall goes to ~0.58 at the very edge)
// The original also has a ~0.08 mm fillet on top/bottom edges: below one layer, left out.

// ---------- Design choices ----------------------------------------------
width = 19;            // owner: 19 x 19 mm; thickness follows proportionally (~3.0 mm)
s     = width / SRC_W;

t        = SRC_T * s;
corner_r = SRC_CORNER_R * s;
pocket_d = SRC_POCKET_D * s;
pocket_h = SRC_POCKET_H * s;
$fn = 96;

module tile() {
    // Printed upside down: the original top face lies on the bed (smooth, flat) and the pocket
    // faces up, so it needs no bridge or support.
    difference() {
        linear_extrude(t) offset(r = corner_r) offset(delta = -corner_r) square(width);
        translate([width / 2, width / 2, t - pocket_h]) cylinder(d = pocket_d, h = pocket_h + 1);
    }
}
