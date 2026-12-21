// A full plate: grid of tiles. Geometry and measurements: _tile.scad
include <_tile.scad>

nx  = 6;    // tiles per row
ny  = 5;    // rows
gap = 5;    // mm between tiles (room for the nozzle and easy removal)

for (i = [0 : nx - 1], j = [0 : ny - 1])
    translate([i * (width + gap), j * (width + gap), 0]) tile();
