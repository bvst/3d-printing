// v2: NOT test printed yet. v1 (same tube_d, floor_a, squeeze, depth; lead-in 1.2, ribs evenly spaced)
// sits hard on the tube and stands stably (2026-12-22); v2 only moves the top rib to the mouth.
// _cap.scad uses no lib/common.scad tolerances, so recalibrating the lib does not change this part.
include <_cap.scad>

// ---------- Measured ----------------------------------------------
tube_d  = 19.0;  // gauge ring E (19.0) slides on ~5 mm, then binds: tube is slightly larger further up
floor_a = 27;    // v1 printed at 27 stands stably on the chair (2026-12-22); flat contact not checked closely
// tube end: open (hollow), cut square (from photos). Original cap ~25 mm long, felt on the floor face.

// ---------- Design choices ----------------------------------------
depth   = 25;    // tube insertion, as v1 (sits well on the tube)
squeeze = 0.4;   // bore = tube_d - squeeze, no HOLE_COMP, so it prints ~0.2-0.3 tighter still

cap(tube_d, floor_a, squeeze = squeeze, depth = depth);
