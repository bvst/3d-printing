// Articulated dragon, printed fully assembled (print-in-place). Shared geometry.
// Head points to +X. Each piece has a KNOB at its front and a SOCKET at its rear.
// The knob narrows towards the bed and towards the top (45 deg), so it cannot fall out
// up or down, and the socket has a roof, which also ties its two arms together.
include <../../lib/common.scad>
$fn = 48;

// ---------- Design choices ----------
gap        = 0.4;   // joint clearance PER SIDE. GUESS - verify with fit_test.scad
bend       = 20;    // degrees each joint can turn to each side
face_gap   = 0.9;   // clearance between neighbouring bodies
sock_wall  = 2.4;   // wall around each socket
core       = 4;     // solid length between a piece's front face and its socket
fin_up     = 1.7;   // height of the back spikes, x joint radius
groove     = 0.8;   // width of the lines between scales (2 x nozzle)
groove_d   = 0.6;   // depth of those lines
scale_x    = 4.6;   // scale row spacing
scale_y    = 6.4;   // scale width

// Per piece: [joint radius at the piece's REAR, body width, kind]
// kind: 0 plain, 1 front legs, 2 wings, 3 hind legs.  Piece 0 is the head, the last one is the tail tip.
pieces = [
    [5.6,  0, 0],   // head
    [5.8, 26, 0],
    [6.2, 28, 0],
    [6.5, 32, 1],   // front legs
    [6.5, 34, 2],   // wings
    [6.4, 34, 0],
    [6.2, 33, 0],
    [5.8, 31, 3],   // hind legs
    [5.4, 27, 0],
    [5.0, 24, 0],
    [4.6, 22, 0],
    [4.6,  0, 0]    // tail tip
];
last = len(pieces) - 1;

function ro(R)    = R + gap + sock_wall;                    // outer radius of a socket
function ht(R)    = 2.7 * R;                                // body height
function pitch(Rf, Rr) = ro(Rf) + face_gap + core + Rr + gap;
function rear(i)  = pieces[i][0];
function front(i) = pieces[i - 1][0];
function pos(i)   = i <= 1 ? 0 : pos(i - 1) - pitch(front(i - 1), rear(i - 1)); // x of front joint

// ---------- Building blocks ----------
// Rounded solid over a convex 2D outline; vertical low down, domed on top.
module dome(h, k, z0 = 5) {
    hull() {
        linear_extrude(0.01) offset(r = -0.8) children();
        translate([0, 0, 0.8]) linear_extrude(z0 - 0.8) children();
        for (t = [0.2, 0.35, 0.5, 0.62, 0.74, 0.84, 0.92, 0.97, 1])
            translate([0, 0, z0 + (h - z0) * t - 0.01]) linear_extrude(0.01)
                offset(r = -k * (1 - sqrt(1 - t * t * 0.97))) children();
    }
}

// Rows of U-shaped lines, tips towards the tail.
module scale_lines(x0, x1, w) {
    rows = ceil((x1 - x0) / scale_x); cols = ceil(w / scale_y / 2) + 1;
    r = scale_y / 2 + groove / 2;
    for (i = [0 : rows], j = [-cols : cols])
        translate([x0 + i * scale_x, (j + (i % 2) / 2) * scale_y]) difference() {
            circle(r = r, $fn = 24);
            circle(r = r - groove, $fn = 24);
            translate([0, -r - 1]) square(2 * r + 2);
        }
}
// Like dome(), with scales engraved from x0 to x1. The lowest 2.4 mm stay smooth for a clean first layer.
module scaly(h, k, z0 = 5, x0, x1, w) difference() {
    dome(h, k, z0) children();
    difference() {
        translate([0, 0, 2.4]) linear_extrude(h) scale_lines(x0, x1, w);
        dome(h - groove_d, k, z0) offset(delta = -groove_d) children();
    }
}

module knob_profile(R) polygon([
    [-(R - 2), 0], [R - 2, 0], [R, 2], [R, R - 1], [1.5, 2 * R - 2.5], [-1.5, 2 * R - 2.5], [-R, R - 1], [-R, 2]]);
