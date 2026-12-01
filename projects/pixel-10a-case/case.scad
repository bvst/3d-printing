// Rugged TPU case for Google Pixel 10a, with a pocket for a PLA kickstand (kickstand.scad).
// Coordinates: phone centred on X/Y, X = width (right side +X, buttons), Y = height (top +Y),
// Z = up from the case's back. Printed back-down, opening up, on the Textured sheet.
include <../../lib/common.scad>

fit_test = false;   // true = quick rim-only print to check the fit (fit_test_rim.scad)
pla_check = false;  // true = low, open PLA tray to check positions fast (position_check_pla.scad)

// ---------- Measured / official ----------
phone_w   = 73.0;    // Google spec
phone_h   = 153.9;   // Google spec
phone_t   = 9.0;     // Google spec
corner_r  = 12.0;    // measured: r=12 gauge on the A4 sheet fits best (owner)
edge_r    = 1.5;     // GUESS - verify: rounding of front/back edges (frame is flat)

// Right side (+X), measured from the TOP edge of the phone to the CENTRE of the button
power_y   = 48.5;    // measured on A4 sheet (top-down photo, zoomed): 42.4-54.7 mm
power_len = 12;      // measured
vol_y     = 72.75;   // measured on A4 sheet (top-down photo, zoomed): 61.9-83.6 mm
vol_len   = 22;      // measured

// Camera window on the back, measured from the top edge and from the side edge nearest the camera
// Measured from a top-down photo of the back on the A4 sheet, scaled by the phone's own 73 mm width.
// The camera sits on the BUTTON side (seen from the back: top-left).
// v3: corrected after the PLA position check (pill and flash sat ~1 mm lower than the photo said).
cam_from_top  = 12.0;  // top of the black camera pill to the top of the phone
cam_from_side = 7.3;   // pill end to the phone's side edge (button side)
cam_len       = 31.0;  // pill length (across the phone)
cam_hgt       = 19.4;  // pill height
flash_d       = 6.4;   // flash (separate round window)
flash_x       = 46.5;  // flash centre from the side edge (button side)
flash_y       = 22.0;  // flash centre from the top

// Bottom (measured, photo of the bottom edge): grille | USB-C | grille, symmetric about the centre
usb_w         = 13;    // USB-C opening, room for a cable plug's overmould (port is ~9 mm)
usb_h         = 7.5;
grille_x      = 16.7;  // grille centres at +/- this from the centre (grilles span 11.6-21.8 mm)
grille_w      = 12.2;  // grille length + 1 mm margin each end
top_mic_x     = 22.7;  // top mic: from the centre toward the button side (photo of top edge)
top_mic_d     = 4.0;   // round hole, ~1 mm pinhole on the phone

// ---------- Design ----------
tpu_fit    = 0.15;   // gap per side; TPU stretches, so keep it snug
wall       = 2.0;    // side walls
back_t     = 3.4;    // back thickness (the kickstand sits flush inside it)
lip_h      = 1.2;    // case edge above the screen
lip_in     = 1.4;    // how far the edge reaches over the screen
bumper     = 1.6;    // extra thickness on the four corners (drop protection)
grip_rib_d = 1.6;    // side grip ribs
grip_pitch = 3.2;
port_h     = 6.0;    // height of side/bottom openings

// Kickstand (must match kickstand.scad - shared in _kickstand_dims.scad)
include <_kickstand_dims.scad>

// ---------- Derived ----------
cav_w = phone_w + 2*tpu_fit;  cav_h = phone_h + 2*tpu_fit;
out_w = cav_w + 2*wall;       out_h = cav_h + 2*wall;
top_z = back_t + phone_t + lip_h;
phone_mid_z = back_t + phone_t/2;
cr = corner_r + tpu_fit;

// Rounded "puck" for one corner: radius r, height t, vertical edges rounded by e.
module puck(r, t, e) {
    hull() for (z = [e, t - e]) translate([0, 0, z])
        rotate_extrude($fn = 64) translate([r - e, 0]) circle(e, $fn = 24);
}
module rounded_slab(w, h, r, t, e) {
    hull() for (sx = [-1, 1], sy = [-1, 1])
        translate([sx*(w/2 - r), sy*(h/2 - r), 0]) puck(r, t, e);
}
module rrect(w, h, r) offset(r) square([w - 2*r, h - 2*r], center = true);

module outer_body() {
    rounded_slab(out_w, out_h, cr + wall, top_z, 1.2);
    // Corner bumpers
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx*(out_w/2 - cr - wall + bumper*0.6), sy*(out_h/2 - cr - wall + bumper*0.6), 0])
            puck(cr + wall, top_z, 1.6);
    // Side grip ribs (both long sides, kept clear of the buttons on the right)
    if (!fit_test) for (sx = [-1, 1]) for (y = [-phone_h/2 + 18 : grip_pitch : phone_h/2 - 18]) {
        btn_zone = sx > 0 && y > phone_h/2 - vol_y - vol_len/2 - 4 && y < phone_h/2 - power_y + power_len/2 + 4;
        if (!btn_zone) translate([sx*out_w/2, y, 1.5]) cylinder(d = grip_rib_d, h = top_z - 3, $fn = 12);
    }
}

