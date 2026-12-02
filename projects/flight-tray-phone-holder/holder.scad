// Phone holder that hooks over the top edge of a CLOSED (folded-up) airplane tray table.
// The thin tongue slides down between the tray and the seat back; the tray's own latch keeps
// it there. A bridge goes over the tray's top edge, the front leg hangs down in front of the
// tray, and the phone stands on the ledge at the bottom (landscape), leaning on the front leg.
//
//   seat back | tongue | tray table | front leg | phone |
//             |________bridge______|           |       |
//
// Profile is drawn in 2D (X = toward you, Y = up, origin = tray top edge at the seat back)
// and extruded along the width. It prints lying on its side (profile on the bed), so the load
// bends the part along the layers, never pulling the layers apart.
include <../../lib/common.scad>

// ---------- Measured ----------
// Pixel 10a in the TPU case from projects/pixel-10a-case: back 3.4 + phone 9.0 + lip 1.2
device_t   = 13.6;   // device thickness incl. case (from the case design, not a caliper)
// Airplane tray table: varies by aircraft and cannot be measured before boarding.
tray_t     = 28;     // GUESS - verify: gap for the tray's thickness. Economy trays are ~15-25 mm.
                     // Too much gap is fine (the phone's weight pulls the leg against the tray).

// ---------- Design choices ----------
width      = 60;     // along the tray edge; narrow enough to sit beside the centre latch
tongue_t   = 1.8;    // thin, so the tray still closes and latches over it
tongue_len = 45;     // how far it goes down behind the tray
bridge_t   = 3.0;    // over the tray's top edge
leg_t      = 3.0;    // front leg (the phone leans on it)
leg_len    = 55;     // tray top -> top of the ledge (landscape phone is ~80 mm tall)
ledge_t    = 4.0;    // floor the phone stands on
slot       = device_t + 2*FIT_LOOSE + 1.0;  // room for the phone, easy to drop in/out
lip_t      = 2.4;
lip_h      = 7;      // holds the phone's bottom edge; stays within the case's screen lip area
r_out      = 0.8;    // round outside corners (must be < tongue_t/2)
r_in       = 2.0;    // round inside corners (trays have rounded edges)

// ---------- Derived ----------
leg_x  = tongue_t + tray_t;            // front leg starts here
ledge_y = -leg_len - ledge_t;          // bottom of the ledge

module profile() {
    offset(r = -r_in) offset(delta = r_in)          // fillet inside corners
    offset(r =  r_out) offset(delta = -r_out)       // round outside corners
    union() {
        translate([0, -tongue_len]) square([tongue_t, tongue_len + bridge_t]);        // tongue
        translate([0, 0]) square([leg_x + leg_t, bridge_t]);                          // bridge
        translate([leg_x, ledge_y]) square([leg_t, leg_len + ledge_t + bridge_t]);    // front leg
        translate([leg_x, ledge_y]) square([leg_t + slot + lip_t, ledge_t]);          // ledge
        translate([leg_x + leg_t + slot, ledge_y]) square([lip_t, ledge_t + lip_h]);  // lip
    }
}

module holder() linear_extrude(width) profile();

holder();
