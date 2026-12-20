// Stylised Imperial TIE fighter on a display stand - shared geometry.
// Parts (print files): body.scad (2 halves), wings.scad (2 wings), stand.scad.
include <../../lib/common.scad>

// ---------- Measured dimensions ----------------------------------
// None: decorative model, nothing has to fit an existing object.
FILAMENT_D = 1.75;   // filament offcuts are used as alignment pins for the ball halves

// ---------- Design choices: overall ------------------------------
ball_r      = 22;    // cockpit ball radius
half_span   = 40;    // ball centre -> inner face of a wing
wing_h      = 120;   // wing height (point to point)
wing_w      = 98;    // wing width (front to back); real ship ~0.82 x height
wing_side   = 60;    // length of the vertical front/rear wing edges

// ---------- Design choices: wing ---------------------------------
wing_plate  = 2.4;   // panel thickness (inner face lies on the bed)
wing_rib    = 1.2;   // frame + spokes raised above the panel (outer face)
wing_frame  = 3.0;   // frame width
wing_spoke  = 2.4;   // spoke width
hub_r       = 15;    // raised centre hexagon (corner radius)
hub_extra   = 1.2;   // hub raised above the ribs
groove_w    = 1.6;   // engraved lines on the inner face
groove_d    = 0.4;   // two layers

// ---------- Design choices: pylon + wing joint -------------------
pylon_d_ball = 26;   // octagonal pylon, wide at the ball ...
pylon_d_tip  = 15;   // ... narrow at the wing
tenon        = [10, 6];  // keyed tenon on the pylon tip (long side = ship up/down)
tenon_h      = 3.2;
pocket_d     = 3.5;  // pocket in the wing (leaves a 1.3 mm roof under the hub)

// ---------- Design choices: ball details -------------------------
window_cut   = 5;    // how much of the ball front is cut flat for the window
window_r     = 13;   // outer octagon of the window (corner radius)
window_hub_r = 4;    // centre pane
window_frame = 1.4;  // frame bar width
window_depth = 0.8;  // panes recessed this deep
hatch_d      = 14;   // top hatch disc
hatch_rise   = 0.6;  // hatch stands this far above the ball top
engine_d     = 3.5;  // twin ion engines (rear)
engine_off   = 5;    // each engine's distance from the centre seam
engine_depth = 1.5;
pin_pos      = [[11, 3], [-2, -14]];  // alignment pins (x = up, y = front)
pin_depth    = 5;    // per half -> cut filament pins 9 mm long

// ---------- Design choices: stand --------------------------------
pose_pitch   = 15;   // nose-up angle of the ship on the stand (deg)
post_d       = 8;    // pin that goes into the ball
socket_depth = 14;
post_base_d  = 18;
base_d       = 90;
base_h       = 5;
base_chamfer = 1.5;
ground_gap   = 8;    // lowest wing tip -> base
base_text    = "BESTE PAPPA I GALAKSEN";   // "" for none
text_size    = 6.5;
text_r       = 40;   // radius of the text baseline circle (letters stand inwards)
text_rise    = 0.8;  // raised -> can be a 2nd colour (colour change at base_h)
text_font    = "Liberation Sans:style=Bold";

// ---------- Derived ----------------------------------------------
wing_t   = wing_plate + wing_rib;
hub_t    = wing_t + hub_extra;
wing_pts = [[0, wing_h/2], [wing_w/2, wing_side/2], [wing_w/2, -wing_side/2],
            [0, -wing_h/2], [-wing_w/2, -wing_side/2], [-wing_w/2, wing_side/2]];
// Direction of the stand post seen from the ship (x = up, y = front).
post_dir = [-cos(pose_pitch), -sin(pose_pitch)];
// Ball centre height above the base so the pitched wings clear it.
wing_drop = max([for (p = wing_pts) -(p[1]*cos(pose_pitch) + p[0]*sin(pose_pitch))]);
ball_z   = base_h + ground_gap + wing_drop;
post_len = ball_z - base_h - ball_r;       // base top -> ball surface
assert(pocket_d < hub_t - 1, "wing pocket roof too thin");
assert(post_len > 10, "post too short");

// ---------- Wing (prints flat, inner face down) ------------------
module wing_outline() polygon(wing_pts);
module spokes2d(w) for (p = wing_pts) hull() { circle(d = w); translate(p) circle(d = w); }
module hub2d(r = hub_r) rotate(90) circle(r = r, $fn = 6);

