// Final pin (print in PETG). Values from the fit tests at the fridge:
//   size     : F = 50 % of the photo estimate fitted the round part (Dec 2026)
//   roll pin : 2.6 mm hole fitted best in splint_test (Dec 2026)
//   d_shrink : 0.4 = M fitted the block (Dec 2026, old superglue still in the hole)
include <_pin.scad>

pin(s = 0.50, hole_abs = 2.6, d_shrink = 0.4);   // = test pin M, fitted the block (glue still in it)
