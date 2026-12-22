// tube_d measured with gauge ring E (2026-12-22). floor_a is still a photo estimate.
include <_cap.scad>

// ---------- Measured ----------------------------------------------
tube_d  = 19.0;  // gauge ring E (19.0) slides on ~5 mm, then binds: tube is slightly larger further up
floor_a = 20;    // GUESS - verify: v1 at 27 was visibly steeper than the original; original lying on its side reads ~20
// tube end: open (hollow), cut square (from photos). Original cap ~25 mm long, felt on the floor face.

// ---------- Design choices ----------------------------------------
depth   = 20;    // tube insertion; v1 (25) made the cap ~40 mm long vs ~26 for the original
squeeze = 0.4;   // bore = tube_d - squeeze, no HOLE_COMP, so it prints ~0.2-0.3 tighter still

cap(tube_d, floor_a, squeeze = squeeze, depth = depth);
