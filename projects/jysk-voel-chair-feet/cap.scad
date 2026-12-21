// PRELIMINARY: tube_d and floor_a are photo estimates. Print gauge.3mf first and set tube_d
// from the smallest ring that slides over the bare tube end.
include <_cap.scad>

// ---------- Measured ----------------------------------------------
tube_d  = 19.0;  // GUESS - verify with gauge rings (photos ~19; original cap bore ~19-20, OD ~22-23)
floor_a = 27;    // GUESS - verify: lean of the original cap standing on its floor face (side photo reads 25-30)
// tube end: open (hollow), cut square (from photos). Original cap ~25 mm long, felt on the floor face.

// ---------- Model -------------------------------------------------
cap(tube_d, floor_a);
