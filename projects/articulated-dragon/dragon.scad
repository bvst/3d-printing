// The whole dragon, printed as one job with the joints already assembled.
include <_dragon.scad>
only = -1;   // -1 = everything; 0..last = a single piece at its own origin (used by check_joints.py)
if (only >= 0) piece(only);
else for (i = [0 : last]) translate([pos(i), 0, 0]) piece(i);
