// Shared dimensions + modules for the lamp box and lid (included, not a part).
include <../../lib/common.scad>
include <_litho_dims.scad>

// ---- Measured ----
TEA_D     = 39.0;   // IKEA SKATGÅS LED tealight: 39 mm (product page) - verify with calipers
TEA_LED_H = 20.0;   // IKEA SKATGÅS is 21 mm tall, LED in the top (no flame bulb) - verify

// ---- Design ----
PW        = PANEL_W;      // lithophane panel width = height (from make_heightmap.py)
PT        = T_FRAME;      // panel frame thickness
G         = 3.0;          // how much of the panel's 6 mm frame each groove captures
WALL      = 2.4;          // side + back walls
FLOOR     = 2.4;
LIP_T     = 2.4;          // front frame in front of the panel
PLINTH    = 14.0;         // front band under the picture (carries the text)
R_BOX     = 3.0;          // rounded vertical edges
LID_T     = 5.0;          // lid plate (pocket for the panel top goes 3.4 into it)
LID_OVER  = 1.0;          // lid sticks out this much all round -> easy to lift
PLUG_H    = 3.0;          // locating rim under the lid
PED_WALL  = 2.4;          // wall of the tealight cup on the pedestal
CUP_DEPTH = 4.0;
CUP_CLEAR = 1.0;          // tealights vary: generous clearance in the cup
CABLE_D   = 8.0;          // back hole for a USB LED cable (optional light source)
TEXT      = "Paris 2018";
TEXT_FONT = "Liberation Serif:style=Italic";
TEXT_SIZE = 7.5;
TEXT_DEPTH = 0.8;

// ---- Derived ----
GROOVE_W  = PT + FIT_LOOSE;          // panel thickness direction
GROOVE_L  = PW + FIT_LOOSE;          // panel width direction
BW        = GROOVE_L + 2 * WALL;
PANEL_Y   = LIP_T + GROOVE_W / 2;    // panel mid-plane (y = 0 is the front face)
TEA_Y     = PANEL_Y + LIGHT_DIST_MM; // LED distance must match the light compensation
BD        = TEA_Y + TEA_D / 2 + CUP_CLEAR / 2 + PED_WALL + WALL;
Z0        = PLINTH - G;              // bottom edge of the panel
BH        = Z0 + PW - G;             // box top; panel sticks up G into the lid
CAV_X     = PW - 2 * G;              // window + cavity width
CAV_Y0    = LIP_T + GROOVE_W;        // cavity starts behind the groove
LED_Z     = Z0 + PW / 2;             // LED at the centre of the picture
PED_H     = LED_Z - FLOOR - TEA_LED_H + CUP_DEPTH;
PED_D     = TEA_D + CUP_CLEAR + 2 * PED_WALL;
eps = 0.01;

module box() {
    difference() {
        translate([-BW / 2, 0, 0]) rounded_box([BW, BD, BH], R_BOX);
        // cavity (open top), keep a rib behind the groove up to the plinth so the panel's
        // bottom edge is held front and back
        translate([-CAV_X / 2, CAV_Y0 + WALL, FLOOR]) cube([CAV_X, BD - CAV_Y0 - 2 * WALL, BH]);
        translate([-CAV_X / 2, CAV_Y0 - eps, PLINTH]) cube([CAV_X, WALL + 2 * eps, BH]);
        // U-groove for the panel, open at the top
        translate([-GROOVE_L / 2, LIP_T, Z0]) cube([GROOVE_L, GROOVE_W, BH]);
        // picture window in the front frame
        translate([-CAV_X / 2, -eps, PLINTH]) cube([CAV_X, LIP_T + 2 * eps, BH]);
        // tealight cup
        translate([0, TEA_Y, FLOOR + PED_H - CUP_DEPTH]) cylinder(d = TEA_D + CUP_CLEAR, h = CUP_DEPTH + eps);
        // cable hole (beside the pedestal)
        translate([CAV_X / 4, BD - WALL - eps, FLOOR + CABLE_D / 2 + 2]) rotate([-90, 0, 0]) hole(CABLE_D, WALL + 2 * eps);
        // engraved text in the plinth
        translate([0, TEXT_DEPTH - eps, PLINTH / 2]) rotate([90, 0, 0])
            linear_extrude(TEXT_DEPTH + eps)
                text(TEXT, size = TEXT_SIZE, font = TEXT_FONT, halign = "center", valign = "center");
    }
    // pedestal under the tealight
    difference() {
        translate([0, TEA_Y, FLOOR - eps]) cylinder(d = PED_D, h = PED_H + eps, $fn = 96);
        translate([0, TEA_Y, FLOOR + PED_H - CUP_DEPTH]) cylinder(d = TEA_D + CUP_CLEAR, h = CUP_DEPTH + eps, $fn = 96);
    }
}

// Lid in its assembled position (sits on z = BH).
module lid_assembled() {
    difference() {
        union() {
            translate([-BW / 2 - LID_OVER, -LID_OVER, BH])
                rounded_box([BW + 2 * LID_OVER, BD + 2 * LID_OVER, LID_T], R_BOX + LID_OVER);
            // locating rim inside the cavity
            translate([0, 0, BH - PLUG_H]) linear_extrude(PLUG_H + eps) difference() {
                translate([-CAV_X / 2 + FIT_LOOSE / 2, CAV_Y0 + WALL + FIT_LOOSE / 2])
                    square([CAV_X - FIT_LOOSE, BD - CAV_Y0 - 2 * WALL - FIT_LOOSE]);
                translate([-CAV_X / 2 + FIT_LOOSE / 2 + WALL, CAV_Y0 + WALL + FIT_LOOSE / 2 + WALL])
                    square([CAV_X - FIT_LOOSE - 2 * WALL, BD - CAV_Y0 - 4 * WALL - FIT_LOOSE]);
            }
        }
        // pocket for the top edge of the panel
        translate([-GROOVE_L / 2, LIP_T, BH - eps]) cube([GROOVE_L, GROOVE_W, G + FIT_LOOSE + eps]);
    }
}

echo(str("Box ", BW, " x ", BD, " x ", BH, " mm, pedestal ", PED_H, " mm"));