module spin() rotate_extrude() intersection() { children(); translate([0, -5]) square([50, 100]); }

function neck_w(R) = R * 0.85;
function neck_h(R) = R + 1;

module knob(R) {
    spin() knob_profile(R);
    translate([-(ro(R) + face_gap + core / 2), -neck_w(R) / 2, 0])
        cube([ro(R) + face_gap + core / 2, neck_w(R), neck_h(R)]);
}

module socket_cut(R, g) {
    spin() offset(delta = g) knob_profile(R);
    translate([0, 0, -1]) cylinder(r = R - 2 + g + 0.5, h = 1.4);   // first layers squash outwards
    w = neck_w(R) / 2 + g;
    L = (ro(R) + 1) / cos(bend) + 3;
    translate([0, 0, -1]) linear_extrude(neck_h(R) + g + 0.2 + 1)
        hull() for (a = [-bend, bend]) rotate(a) translate([-L, -w]) square([L, 2 * w]);
}

module front_cut(R) translate([0, 0, -1]) cylinder(r = ro(R) + face_gap, h = 80);

// Swept-back spike on the back, thinner towards the top. Its tip stays above its base: no overhang.
module fin(h, len, up) {
    intersection() {
        rotate([90, 0, 0]) linear_extrude(10, center = true) offset(r = 1) offset(delta = -1) polygon([
            [len / 2, h - 4], [len / 2, h - 0.5], [len * 0.18, h + up * 0.28], [-len * 0.12, h + up * 0.68],
            [-len * 0.36, h + up], [-len / 2, h + up * 0.95], [-len * 0.40, h + up * 0.45], [-len / 2, h], [-len / 2, h - 4]]);
        hull() {
            translate([-len, -2.8, h - 5]) cube([2 * len, 5.6, 5]);
            translate([-len, -1.2, h + up]) cube([2 * len, 2.4, 0.1]);
        }
    }
}
module nub(x, y, z, r = 2, up = 3.5) hull() {      // small blunt spike
    translate([x, y, z]) sphere(r = r, $fn = 16);
    translate([x - up * 0.7, y, z + up]) sphere(r = r * 0.55, $fn = 16);
}

module leg(s, spur) {                      // s = 1 left, -1 right
    scale([1, s, 1]) {
        scaly(11.5, 3, 6, -12, 10, 40) hull() {                    // thigh
            translate([0, 4]) circle(r = 6);
            translate([-3, 13]) circle(r = 6.5);
        }
        scaly(8.5, 2.5, 4, -12, 12, 50) hull() {                   // shin
            translate([-3, 14]) circle(r = 5.5);
            translate([5, 19]) circle(r = 4.6);
        }
        if (spur) hull() {                                          // elbow spur (hind legs only: hits the wing in front)
            translate([-5, 16, 0]) cylinder(r1 = 3.5, r2 = 2.5, h = 6);
            translate([-5.5, 23.5, 0]) cylinder(r1 = 1.6, r2 = 1, h = 3.5);
        }
        for (a = [-32, 0, 32]) translate([5, 19, 0]) rotate(a) {    // toes: knuckle, then claw
            hull() {
                cylinder(r = 3, h = 5);
                translate([6, 0, 0]) cylinder(r1 = 2.6, r2 = 1.9, h = 4.6);
            }
            hull() {
                translate([7, 0, 0]) cylinder(r1 = 1.9, r2 = 1.2, h = 3.6);
                translate([11, 0, 0]) cylinder(r1 = 1.2, r2 = 0.8, h = 1.8);
            }
        }
    }
}

