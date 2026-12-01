// Platform 9 3/4 sign - two colours by layer: red plate, white raised border + text.
// Tool 1 (red) prints the plate up to z = plate_t; tool 2 (white) prints everything above.
// The tool change height lives in slicer.ini ("# toolchange = ...") and must match plate_t + layer.
include <../../lib/common.scad>

// ---------- Measured dimensions ----------------------------------
// Nothing to measure for the sign itself. Wall screw for the keyholes:
screw_head_d  = 8.0;   // GUESS - verify: head of the wall screw/nail (typical 3.5-4 mm wood screw)
screw_shank_d = 4.0;   // GUESS - verify: screw shank

// ---------- Design choices --------------------------------------
sign_w     = 180;      // overall width
sign_h     = 80;       // overall height
corner_r   = 5;
plate_t    = 5.0;      // red plate; multiple of LAYER so the colour change is clean
relief     = 1.2;      // white raised height (6 layers)

border_in  = 4;        // white frame: inset from the edge ...
border_w   = 2.4;      // ... and line width (6 extrusions)

font_main  = "DejaVu Serif:style=Bold";
font_small = "DejaVu Sans:style=Bold";
line1      = "PLATFORM";
line1_size = 13;       // cap height-ish (OpenSCAD text size)
num        = "9";
num_size   = 24;
frac_size  = 10;       // the 3 and the 4 of the fraction
subtitle   = "KING'S CROSS";   // or her name; "" for none
sub_size   = 6.5;

mount      = "keyhole"; // "keyhole" (two wall hangers on the back) or "none"
key_pitch  = 120;       // distance between the two keyholes
key_slot   = 10;        // how far the sign slides down onto the screw
shank_t    = 1.6;       // back skin the screw shank passes through
head_t     = 2.0;       // channel the screw head sits in (roof above = plate_t - shank_t - head_t)

red   = "#C8102E";      // preview colours only (STL has no colour)
white = "#F4F4F4";

// ---------- Model -----------------------------------------------
module plate2d() round2d(corner_r) square([sign_w, sign_h], center = true);

module frame2d()
    difference() {
        offset(delta = -border_in)            plate2d();
        offset(delta = -(border_in + border_w)) plate2d();
    }

has_sub = subtitle != "";
y1   = has_sub ? 21 : 14;     // baseline-centre of PLATFORM
yNum = has_sub ? -3 : -12;   // centre of the 9 3/4
ySub = -26;

module fraction() {
    // small 3 up-left, slash, small 4 down-right; sits to the right of the 9
    translate([0, frac_size * 0.5]) text("3", size = frac_size, font = font_main, halign = "center", valign = "center");
    translate([frac_size * 0.95, -frac_size * 0.5]) text("4", size = frac_size, font = font_main, halign = "center", valign = "center");
    translate([frac_size * 0.48, 0]) rotate(62) square([frac_size * 2.1, frac_size * 0.17], center = true);
}

module number2d() {
    gap = 1.5;
    nine_w = num_size * 0.70;              // DejaVu Serif Bold digit advance ~0.7 em
    total  = nine_w + gap + frac_size * 1.75;
    translate([-total / 2, 0]) {
        translate([nine_w / 2, 0]) text(num, size = num_size, font = font_main, halign = "center", valign = "center");
        translate([nine_w + gap + frac_size * 0.35, 0]) fraction();
    }
}

module art2d() {
    frame2d();
    translate([0, y1])   text(line1, size = line1_size, font = font_main, halign = "center", valign = "center", spacing = 1.08);
    translate([0, yNum]) number2d();
    if (has_sub) translate([0, ySub]) text(subtitle, size = sub_size, font = font_small, halign = "center", valign = "center", spacing = 1.15);
}

module keyhole() {
    // Opens on the back (z = 0). Shank slot through the back skin, wider head channel above it.
    // Head channel roof is a short bridge; no supports needed.
    hull() { hole(screw_shank_d, shank_t + 0.01); translate([0, key_slot, 0]) hole(screw_shank_d, shank_t + 0.01); }
    translate([0, 0, -0.01]) hole(screw_head_d, shank_t + 0.02);   // entry: head goes through
    translate([0, 0, shank_t]) hull() { hole(screw_head_d, head_t); translate([0, key_slot, 0]) hole(screw_head_d, head_t); }
}

assert(plate_t - shank_t - head_t >= 1.2 - 1e-6, "keyhole roof thinner than 1.2 mm");

color(red) difference() {
    linear_extrude(plate_t) plate2d();
    if (mount == "keyhole")
        for (x = [-key_pitch / 2, key_pitch / 2])
            translate([x, sign_h / 2 - 22 - key_slot, -0.01]) keyhole();
}
color(white) translate([0, 0, plate_t - 0.01]) linear_extrude(relief + 0.01) art2d();