module phone_cavity() {
    translate([0, 0, back_t]) rounded_slab(cav_w, cav_h, cr, phone_t, edge_r);
    // Screen opening: 45-degree lip, so it prints without support
    hull() {
        // start just inside the cavity (avoids faces touching exactly at the corners)
        translate([0, 0, back_t + phone_t - edge_r - 0.1]) linear_extrude(0.01) rrect(cav_w - 0.1, cav_h - 0.1, cr - 0.05);
        translate([0, 0, top_z - 0.01]) linear_extrude(0.02)
            rrect(cav_w - 2*lip_in, cav_h - 2*lip_in, cr - lip_in);
    }
    translate([0, 0, top_z - 0.01]) linear_extrude(1) rrect(cav_w - 2*lip_in, cav_h - 2*lip_in, cr - lip_in);
}

// Rounded slot through a side wall. axis "x" = through the right/left wall, "y" = top/bottom.
module side_slot(axis, pos, len, h = port_h) {
    if (axis == "x") translate([pos[0], pos[1], phone_mid_z]) rotate([0, 90, 0])
        linear_extrude(wall*4 + bumper*2, center = true) rrect(h, len, h/2 - 0.01);
    else translate([pos[0], pos[1], phone_mid_z]) rotate([90, 0, 0])
        linear_extrude(wall*4 + bumper*2, center = true) rrect(len, h, h/2 - 0.01);
}

module cutouts() {
    yt = cav_h/2;  // top inner edge
    side_slot("x", [ out_w/2, yt - power_y], power_len + 2);
    side_slot("x", [ out_w/2, yt - vol_y],   vol_len + 2);
    side_slot("y", [0, -out_h/2], usb_w, usb_h);
    for (sx = [-1, 1]) side_slot("y", [sx*grille_x, -out_h/2], grille_w, 4);
    side_slot("y", [top_mic_x, out_h/2], top_mic_d, top_mic_d);
    // Camera: top-left seen from the BACK = top-right seen from the front = +X here,
    // i.e. on the same side as the buttons.   GUESS - verify side
    cx =  cav_w/2 - cam_from_side - cam_len/2;
    cy =  yt - cam_from_top - cam_hgt/2;
    // 1 mm margin, 45-degree chamfer outward so the ultrawide lens is not shaded.
    translate([cx, cy, -0.01]) hull() {
        linear_extrude(0.01) rrect(cam_len + 2 + 2*back_t, cam_hgt + 2 + 2*back_t, cam_hgt/2 + 1 + back_t - 0.01);
        linear_extrude(back_t + 0.02) rrect(cam_len + 2, cam_hgt + 2, cam_hgt/2 + 1 - 0.01);
    }
    // Flash: own window, so a TPU ridge between them blocks flash glare into the lenses
    translate([cav_w/2 - flash_x, yt - flash_y, -0.01])
        cylinder(d1 = flash_d + 2 + 2*back_t, d2 = flash_d + 2, h = back_t + 0.02);
}

module kickstand_pocket() {
    // Through-window the PLA flap sits in, flush with the back
    translate([ks_x0 - ks_gap, -ks_w/2 - ks_gap, -0.01]) cube([ks_l + 2*ks_gap, ks_w + 2*ks_gap, back_t + 0.02]);
    // Hinge holes (slightly undersize = friction hinge) and snap-in slots from the outside
    for (sy = [-1, 1]) {
        translate([ks_x0 + ks_t/2, sy*(ks_w/2 + ks_gap), ks_axis_z]) rotate([sy*-90, 0, 0])
            cylinder(d = ks_stub_d - 0.1, h = ks_stub_len + 0.3, $fn = 24);
        translate([ks_x0 + ks_t/2 - ks_snap_w/2, sy > 0 ? ks_w/2 : -ks_w/2 - ks_gap - ks_stub_len - 0.3, -0.01])
            cube([ks_snap_w, ks_gap + ks_stub_len + 0.3, ks_axis_z]);
    }
    // Finger notch at the free end
    translate([ks_x0 + ks_l + ks_gap, 0, -0.01]) cylinder(r = 6, h = back_t + 0.02);
}

difference() {
    outer_body();
    phone_cavity();
    cutouts();
    if (pla_check) {
        // Low tray: cut just above the buttons/ports so the phone drops in (PLA can't stretch over a lip)
        translate([-100, -100, phone_mid_z + 3.2]) cube([200, 200, 50]);
    }
    if (fit_test) {
        // Keep only the rim, the corners and a strip of back around the camera
        cut_top = cav_h/2 - cam_from_top - cam_hgt - 1 - back_t - 4;   // stay clear of the camera window
        cut_bot = -cav_h/2 + 12;
        translate([0, (cut_top + cut_bot)/2, -1]) linear_extrude(back_t + 2)
            rrect(cav_w - 14, cut_top - cut_bot, 6);
    } else {
        kickstand_pocket();
    }
}