elbow     = [2, 34];
wing_tips = [[-3, 66], [-19, 60], [-29, 46], [-26, 35]];   // finger ends, from the leading edge back
module wing(s) scale([1, s, 1]) {
    difference() {
        linear_extrude(3) offset(r = 1.5) offset(delta = -1.5)
            polygon(concat([[-7, 5], [3, 5], elbow], wing_tips, [[-6, 19]]));
        // scalloped trailing edge
        for (i = [0 : len(wing_tips) - 2]) {
            a = wing_tips[i]; b = wing_tips[i + 1]; m = (a + b) / 2; d = b - a;
            translate([m[0], m[1], -1]) cylinder(r = norm(d) * 0.44, h = 10);
            for (q = [0.3, 0.5, 0.7]) line(elbow, a + d * q, 3 - groove_d);   // folds in the skin
        }
        for (q = [0.35, 0.65]) line([-3, 12], elbow + (wing_tips[3] - elbow) * q, 3 - groove_d);
    }
    rib([-1, 8], elbow, 3.2, 7);
    for (t = wing_tips) {
        rib(elbow, t, 2.4, 5.5);
        k = elbow + (t - elbow) * 0.5;                              // finger joints
        translate([k[0], k[1], 0]) cylinder(r1 = 2.9, r2 = 1.6, h = 5.6);
    }
    translate([elbow[0], elbow[1], 0]) cylinder(r1 = 4, r2 = 2.4, h = 7.5);
    hull() {                                                        // thumb claw
        translate([elbow[0] + 1, elbow[1] + 1, 0]) cylinder(r1 = 2.6, r2 = 1.6, h = 6);
        translate([elbow[0] + 3.5, elbow[1] + 9, 0]) cylinder(r1 = 1.4, r2 = 0.9, h = 3);
    }
}
module line(a, b, z) translate([0, 0, z]) linear_extrude(5) hull() {
    translate(a) circle(d = groove, $fn = 8);
    translate(b) circle(d = groove, $fn = 8);
}
module rib(a, b, r, h) hull() {
    translate([a[0], a[1], 0]) cylinder(r1 = r, r2 = r * 0.5, h = h);
    translate([b[0], b[1], 0]) cylinder(r1 = r * 0.8, r2 = r * 0.4, h = h * 0.7);
}

