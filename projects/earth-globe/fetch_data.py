#!/usr/bin/env python3
"""Make data/earth_relief.npz from NOAA ETOPO 2022 (60 arc-second, ice surface, public domain).

Only needed to change the resolution; the result is committed. Needs numpy + rasterio.
Download first (450 MB):
  https://www.ngdc.noaa.gov/mgg/global/relief/ETOPO2022/data/60s/60s_surface_elev_gtif/ETOPO_2022_v1_60s_N90W180_surface.tif
Usage: fetch_data.py <that file.tif>
"""
import os, sys
import numpy as np, rasterio

BLOCK = 15   # 15 x 1' = 0.25 degrees = 0.44 mm on a 200 mm globe, about one nozzle width
z = rasterio.open(sys.argv[1]).read(1)
assert z.shape == (10800, 21600) and z.min() > -12000 and z.max() < 9000
b = z.reshape(10800 // BLOCK, BLOCK, 21600 // BLOCK, BLOCK)
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data", "earth_relief.npz")
np.savez_compressed(out, elev_m=np.round(b.mean((1, 3))).astype("i2"),
                    land_pct=np.round((b > 0).mean((1, 3)) * 100).astype("u1"))
print(out, "raw", z.min(), z.max(), "averaged", b.mean((1, 3)).min(), b.mean((1, 3)).max())
