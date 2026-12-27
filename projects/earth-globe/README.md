# Earth globe with real relief

**Type:** replica
**Status:** ready for fit test (nothing printed yet)
**Material:** PLA, Clas Ohlson Orange (38-7986-9)      **Printer:** Prusa XL+ 2T HF0.4

![Preview](out/globe.png)

## Goal
A 200 mm globe with the Earth's real shape: mountains, ocean floor and trenches, on a stand tilted 23.4°.
Scale about 1 : 64 million.

## What is real and what is adjusted
| Feature | On the globe |
|---------|--------------|
| Flattened at the poles (WGS84) | True scale: 0.67 mm less from pole to pole than across the equator |
| Heights and depths (NOAA ETOPO 2022, ice surface) | **Exaggerated 30x** (`RELIEF_X`), the same everywhere. At true scale Everest would be 0.14 mm |
| Coastline | Sea is lowered an extra 0.4 mm (`COAST_STEP`), otherwise shallow seas look like land |
| Detail | Averages over 0.25° (28 km at the equator, 0.44 mm), so single peaks are lower than in reality: the Everest area is about 2.6 mm high, the Mariana Trench about 4.1 mm deep |
| Geoid (gravity "potato" shape, +-100 m) | Left out: under 0.05 mm even at 30x |

## Parts and print settings
Open `out/<part>.3mf` in PrusaSlicer. All parts: **Clas Ohlson PLA (220 C), satin sheet, no supports**.

| Part | Orientation | Time | Filament |
|------|-------------|------|----------|
| `fit_test` | as placed | 31 min | 12 g |
| `globe_north` | cut face down | 9 h 19 min | 177 g |
| `globe_south` | cut face down (south pole up) | 10 h 6 min | 203 g |
| `stand` | base down | 2 h 10 min | 78 g |
| `pins` (3 + 1 spare) | lying | 6 min | 2 g |

Times are estimates, add about 5 min start sequence each. Halves: 3 walls, lightning infill. The south half has
three hairline slots inside: the slicer turns them into ribs that carry the post hole. Do not "repair" them away.

## Assembly
1. Print `fit_test` first: the dowel should slide into the small hole, the post stub should turn in the big one.
   Too tight or loose: change `DOWEL_FIT` / `POST_FIT` in `_dims.scad` and rebuild.
2. Put three dowels in the south half and try the north half dry. The spacing is uneven, so it only fits one way.
3. Glue the cut faces (superglue or epoxy), keep glue 3 mm from the edge.
4. Set the globe on the post. It lifts off and turns by hand.

## Rebuild
```
pip install numpy trimesh manifold3d pyvista pillow     # pyvista + pillow: preview only
scripts/build.sh projects/earth-globe                   # stand, pins, fit_test
python3 projects/earth-globe/build_globe.py             # the two halves + out/globe.png
```
Size, relief and tilt are in `_dims.scad`. The height data is in `data/earth_relief.npz`
(made by `fetch_data.py`, only needed again for another resolution).

Data: NOAA National Centers for Environmental Information, 2022: ETOPO 2022 15 Arc-Second Global Relief Model,
doi:10.25921/fd45-gt74 (public domain; the 60 arc-second version is used).

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
