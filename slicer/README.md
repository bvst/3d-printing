# PrusaSlicer settings

`xl_pla.ini`, `xl_petg.ini`, `xl_tpu.ini` are Prusa's own system presets, flattened into one file each:

| Part     | Preset |
|----------|--------|
| Printer  | Original Prusa XL - 2T Input Shaper 0.4 nozzle (both heads get the same filament settings; parts use tool 1) |
| Print    | 0.20mm STRUCTURAL @XLIS 0.4 (strong, for functional parts) |
| Filament | Generic PLA @XLIS / Generic PETG @XL / Generic FLEX @XL (TPU) |

`scripts/build.sh` uses them, plus the project's `slicer.ini` overrides, to write `out/<part>.3mf`.
Open that file in PrusaSlicer → everything is already selected → **Slice** → **Send/Export**.
Overrides show as "(modified)" in PrusaSlicer; that is expected.

Refresh after Prusa updates its profiles:
```
git clone --depth 1 https://github.com/prusa3d/PrusaSlicer-settings-prusa-fff /tmp/p
python3 slicer/resolve_presets.py /tmp/p/PrusaResearch/<newest>.ini slicer
```
Other printer variant (1T/5T/XL+)? Change `PRINTER` and `TOOLS` in `resolve_presets.py` and re-run.
