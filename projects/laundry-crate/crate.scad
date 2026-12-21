// Laundry crate: stands on the floor in front of the washing machine, slides under the open
// doors and over to the tumble dryer. One piece, printed upright (bottom on the bed).
include <../../lib/common.scad>

// ---------- Measured (read off a folding rule in the owner's photos, +-10 mm) ----------
WASHER_DOOR_Z = 220;   // floor -> lowest point of the washer door (hinged left)
DRYER_DOOR_Z  = 235;   // floor -> lowest point of the dryer door (hinged right)
WASHER_LIP_Z  = 300;   // floor -> lower edge of the washer opening (info only)
DRYER_LIP_Z   = 370;   // floor -> lower edge of the dryer opening (info only)

// ---------- Design choices --------------------------------------------------------------
door_clear = 15;                               // air under the lowest door
size   = 350;                                  // outer width = depth (bed is 360)
height = min(WASHER_DOOR_Z, DRYER_DOOR_Z) - door_clear;   // 205
corner_r = 35;                                 // rounded corners: stiffer, less warping
wall     = 2.0;                                // side walls
floor_t  = 2.4;                                // bottom plate
sled     = 2.4;                                // 45deg chamfer round the bottom edge: slides over tile joints
rim_t    = 5;                                  // thick top rim (stiffness + something to grip)
rim_h    = 12;

// Diamond holes (45deg sides print without support): lighter, and the laundry can breathe.
hole_w     = 14;                               // diamond width = height
hole_pitch = 22;                               // centre distance along a row; rows are staggered
wall_solid_bottom = 14;                        // solid band above the floor
wall_solid_top    = 10;                        // solid band below the rim
floor_margin      = 22;                        // solid band round the floor

// Grip openings on two opposite sides, right under the rim (fingers hook under the rim).
grip_w_bottom = 110;
grip_w_top    = 60;                            // 45deg sides, so the top is a short bridge
grip_h        = 25;

// ---------- Derived ---------------------------------------------------------------------
rim_step  = rim_t - wall;                      // 45deg transition under the rim
panel_len = size - 2 * corner_r;               // flat part of each side
wall_h    = height - sled;                     // walls start on top of the sled chamfer
grip_top  = wall_h - rim_h - rim_step;         // in wall coordinates (z = 0 at wall start)
holes_z0  = wall_solid_bottom + hole_w / 2;
holes_z1  = grip_top - wall_solid_top - hole_w / 2;
$fn = 96;

module outline(inset = 0) offset(r = corner_r - inset) square(size - 2 * corner_r, center = true);
module diamond() rotate(45) square(hole_w / sqrt(2), center = true);

// Staggered diamonds filling [x0,x1] x [y0,y1], centred in x.
module diamond_field(x0, x1, y0, y1) {
    row_step = hole_pitch / 2;
    rows = floor((y1 - y0) / row_step);
    for (j = [0 : rows]) {
        off = (j % 2) * hole_pitch / 2;
        n = floor(((x1 - x0) / 2 - off) / hole_pitch);
        for (i = [-n - (j % 2) : n])
            translate([(x0 + x1) / 2 + off + i * hole_pitch, y0 + j * row_step]) children();
    }
}

module grip_2d() translate([panel_len / 2, grip_top - grip_h])
    polygon([[-grip_w_bottom / 2, 0], [grip_w_bottom / 2, 0], [grip_w_top / 2, grip_h], [-grip_w_top / 2, grip_h]]);

// One flat side, drawn in 2D (x along the side, y up) and stood up afterwards.
module panel_2d(grip) difference() {
    square([panel_len, wall_h]);
    difference() {
        diamond_field(hole_w, panel_len - hole_w, holes_z0, holes_z1) diamond();
        if (grip) offset(delta = 8) grip_2d();          // keep solid material round the grip
    }
    if (grip) grip_2d();
}

module side(k) rotate(90 * k) translate([-panel_len / 2, -size / 2 + wall, sled])
    rotate([90, 0, 0]) linear_extrude(wall) panel_2d(grip = k % 2 == 0);

// Corners use the same 2D outline as the rim and floor, so the curved faces line up exactly.
module corner(k) rotate(90 * k) translate([0, 0, sled]) linear_extrude(wall_h) intersection() {
    difference() { outline(); outline(wall); }
    translate([-size / 2, -size / 2]) square(corner_r);
}

module floor_plate() {
    s = size / (size - 2 * sled);
    linear_extrude(sled, scale = s) scale(1 / s) difference() {
        outline();
        diamond_field(-size / 2 + floor_margin + hole_w / 2, size / 2 - floor_margin - hole_w / 2,
                      -size / 2 + floor_margin + hole_w / 2, size / 2 - floor_margin - hole_w / 2) diamond();
    }
    if (floor_t > sled) translate([0, 0, sled]) linear_extrude(floor_t - sled) outline();
}

rim_lap = 2;   // the rim starts this far down inside the wall, so the two fuse into one solid
module rim() translate([0, 0, height - rim_h - rim_step]) difference() {
    translate([0, 0, -rim_lap]) linear_extrude(rim_h + rim_step + rim_lap) outline();
    translate([0, 0, rim_step]) linear_extrude(rim_h + 1) outline(rim_t);
    translate([0, 0, -rim_lap - 1]) linear_extrude(rim_lap + 1.01) outline(wall);
    hull() {                                            // 45deg underside, printable without support
        linear_extrude(0.01) outline(wall);
        translate([0, 0, rim_step]) linear_extrude(0.01) outline(rim_t);
    }
}

translate([size / 2, size / 2, 0]) {
    floor_plate();
    for (k = [0 : 3]) { side(k); corner(k); }
    rim();
}
