// Fit test for the ball joints (PETG, like the real joint parts): a short ball bar and three
// clamp sockets, BALL_FIT 0.00 / 0.10 / 0.20, marked with 1 / 2 / 3 notches.
// Pick the socket that the ball pops into and that holds a pose without being hard to move,
// then set BALL_FIT in _parts.scad.
include <_parts.scad>
FITS = [0.00, 0.10, 0.20];
T = ARM_W;
for (i = [0 : 2]) translate([i * 22, 0, 0]) difference() {
    // lying mouth-down like an upper arm: x of the part = z here
    rotate([0, -90, 0]) difference() {
        yz_extrude(T) hull() { circle(r = SOCKET_R); translate([-18, -ARM_D / 2]) square([1, ARM_D]); }
        socket_cut(0, T, 0, 0, FITS[i]);
    }
    for (n = [0 : i]) translate([-3 + n * 2.5, -18.5, T - 1]) cube([1, 2.5, 2]);
}
translate([22, 16, 0]) ball_bar(24, ARM_GAP);
