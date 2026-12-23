// Radiator pipe cover, two parts that go on without disconnecting the pipes:
//   strip = goes in sideways behind the pipes, fills the slots behind them
//   cap   = slides in from the front, over the strip
// Installed coordinates: wall at y=0, room towards -y, floor at z=0, x=0 midway between pipes.
include <../../lib/common.scad>

// ---------- Measured (photos with template and folding rule, perspective-corrected) -----
pipe_d   = 15;    // copper pipe; fits the 16 mm template slot
pipe_cc  = 37;    // GUESS - verify: centre to centre (photos: 36.2 and 38.3)
pipe_y   = 20.5;  // GUESS - verify: wall to pipe centre (photos: 18-23)
sleeve_h = 11;    // plastic sleeves rise 5-11 mm above the floor, thicker than 16 mm
nut_h    = 38;    // floor to underside of nuts, approx.
hole_w   = 61;    // floor cut-out along the wall, approx.
hole_d   = 43;    // floor cut-out out from the wall, approx. (photos: 37-43)

// ---------- Design choices --------------------------------------
overlap_x  = 12;    // cover past the cut-out, each side
overlap_y  = 12;    // cover past the cut-out, front
cap_w      = hole_w + 2*overlap_x;
cap_d      = hole_d + overlap_y;
top_t      = 2.4;
cap_h      = sleeve_h + 1.6 + top_t;  // clears the sleeves underneath, well below nut_h
skirt      = 2.4;
corner_r   = 14;
chamfer    = 3;
slot_w     = pipe_d + 3.5;   // 1.75 mm air each side: takes up measuring error and heat expansion
strip_t    = 2.4;
strip_gap  = 3.5;            // strip to pipe: room for the plastic sleeve and error in pipe_y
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
