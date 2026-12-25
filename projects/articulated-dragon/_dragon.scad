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
fin_up     = 8;     // height of the back spikes

// Per piece: [joint radius at the piece's REAR, body width, kind]
// kind: 0 plain, 1 legs, 2 wings.  Piece 0 is the head, the last one is the tail tip.
pieces = [
    [5.6,  0, 0],   // head
    [5.8, 26, 0],
    [6.2, 28, 0],
    [6.5, 32, 1],   // front legs
    [6.5, 34, 2],   // wings
    [6.4, 34, 0],
    [6.2, 33, 0],
    [5.8, 31, 1],   // hind legs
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
        for (t = [0.3, 0.5, 0.7, 0.85, 0.95, 1])
            translate([0, 0, z0 + (h - z0) * t - 0.01]) linear_extrude(0.01)
                offset(r = -k * (1 - sqrt(1 - t * t * 0.97))) children();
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

module fin(h, len) {                       // blunt spike on the back
    hull() {
        translate([-len / 2, -2.5, h - 4]) cube([len, 5, 1]);
        translate([-len / 2 + 2, 0, h + fin_up - 2]) sphere(r = 1.8, $fn = 24);
    }
}

module leg(s) {                            // s = 1 left, -1 right
    scale([1, s, 1]) {
        hull() {                           // thigh
            translate([0, 4, 0])  cylinder(r1 = 6, r2 = 4, h = 11);
            translate([-3, 13, 0]) cylinder(r1 = 6.5, r2 = 4, h = 10);
        }
        hull() {                           // shin
            translate([-3, 14, 0]) cylinder(r1 = 5.5, r2 = 3.5, h = 8);
            translate([5, 19, 0]) cylinder(r1 = 5, r2 = 3.5, h = 6);
        }
        for (a = [-28, 0, 28])             // toes
            translate([5, 19, 0]) rotate(a) hull() {
                cylinder(r = 3, h = 4.5);
                translate([8.5, 0, 0]) cylinder(r1 = 2.2, r2 = 1.4, h = 3);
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
            translate([m[0], m[1], -1]) cylinder(r = norm(d) * 0.36, h = 10);
        }
    }
    rib([-1, 8], elbow, 3.2, 7);
    for (t = wing_tips) rib(elbow, t, 2.4, 5.5);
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
            dome(h, 7) hull() {
                translate([-p, 0]) circle(r = ro(Rr));
                for (s = [-1, 1]) translate([-7, s * (w / 2 - 3)]) circle(r = 3);
            }
            if (spike) translate([(fx - 1.5 - p - ro(Rr) * 0.6) / 2, 0, 0]) fin(h, p + ro(Rr) * 0.6 + fx - 1.5);
            if (kind == 1) for (s = [-1, 1]) translate([-p * 0.46, s * (w / 2 - 6), 0]) leg(s);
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
    $fn = 28;   // facets are small enough here, and it renders much faster
    difference() {
        union() {
            dome(18, 8) hull() { circle(r = ro(R), $fn = 48); translate([17, 0]) scale([1, 1.2]) circle(r = 13); }
            dome(12, 5) hull() {
                translate([18, 0]) circle(r = 11);
                for (s = [-1, 1]) translate([43, s * 4.5]) circle(r = 5.5);
            }
            for (s = [-1, 1]) scale([1, s, 1]) {
                translate([43, 5, 10]) sphere(r = 3.4);                        // nostrils
                translate([24, 9.5, 12.5]) sphere(r = 4.2);                    // eyes
                hull() {                                                       // brows
                    translate([28, 7.5, 15]) sphere(r = 1.8);
                    translate([15, 11, 17]) sphere(r = 2.6);
                }
                hull() {                                                       // horns
                    translate([13, 7.5, 13]) sphere(r = 4.5);
                    translate([-3, 12, 31]) sphere(r = 2);
                }
                for (q = [[16, 4], [10, 2]]) hull() {                           // cheek frills
                    translate([q[0], 8, 0]) cylinder(r = 4, h = 8);
                    translate([q[0] - 7, 15 + q[1], 0]) cylinder(r1 = 2, r2 = 1.5, h = 4);
                }
            }
        }
        socket_cut(R, gap, $fn = 48);
        for (s = [-1, 1]) scale([1, s, 1]) {
            translate([46.5, 5.5, 10.5]) rotate([0, 90, 20]) cylinder(r = 1.1, h = 6, center = true);
            translate([25.8, 13.2, 13.2]) sphere(r = 1.5);                     // pupils
        }
        // smile
        translate([0, 0, 5]) linear_extrude(1) difference() {
            translate([24, -20]) square([40, 40]);
            offset(delta = -1) hull() {
                translate([18, 0]) circle(r = 11);
                for (s = [-1, 1]) translate([43, s * 4.5]) circle(r = 5.5);
            }
        }
    }
}

module tail(R) {
    difference() {
        union() {
            dome(ht(R) * 0.85, 4, 4) hull() {
                translate([-ro(R) - 3, 0]) circle(r = ro(R) + 1);
                translate([-34, 0]) circle(r = 3.5);
            }
            dome(6, 3, 3) hull() {             // heart/arrow tip, two convex halves
                translate([-30, 11]) circle(r = 2.5); translate([-34, 0]) circle(r = 4); translate([-54, 0]) circle(r = 2.5);
            }
            dome(6, 3, 3) hull() {
                translate([-30, -11]) circle(r = 2.5); translate([-34, 0]) circle(r = 4); translate([-54, 0]) circle(r = 2.5);
            }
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
