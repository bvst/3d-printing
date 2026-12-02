// Lid: holds the top edge of the panel and closes the box. Printed upside down (top face on
// the sheet), no supports. Dimensions: _lamp.scad.
include <_lamp.scad>
translate([0, 0, BH + LID_T]) rotate([180, 0, 0]) lid_assembled();
