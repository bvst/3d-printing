// Preview only (not a part): everything in place. Render with F5 / --preview.
include <_lamp.scad>
color("white") box();
color("white", 0.9) lid_assembled();
// LED tealight (stand-in)
color("gold") translate([0, TEA_Y, FLOOR + PED_H - CUP_DEPTH]) {
    cylinder(d = TEA_D, h = 16);
    translate([0, 0, TEA_LED_H]) scale([1, 1, 1.6]) sphere(d = 10);
}
// panel: flat side towards the viewer (front, -Y)
color("ivory") translate([0, PANEL_Y - PT / 2, Z0]) mirror([0, 1, 0])
    translate([-(PANEL_N - 1) * PIX_MM / 2, 0, 0]) rotate([90, 0, 0])
        scale([PIX_MM, PIX_MM, T_FRAME / 100]) surface(file = "heightmap.png");
