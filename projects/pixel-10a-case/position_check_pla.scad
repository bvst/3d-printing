// FAST check in PLA (~30-40 min): low open tray with the real outline, corners, button/port slots
// and camera/flash windows. The phone just drops in (no lip, extra clearance), so it shows
// POSITIONS, not how tight the TPU case will grip. See README.
include <case.scad>
fit_test  = true;
pla_check = true;
tpu_fit   = 0.35;   // rigid PLA needs a real gap per side
wall      = 1.6;
bumper    = 0;
