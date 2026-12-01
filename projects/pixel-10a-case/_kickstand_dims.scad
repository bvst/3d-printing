// Shared by case.scad and kickstand.scad - change here, rebuild both.
ks_l       = 36;    // flap length (opens to this far from the back) -> ~35 deg lean in landscape
ks_w       = 50;    // flap width along the phone's long axis
ks_gap     = 0.35;  // gap between flap and TPU window
ks_t       = 3.2;   // flap thickness (back_t - 0.2, sits just below the back surface)
ks_x0      = -16;   // hinge edge position (X); flap extends toward +X
ks_stub_d  = 2.4;   // hinge pins (PLA)
ks_stub_len= 2.6;
ks_axis_z  = 0.2 + ks_t/2;
ks_snap_w  = 1.7;   // snap-in slot narrower than the pin -> it clicks in and stays
