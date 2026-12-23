// Radiator pipe cover, two parts that go on without disconnecting the pipes:
//   strip = goes in sideways behind the pipes, fills the slots behind them
//   cap   = slides in from the front, over the strip
// Installed coordinates: wall at y=0, room towards -y, floor at z=0, x=0 midway between pipes.
include <../../lib/common.scad>

// ---------- Measured (read from photos with a folding rule) -----
pipe_d  = 15;   // GUESS - verify: copper pipe, standard 15 mm
pipe_cc = 36;   // GUESS - verify: centre to centre (template: number at the right pipe)
pipe_y  = 22;   // GUESS - verify: wall to pipe centre (template: reading minus pipe_d/2)
hole_w  = 57;   // floor cut-out along the wall, approx.
hole_d  = 43;   // floor cut-out out from the wall, approx. (photos say 37-43)

// ---------- Design choices --------------------------------------
overlap_x  = 11.5;  // cover past the cut-out, each side
overlap_y  = 12;    // cover past the cut-out, front
cap_w      = hole_w + 2*overlap_x;
cap_d      = hole_d + overlap_y;
cap_h      = 8;     // nuts start approx. 20 mm above the floor
top_t      = 2.4;
skirt      = 2.4;
corner_r   = 14;
chamfer    = 2;
slot_w     = pipe_d + 2;     // 1 mm air each side: takes up error and heat expansion
strip_t    = 2.4;
strip_gap  = 2;              // strip to pipe: room for the plastic sleeve
strip_d    = pipe_y - pipe_d/2 - strip_gap;
strip_side = 0.5;            // strip to inside of skirt, each side

// Straight at the wall, round corners towards the room. i = inset from sides and front.
module outline(w, d, i = 0) {
    r = corner_r - i;
    hull() {
        for (s = [-1, 1]) translate([s*(w/2 - corner_r), -d + corner_r]) circle(r);
        translate([-w/2 + i, -1]) square([w - 2*i, 1]);
    }
}

module slot(w, y) {
    translate([0, -y]) circle(d = w);
    translate([-w/2, -y]) square([w, y + 1]);
}

module cap() difference() {
    union() {
        linear_extrude(cap_h - chamfer) outline(cap_w, cap_d);
        hull() {
            translate([0, 0, cap_h - chamfer - 0.01]) linear_extrude(0.01) outline(cap_w, cap_d);
            translate([0, 0, cap_h - 0.01]) linear_extrude(0.01) outline(cap_w, cap_d, chamfer);
        }
    }
    // hollow underneath, open towards the wall
    translate([0, 0, -1]) linear_extrude(cap_h - top_t + 1) {
        outline(cap_w, cap_d, skirt);
        translate([-cap_w/2 + skirt, -1]) square([cap_w - 2*skirt, 2]);
    }
    for (s = [-1, 1]) translate([s*pipe_cc/2, 0, -1]) linear_extrude(cap_h + 2) slot(slot_w, pipe_y);
}

module strip() {
    w = cap_w - 2*skirt - 2*strip_side;
    translate([-w/2, -strip_d, 0]) cube([w, strip_d, strip_t]);
    bw = slot_w - FIT_LOOSE;
    for (s = [-1, 1]) translate([s*pipe_cc/2 - bw/2, -strip_d, 0]) cube([bw, strip_d, cap_h]);
}
