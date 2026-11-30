include <../../lib/common.scad>

// ---------- Measured dimensions (from measurements.md) ----------
// ---------- Design choices --------------------------------------
wall = 2.4;   // 6 perimeters of a 0.4 nozzle

// ---------- Model -----------------------------------------------
rounded_box([40, 20, 10], r = 3);
