// PETG (black): everything that has to flex or carry a joint.
// Ball bars, nose axle and rivets lie on their flats - do not rotate. Upper arms and thighs lie socket-down.
include <_parts.scad>
shoulder_bar();
translate([0, 12, 0]) hip_bar();
translate([0, 27, 0]) nose_rod();
for (i = [0 : 3]) translate([-40 + i * 21, 38, 0]) rivet();
for (l = [false, true]) translate([-50, -60, 0]) upper_arm_print(l);
for (l = [false, true]) translate([40, -14, 0]) thigh_print(l);
// The ball-joint fit test rides along (from out/fit_test_ball.stl, which build.sh builds first):
// if the real sockets feel wrong, the three test sockets show which BALL_FIT to use instead.
translate([-22, 62, 0]) import("out/fit_test_ball.stl");
