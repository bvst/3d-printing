// Measuring template: same footprint as the cover. Slide in from the front until it
// touches the wall, left pipe in the narrow slot. Print first.
include <_part.scad>
// Frozen at the values it was printed with (2026-12-23).
pipe_cc = 36; hole_w = 57; overlap_x = 11.5;
t        = 1.6;
engrave  = 0.6;
x_left   = -pipe_cc/2;
snug_w   = pipe_d + 1;
slot_end = 37;           // slots reach this far from the wall
cc_min   = 32; cc_max = 40;
y_min    = 20; y_max  = 35;
wide_a   = x_left + cc_min - pipe_d/2 - 1;
wide_b   = x_left + cc_max + pipe_d/2 + 1.5;
tick_w   = 0.5;

module label(s) text(s, size = 4, font = "DejaVu Sans:style=Bold", halign = "center", valign = "center");

difference() {
    linear_extrude(t) difference() {
        outline(cap_w, cap_d);
        translate([x_left, 0]) slot(snug_w, slot_end - snug_w/2);
        translate([wide_a, -slot_end]) square([wide_b - wide_a, slot_end + 1]);
    }
    translate([0, 0, t - engrave]) linear_extrude(engrave + 1) {
        // distance from wall, read at the front of the left pipe
        for (y = [y_min:y_max]) let (l = y % 5 == 0 ? 4 : 2)
            translate([x_left + snug_w/2 - 0.01, -y - tick_w/2]) square([l, tick_w]);
        for (y = [y_min:5:y_max]) translate([x_left + snug_w/2 + 8.5, -y]) label(str(y));
        // centre distance, read at the right edge of the right pipe
        for (c = [cc_min:cc_max]) let (l = c % 4 == 0 ? 4 : 2)
            translate([x_left + c + pipe_d/2 - tick_w/2, -slot_end - l]) square([tick_w, l + 0.01]);
        let (c = 36) translate([x_left + c + pipe_d/2, -slot_end - 7.5]) label(str(c));
    }
}
