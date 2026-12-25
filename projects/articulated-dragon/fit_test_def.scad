// Round 2: stronger lock and 30 degree bend, three clearances. D = 0.4, E = 0.45, F = 0.5 mm per side.
// The letter sits on the socket it belongs to. Uses the dragon's smallest (weakest) joint size.
include <_dragon.scad>
R = rear(last - 1);
gaps = [0.4, 0.45, 0.5];
p = joint_pitch(R, R);
for (i = [0 : 2]) translate([-i * p, 0, 0]) body(R, R, 25, g = gaps[i], spike = false, tag = chr(68 + i));
translate([-3 * p, 0, 0]) tail(R);