// ---------- Pieces (origin = front joint; the head's origin = its rear joint) ----------
module body(Rf, Rr, w, kind = 0, g = gap, spike = true, tag = "") {
    p = pitch(Rf, Rr);
    h = ht((Rf + Rr) / 2);
    fx = -(ro(Rf) + face_gap);             // front face on the centre line
    difference() {
        union() {
            scaly(h, 7, 5, -p - ro(Rr) + 2, 4, w) hull() {
                translate([-p, 0]) circle(r = ro(Rr));
                for (s = [-1, 1]) translate([-7, s * (w / 2 - 3)]) circle(r = 3);
            }
            if (spike) {
                translate([(fx - 1 - p - ro(Rr) * 0.75) / 2, 0, 0]) fin(h, p + ro(Rr) * 0.75 + fx - 1, fin_up * Rr);
                for (s = [-1, 1]) nub(-p + 1, s * Rr * 0.95, h - 1.8, Rr * 0.3, Rr * 0.6);
            }
            if (kind == 1 || kind == 3) for (s = [-1, 1]) translate([-p * 0.46, s * (w / 2 - 6), 0]) leg(s, kind == 3);
            if (kind == 2) for (s = [-1, 1]) translate([-p * 0.55, 0, 0]) wing(s);
        }
        front_cut(Rf);
        translate([-p, 0, 0]) socket_cut(Rr, g);
        if (tag != "") {
            translate([-100, -50, h - 1.2]) cube([200, 100, 20]);
            translate([-p + 1, 0, h - 1.8]) linear_extrude(5) rotate(-90)
                text(tag, size = 7, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
        }
    }
    knob(Rf);
}

module head(R) {
    $fn = 32;   // facets are small enough here, and it renders much faster
    difference() {
        union() {
            scaly(18, 8, 5, -1, 30, 32) hull() { circle(r = ro(R), $fn = 48); translate([17, 0]) scale([1, 1.2]) circle(r = 13); }
            scaly(12.5, 5, 7, 24, 41, 24) snout();
            translate([37, 0, 0]) fin(12.3, 9, 5.5);                               // nose horn
            translate([15, 0, 0]) fin(17.8, 15, 6);                                // crest
            translate([1, 0, 0]) fin(17.8, 11, 7.5);
            for (s = [-1, 1]) scale([1, s, 1]) {
                translate([43, 5, 10]) sphere(r = 3.6);                        // nostrils
                translate([24, 9.5, 12.5]) sphere(r = 4.6);                    // eyes
                hull() {                                                       // brows
                    translate([28, 7.5, 15]) sphere(r = 1.8);
                    translate([15, 11, 17]) sphere(r = 2.6);
                }
                horn();
                for (x = [27, 31, 35, 39]) translate([x, 10.7 - 0.04 * (x - 20), 3])  // teeth
                    cylinder(r1 = 0.5, r2 = 1.5, h = 3);
                translate([48, 3.6, 2.6]) cylinder(r1 = 0.5, r2 = 1.7, h = 3.4);
                for (q = [[16, 4], [10, 2]]) hull() {                           // cheek frills
                    translate([q[0], 8, 0]) cylinder(r1 = 4, r2 = 2, h = 9);
                    translate([q[0] - 7, 15 + q[1], 0]) cylinder(r1 = 1.7, r2 = 1, h = 3.5);
                }
            }
        }
        socket_cut(R, gap, $fn = 48);
        for (s = [-1, 1]) scale([1, s, 1]) {
            translate([46.5, 5.5, 10.5]) rotate([0, 90, 20]) cylinder(r = 1.1, h = 6, center = true);
            translate([24, 9.5, 12.5]) rotate(62) translate([4.6, 0, 0.2])         // slit pupils
                scale([1, 0.55, 1.9]) sphere(r = 1.3);
        }
        // smile
        translate([0, 0, 5]) linear_extrude(1) difference() {
            translate([24, -20]) square([40, 40]);
            offset(delta = -1) snout();
            for (s = [-1, 1]) {                                            // keep the teeth whole
                for (x = [27, 31, 35, 39]) translate([x, s * (10.7 - 0.04 * (x - 20))]) circle(r = 1.7);
                translate([48, s * 3.6]) circle(r = 1.9);
            }
        }
    }
}
module snout() hull() {
    translate([18, 0]) circle(r = 11);
    for (s = [-1, 1]) translate([43, s * 4.5]) circle(r = 5.5);
}
// Curved, ringed horn: [x, y, z, radius] along its length, never flatter than ~45 deg.
horn_path = [[13, 7.5, 13, 5.2], [9, 9, 18, 4.7], [5, 10.7, 23, 4.0], [1.5, 12.2, 27.5, 3.3], [-1, 13.3, 32, 2.4]];
module horn() for (i = [0 : len(horn_path) - 2]) {
    a = horn_path[i]; b = horn_path[i + 1];
    hull() {
        translate([a[0], a[1], a[2]]) sphere(r = a[3], $fn = 20);
        translate([b[0], b[1], b[2]]) sphere(r = b[3] * 0.86, $fn = 20);
    }
}

module tail(R) {
    difference() {
        union() {
            scaly(ht(R) * 0.85, 4, 4, -31, 0, 20) hull() {
                translate([-ro(R) - 3, 0]) circle(r = ro(R) + 1);
                translate([-34, 0]) circle(r = 3.5);
            }
            for (s = [-1, 1]) scale([1, s, 1]) difference() {       // arrow tip, two convex halves
                dome(6, 3, 3) hull() {
                    translate([-30, 11]) circle(r = 2.5); translate([-34, 0]) circle(r = 4); translate([-54, 0]) circle(r = 2.5);
                }
                for (q = [0, 1, 2]) line([-35 - 5 * q, 1.5], [-35 - 5 * q + 6 , 9.5 - 1.5 * q], 6 - groove_d - 0.4);
            }
            rib([-32, 0], [-53, 0], 2.6, 8.5);
            translate([-17, 0, 0]) fin(ht(R) * 0.85, 11, 6);
        }
        front_cut(R);
    }
    knob(R);
}

module piece(i) {
    if (i == 0) head(rear(0));
    else if (i == last) tail(front(i));
    else body(front(i), rear(i), pieces[i][1], pieces[i][2]);
}
