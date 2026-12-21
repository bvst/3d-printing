// The last 13 tiles (104 wanted, 91 printed). Geometry and measurements: _tile.scad
include <_tile.scad>

count = 13;  // tiles on the plate
nx    = 5;   // tiles per row (last row is shorter)
gap   = 5;   // mm between tiles

for (n = [0 : count - 1])
    translate([(n % nx) * (width + gap), floor(n / nx) * (width + gap), 0]) tile();
