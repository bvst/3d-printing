// PETG: the three axles and four elbow/knee rivets. Lying on their flats - do not rotate.
include <_parts.scad>
translate([0, 0, 0]) shoulder_rod();
translate([0, 10, 0]) hip_rod();
translate([0, 20, 0]) nose_rod();
for (i = [0 : 3]) translate([-40 + i * 21, 31, 0]) rivet();
