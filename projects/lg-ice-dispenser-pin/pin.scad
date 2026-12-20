// Final pin (print in PETG). Values from the fit tests at the fridge:
//   size     : F = 50 % of the photo estimate fitted the round part (Dec 2026)
//   roll pin : 2.6 mm hole fitted best in splint_test (Dec 2026)
//   d_shrink : D end thinning, set from K (0) / L (0.2) / M (0.4) result
include <_pin.scad>

pin(s = 0.50, hole_abs = 2.6, d_shrink = 0);   // d_shrink: GUESS - verify with K/L/M
