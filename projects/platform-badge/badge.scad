// Round "Platform 9 3/4" badge, like the station sign: light disc with dark numbers,
// dark arched banner with light "PLATFORM". Two parts, one per extruder (see "// parts" below);
// both colours run through the top 1.2 mm (flush inlay), the dark part also forms the back.
// parts = dark:2, light:1
include <../../lib/common.scad>

part = "all";            // "dark", "light" or "all" (build.sh sets this per part)

// ---------- Measured dimensions ----------------------------------
screw_head_d  = 8.0;     // GUESS - verify: head of the wall screw/nail
screw_shank_d = 4.0;     // GUESS - verify: screw shank

// ---------- Design choices --------------------------------------
R          = 60;         // disc radius (120 mm badge)
rim_w      = 3.2;        // dark rim around the light disc
rim_up     = 0.8;        // rim stands this much proud of the face
base_t     = 3.6;        // dark back, multiple of LAYER
face_t     = 1.2;        // inlay depth (both colours), 6 layers

ban_in     = R - 9;      // arched banner: inner radius ...
ban_out    = R + 13;     // ... outer radius
ban_a      = 37;         // half angle of the banner (degrees from vertical)
ban_line   = 1.6;        // light border line inside the banner
ban_line_in= 1.6;        // its inset from the banner edge

font_num   = "FreeSerif:style=Bold";
font_ban   = "FreeSerif:style=Bold";
num_size   = 56;         // the 9
frac_size  = 25;         // the 3 and the 4
bar_w      = 22;         // fraction bar length
bar_t      = 2.4;        // fraction bar thickness
num_dy     = -6;         // move the whole number down a bit (banner covers the top)
word       = "PLATFORM";
word_size  = 8.0;
word_r     = (ban_in + ban_out) / 2 - word_size * 0.38;   // baseline radius of the arc text
word_step  = 7.6;        // degrees per letter

mount      = "keyhole";
key_y      = R * 0.45;   // keyhole position (behind the disc, upper half)
key_slot   = 9;
shank_t    = 1.2;
head_t     = 1.8;        // roof above it = base_t - shank_t - head_t (dark) + face

dark  = "#202020";       // preview colours only
light = "#F2E6B0";

// ---------- 2D artwork -----------------------------------------
module sector(r1, r2, a) intersection() {
    difference() { circle(r2, $fn = 180); circle(r1, $fn = 180); }
    polygon([[0, 0], [ (r2 + 5) * sin(-a), (r2 + 5) * cos(a)], [0, (r2 + 5) * 2],
             [(r2 + 5) * sin(a), (r2 + 5) * cos(a)]]);
}
module banner2d() round2d(1.5) sector(ban_in, ban_out, ban_a);
module outline2d() union() { circle(R, $fn = 180); banner2d(); }

module number2d() {
    w9 = num_size * 0.62;
    gap = 2;
    total = w9 + gap + bar_w;
    translate([-total / 2, num_dy]) {
        translate([w9 / 2, 0]) text("9", size = num_size, font = font_num, halign = "center", valign = "center");
        translate([w9 + gap + bar_w / 2, 0]) {
            translate([0,  frac_size * 0.72]) text("3", size = frac_size, font = font_num, halign = "center", valign = "center");
            square([bar_w, bar_t], center = true);
            translate([0, -frac_size * 0.72]) text("4", size = frac_size, font = font_num, halign = "center", valign = "center");
        }
    }
}

module word2d() {
    n = len(word);
    for (i = [0 : n - 1]) {
        a = (i - (n - 1) / 2) * word_step;     // degrees from vertical, + = right
        rotate(-a) translate([0, word_r]) text(word[i], size = word_size, font = font_ban, halign = "center");
    }
}

module banner_line2d() intersection() {
    difference() {
        offset(delta = -ban_line_in) banner2d();
        offset(delta = -(ban_line_in + ban_line)) banner2d();
    }
    circle(R + 30);
}

// light areas in the face layer
module light2d() {
    difference() { circle(R - rim_w, $fn = 180); offset(delta = 1.2) banner2d(); number2d(); }
    word2d();
    banner_line2d();
}

// ---------- Model -----------------------------------------------
module keyhole() {
    hull() { hole(screw_shank_d, shank_t + 0.01); translate([0, key_slot, 0]) hole(screw_shank_d, shank_t + 0.01); }
    translate([0, 0, -0.01]) hole(screw_head_d, shank_t + 0.02);
    translate([0, 0, shank_t]) hull() { hole(screw_head_d, head_t); translate([0, key_slot, 0]) hole(screw_head_d, head_t); }
}

assert(base_t - shank_t - head_t >= 0.6 - 1e-6, "keyhole roof too thin");

module dark_part() difference() {
    union() {
        linear_extrude(base_t + face_t) outline2d();
        // raised rim and raised banner
        translate([0, 0, base_t + face_t - 0.01]) linear_extrude(rim_up + 0.01)
            difference() { outline2d(); circle(R - rim_w, $fn = 180); }
    }
    translate([0, 0, base_t]) linear_extrude(face_t + rim_up + 1) light2d();
    if (mount == "keyhole") translate([0, key_y, -0.01]) keyhole();
}

module light_part() translate([0, 0, base_t]) linear_extrude(face_t) light2d();

if (part == "dark"  || part == "all") color(dark)  dark_part();
if (part == "light" || part == "all") color(light) light_part();
