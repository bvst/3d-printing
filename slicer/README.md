# PrusaSlicer settings

`xl_pla.ini`, `xl_petg.ini`, `xl_tpu.ini` are Prusa's own system presets, flattened into one file each:

| Part     | Preset |
|----------|--------|
| Printer  | Prusa XL+ 2T HF0.4 nozzle (both heads get the same filament settings; parts use tool 1) |
| Print    | 0.20mm Balanced ★ @XL+ HF0.4 (Prusa default for XL+) |
| Filament | Generic PLA @XL+ HF0.4 / Generic PETG @XL+ HF0.4 / Generic FLEX @XL+ (TPU) |

`scripts/build.sh` uses them, plus the project's `slicer.ini` overrides, to write `out/<part>.3mf`.
Open that file in PrusaSlicer → everything is already selected → **Slice** → **Send/Export**.
Overrides show as "(modified)" in PrusaSlicer; that is expected.

Two colours by height: a line `# tool_change = 2.6:2, 6.0:1` in the project's slicer.ini embeds
"Change extruder" at those layer heights (tool 2 from the layer topping at 2.6 mm, tool 1 again from 6.0).
`# start_tool = 2` starts the part on tool 2. The wipe tower is placed 20 mm behind the part automatically
(`# wipe_tower = x,y` overrides; PrusaSlicer >= 2.9 reads it from `Metadata/Prusa_Slicer_wipe_tower_information.xml`).
Set `extruder_colour` / `filament_colour` (`#hex;#hex`) so the preview shows the real colours.

Refresh after Prusa updates its profiles:
```
git clone --depth 1 https://github.com/prusa3d/PrusaSlicer-settings-prusa-fff /tmp/p
python3 slicer/resolve_presets.py /tmp/p/PrusaResearch/<newest>.ini slicer
```
Other printer variant (1T/5T/XL+)? Change `PRINTER` and `TOOLS` in `resolve_presets.py` and re-run.

## Option types (XL 2T)
On a two-tool printer every filament setting needs one value per tool. How values are joined
depends on the option type (numbers/bools/enums `,`, strings `;`, scalars once), taken from
PrusaSlicer's own source and stored in `option_types.json`. `scripts/make_3mf.py` validates the
result and refuses to write a 3MF that PrusaSlicer would reject.
To refresh: `git show version_<x.y.z>:src/libslic3r/PrintConfig.cpp` from the PrusaSlicer repo,
re-extract `add(...)`/`add_nullable(...)` types (see git history of this file).
