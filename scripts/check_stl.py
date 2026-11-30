#!/usr/bin/env python3
"""Sanity-check an STL: watertight, size, volume, rough print estimates."""
import sys
import trimesh

PLA_DENSITY = 1.24  # g/cm^3

for path in sys.argv[1:]:
    m = trimesh.load(path, force="mesh")
    ext = m.bounding_box.extents
    vol_cm3 = m.volume / 1000 if m.is_volume else float("nan")
    print(f"   size  : {ext[0]:.1f} x {ext[1]:.1f} x {ext[2]:.1f} mm")
    print(f"   solid : {'yes' if m.is_watertight else 'NO - mesh has holes, fix before printing'}")
    print(f"   volume: {vol_cm3:.2f} cm3  (~{vol_cm3 * PLA_DENSITY:.0f} g PLA if 100% solid)")
    if max(ext) > 360:
        print("   WARN  : larger than 360 mm - does not fit the Prusa XL, split the part")
    if not m.is_watertight:
        sys.exit(1)
