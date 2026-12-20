// Roll pin test: push the steel roll pin (splint) through each hole. Pick the smallest hole
// it goes through by hand with a firm push. Holes are the real printed size (HOLE_COMP added).
include <../../lib/common.scad>

holes = [2.2, 2.4, 2.6, 2.8, 3.0, 3.2];
t     = 4;      // about the wall it passes through in the pin
pitch = 8;
font  = "DejaVu Sans:style=Bold";
engrave = 0.6;

difference() {
    rounded_box([len(holes) * pitch + 4, 16, t], r = 2);
    for (i = [0 : len(holes) - 1]) {
        translate([2 + pitch/2 + i*pitch, 11, -1]) hole(holes[i], t + 2);
        translate([2 + pitch/2 + i*pitch, 2.5, t - engrave]) linear_extrude(engrave + 0.01)
            text(str(holes[i]), size = 2.6, font = font, halign = "center");
    }
}
