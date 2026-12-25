// Short chain with three joint clearances. A = 0.3, B = 0.4, C = 0.5 mm per side.
// The letter sits on the socket it belongs to.
include <_dragon.scad>
R = 5.4;                     // mid-size joint
gaps = [0.3, 0.4, 0.5];
p = pitch(R, R);
for (i = [0 : 2]) translate([-i * p, 0, 0]) body(R, R, 25, g = gaps[i], spike = false, tag = chr(65 + i));
translate([-3 * p, 0, 0]) tail(R);