module wing() {
    difference() {
        union() {
            linear_extrude(wing_plate) wing_outline();
            linear_extrude(wing_t) intersection() {
                wing_outline();
                union() {
                    difference() { wing_outline(); offset(delta = -wing_frame) wing_outline(); }
                    spokes2d(wing_spoke);
                }
            }
            linear_extrude(hub_t) hub2d();
        }
        // pocket for the pylon tenon (bed side, bridged roof)
        translate([0, 0, -0.01]) linear_extrude(pocket_d)
            square([tenon[1] + FIT_SNUG, tenon[0] + FIT_SNUG], center = true);
        // engraved panel lines on the inner face
        translate([0, 0, -0.01]) linear_extrude(groove_d) intersection() {
            offset(delta = -wing_frame) wing_outline();
            difference() {
                union() {
                    spokes2d(groove_w);
                    difference() { hub2d(hub_r + groove_w); hub2d(hub_r); }
                }
                hub2d(hub_r);   // keep the pylon landing area smooth
            }
        }
    }
}

// ---------- Body half (prints seam down, pylon up) ---------------
// Print coordinates: z = towards the wing, x = ship up, y = ship front.
module window_panes2d() {
    oct = 22.5;
    difference() {
        rotate(oct) circle(r = window_r, $fn = 8);
        for (i = [0:7]) rotate(oct + 45*i) translate([0, -window_frame/2]) square([window_r + 1, window_frame]);
        rotate(oct) circle(r = window_hub_r + window_frame, $fn = 8);
    }
    rotate(oct) circle(r = window_hub_r, $fn = 8);
}

module body_half(mirrored = false) {
    win_y = ball_r - window_cut;
    mirror([mirrored ? 1 : 0, 0, 0]) intersection() {
        translate([-100, -100, 0]) cube(200);
        difference() {
            union() {
                sphere(r = ball_r, $fn = 96);
                // pylon
                rotate(22.5) cylinder(d1 = pylon_d_ball, d2 = pylon_d_tip, h = half_span, $fn = 8);
                // tenon
                translate([0, 0, half_span - 0.01]) linear_extrude(tenon_h)
                    square(tenon, center = true);
                // top hatch
                rotate([0, 90, 0]) cylinder(d = hatch_d, h = ball_r + hatch_rise);
            }
            // flat front + recessed window panes
            translate([-50, win_y, -50]) cube(100);
            translate([0, win_y - window_depth, 0]) rotate([-90, 0, 0])
                linear_extrude(10) window_panes2d();
            // ion engine
            translate([0, -ball_r + engine_depth, engine_off]) rotate([90, 0, 0])
                cylinder(d = engine_d, h = 10);
            // stand socket (half of it; lies in the seam plane)
            rotate(atan2(post_dir[1], post_dir[0])) translate([ball_r - socket_depth, 0, 0])
                rotate([0, 90, 0]) cylinder(d = post_d + FIT_LOOSE, h = socket_depth + 5);
            // alignment pin holes
            for (p = pin_pos) translate([p[0], p[1], -0.01])
                hole(FILAMENT_D + FIT_SNUG, pin_depth + 0.01);
        }
    }
}

// ---------- Stand -------------------------------------------------
module ring_text(t) {
    n = len(t);
    step = (text_size * 1.02) / text_r * 180 / PI;   // degrees per character
    // centred on the front (-y), read from the front, letter feet towards the rim
    for (i = [0 : n - 1])
        rotate((i - (n - 1)/2) * step) translate([0, -text_r])
            text(t[i], size = text_size, font = text_font, halign = "center");
}

module stand() {
    // base with chamfered top edge
    cylinder(d = base_d, h = base_h - base_chamfer, $fn = 128);
    translate([0, 0, base_h - base_chamfer])
        cylinder(d1 = base_d, d2 = base_d - 2*base_chamfer, h = base_chamfer, $fn = 128);
    // tapered post + pin
    translate([0, 0, base_h - 0.01]) cylinder(d1 = post_base_d, d2 = post_d, h = post_len);
    translate([0, 0, base_h + post_len - 0.02]) cylinder(d = post_d, h = socket_depth - 1);
    if (len(base_text) > 0)
        translate([0, 0, base_h - 0.01]) linear_extrude(text_rise) ring_text(base_text);
}

// ---------- Assembly (preview only) -------------------------------
module ship() {
    // ship frame: x = up, y = front, z = left/right
    color("silver") { body_half(); mirror([0, 0, 1]) body_half(); }
    color("dimgray") for (s = [0, 1]) mirror([0, 0, s])
        translate([0, 0, half_span]) rotate(90) wing();
}
module assembly() {
    color("dimgray") stand();
    // ship x(up) -> world z, ship y(front) -> world -y (towards the viewer / text), pitched nose-up
    translate([0, 0, ball_z]) rotate([-pose_pitch, 0, 0])
        multmatrix([[0, 0, 1, 0], [0, -1, 0, 0], [1, 0, 0, 0], [0, 0, 0, 1]]) ship();
}
