// Not a part (leading "_"): shows the holder on a tray table with the phone, for the README.
use <holder.scad>
include <../../lib/common.scad>
tray_t = 28; tongue_t = 1.8; leg_t = 3; leg_len = 55; ledge_t = 4; width = 60;
rotate([90, 0, 0]) {   // stand it up: Y up, extrude toward the viewer
    color("#e08a2e") holder();
    // seat back (grey) and folded tray table (light grey), 200 mm wide
    color("#888") translate([-20, -160, -70]) cube([20, 260, 200]);
    color("#ccc") translate([tongue_t + 0.2, -150, -70]) cube([tray_t - 0.4, 150, 200]);
    // phone in its case, landscape, leaning on the front leg
    color("#333", 0.35) translate([tongue_t + tray_t + leg_t + 0.5, -leg_len, width/2 - 81])
        cube([13.6, 77, 162]);
}
