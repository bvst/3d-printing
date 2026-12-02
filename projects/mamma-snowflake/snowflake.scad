// Family snowflake Christmas ornament: one arm per family member, "Mamma" in the heart at the centre.
// Two colours on the 2-tool XL: tool 1 = white (snowflake), tool 2 = red (hearts, names, back text).
// tools: white red
include <../../lib/common.scad>

// ---------- Content (edit these) -------------------------------
names       = ["Navn1", "Navn2", "Navn3", "Navn4", "Navn5", "Navn6"];  // PLACEHOLDER - one arm each, 4-8 works best
centre_text = "Mamma";
back_lines  = ["God jul", "2026"];   // red, inlaid flush in the back (bed side). [] = none

// ---------- Design choices ---------------------------------------
part       = "all";    // set by build.sh: "white" | "red" | "all"
font       = "Liberation Sans:style=Bold";
base_t     = 2.4;      // white snowflake plate
raise_t    = 0.8;      // red hearts/names on top (4 layers)
inlay_t    = 0.4;      // back text inlaid in the first 2 layers
arm_w      = 9;        // main arm width (holds the name)
text_r0    = 19;       // name starts here (outside the centre heart)
text_r1    = 41;       // name ends here
text_max   = 5.2;      // largest letter height on an arm
char_w     = 0.66;     // average glyph width / size for the bold font (sizes text to fit)
tip_r      = 50;       // centre of the heart at each arm tip
tip_w      = 12;       // width of that heart
heart_w    = 31;       // centre heart
rim        = 1.4;      // white rim around every red heart
spike_len  = 31;       // snowflake spikes between the arms
spike_w    = 3.6;
twig_at    = [0.45, 0.72];   // where the twigs split off a spike (fraction of its length)
twig_len   = [9, 6];
twig_w     = 2.8;
loop_d     = 9;        // hanging loop (outer) on the top arm
loop_hole  = 4.2;
edge_r     = 0.8;      // soften all outer corners

n = len(names);
function ang(i) = 90 + i * 360 / n;     // arm 0 points up (hanging loop there)

// Heart pointing +Y, centred on its bounding box, `w` wide.
module heart2d(w) {
    s = w / (1 + 1 / sqrt(2));
    h = s * (1.5 / sqrt(2) + 0.5);
    translate([0, -h / 2]) rotate(45) union() {
        square(s);
        translate([s / 2, s]) circle(d = s);
        translate([s, s / 2]) circle(d = s);
    }
}

module bar(r0, r1, w) translate([r0, -w / 2]) square([r1 - r0, w]);
module pointed_bar(len, w) hull() { translate([0, -w / 2]) square([len - w, w]); translate([len, 0]) circle(d = 0.1); }

// Outline of the white plate.
module plate2d() round2d(edge_r) union() {
    circle(d = heart_w * 0.75);
    offset(r = rim) heart2d(heart_w);
    for (i = [0 : n - 1]) rotate(ang(i)) {
        bar(0, tip_r, arm_w);
        translate([tip_r, 0]) rotate(-90) offset(r = rim) heart2d(tip_w);
        rotate(180 / n) {
            pointed_bar(spike_len, spike_w);
            for (k = [0 : len(twig_at) - 1], s = [-1, 1])
                translate([spike_len * twig_at[k], 0]) rotate(s * 50) pointed_bar(twig_len[k], twig_w);
        }
    }
    // hanging loop above the top heart
    translate([0, tip_r + tip_w / 2 + loop_d / 2 - 1]) circle(d = loop_d);
}
module loop_hole2d() translate([0, tip_r + tip_w / 2 + loop_d / 2 - 1]) circle(d = loop_hole);

// Name on arm i, reading left-to-right (arms on the left are turned around).
module name2d(i) {
    a = ang(i); len_ = text_r1 - text_r0;
    sz = min(text_max, len_ / (max(1, len(names[i])) * char_w));
    flip = cos(a) < -0.01 || (abs(cos(a)) <= 0.01 && sin(a) < 0);
    rotate(a) translate([(text_r0 + text_r1) / 2, 0]) rotate(flip ? 180 : 0)
        text(names[i], size = sz, font = font, halign = "center", valign = "center");
}

module centre_text2d()
    translate([0, heart_w * 0.06]) text(centre_text, size = heart_w * 0.17, font = font, halign = "center", valign = "center");

module back2d() {   // seen from the back -> mirrored in X
    lh = 6.5;
    mirror([1, 0]) for (k = [0 : len(back_lines) - 1])
        translate([0, heart_w * 0.08 + (len(back_lines) - 1) * lh / 2 - k * lh])
            text(back_lines[k], size = 4.2, font = font, halign = "center", valign = "center");
}

module red() {
    translate([0, 0, base_t]) linear_extrude(raise_t) {
        difference() { heart2d(heart_w); centre_text2d(); }
        for (i = [0 : n - 1]) {
            rotate(ang(i)) translate([tip_r, 0]) rotate(-90) heart2d(tip_w);
            name2d(i);
        }
    }
    if (len(back_lines) > 0) linear_extrude(inlay_t) back2d();
}

module white() {
    difference() {
        linear_extrude(base_t) difference() { plate2d(); loop_hole2d(); }
        if (len(back_lines) > 0) translate([0, 0, -0.01]) linear_extrude(inlay_t + 0.01) back2d();
    }
    translate([0, 0, base_t]) linear_extrude(raise_t) centre_text2d();
}

if (part == "white" || part == "all") color("white") white();
if (part == "red"   || part == "all") color("red")   red();
