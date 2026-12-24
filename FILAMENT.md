# Filament on hand

Update this list when a spool is bought or used up.

| Material | Colour | Brand | Art. no. | Spools | Added |
|----------|--------|-------|----------|--------|-------|
| PLA  | Transparent   | Clas Ohlson Universal | 38-7986-7 | 1 | 2026-12-24 |
| PLA  | Orange        | Clas Ohlson Universal | 38-7986-9 | 1 | 2026-12-24 |
| PLA  | Yellow        | Clas Ohlson Universal | 38-7986-8 | 1 | 2026-12-24 |
| PLA  | Red           | Clas Ohlson Universal | 38-7986-3 | 1 | 2026-12-24 |
| PLA  | Galaxy Purple | Clas Ohlson Universal | 39-2660   | 1 | 2026-12-24 |
| PETG | Green         | Clas Ohlson Universal | 38-9247-5 | 1 | 2026-12-24 |

Spools from before this list was started (PLA, PETG, TPU) are filaments from Prusa. Colours and number of
spools are not registered yet.

## Clas Ohlson Universal: data from the label
- 1.75 mm, 340 m per spool, 1 kg (weight from clasohlson.com; made by Flashforge).
- Spool 200 x 65 mm, inside diameter 52.8 mm.

## Slicer settings
| Filament | Nozzle, from the box | Nozzle we use | Bed (not on the box) | Max flow |
|----------|----------------------|---------------|----------------------|----------|
| Clas Ohlson PLA  | 190-220 C | 220 C | 60 C | 15 mm3/s (guess) |
| Clas Ohlson PETG | 220-245 C | 245 C | 80 C | 12 mm3/s (guess) |
| Generic PLA preset  | - | 230 C first layer, then 225 C | 60 C | 21 mm3/s |
| Generic PETG preset | - | 250 C | 80 C | 18 mm3/s |

Generic is the default. For Clas Ohlson spools put `# filament = clas-ohlson` in the project's `slicer.ini` and
rebuild. Not yet test printed: note any changes that were needed here.
