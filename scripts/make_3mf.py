#!/usr/bin/env python3
"""Build a PrusaSlicer project (.3mf) with printer, print and filament settings embedded.

Usage: make_3mf.py <part.stl> <project slicer.ini or -> <out.3mf>

The project's slicer.ini picks the material with a line '# material = pla|petg|tpu'
and may override any PrusaSlicer setting (perimeters = 3, fill_density = 30%, ...).
A line '# tool_change = 2.6:2, 6.0:1' switches to tool 2 from the layer whose top is at 2.6 mm
and back to tool 1 from 6.0 mm (same as right-click "+" -> Change extruder in PrusaSlicer).
A line '# start_tool = 2' makes the part start on tool 2 instead of tool 1.
The wipe tower (only printed when two tools are used) is placed 20 mm behind the part, or beside it
if there is no room; '# wipe_tower = 300,40' puts its front-left corner at that bed position instead.
Base settings come from slicer/xl_<material>.ini (flattened Prusa XL system presets).
"""
import json, os, re, subprocess, sys, tempfile, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BED_CENTER = "180,180"   # Prusa XL: 360 x 360

TYPES = json.load(open(os.path.join(ROOT, "slicer", "option_types.json")))["types"]
COMMA_VECTORS = {"coFloats", "coInts", "coBools", "coPercents", "coFloatsOrPercents", "coEnums"}
NOT_PER_TOOL = {"colorprint_heights", "gcode_substitutions", "post_process", "wiping_volumes_matrix",
                "thumbnails", "bed_custom_texture", "machine_max_acceleration_e"}

def fix_defaults(defaults, base):
    """Values only the local (older) PrusaSlicer supplied: give per-tool vectors one value per tool."""
    tools = len(base["nozzle_diameter"].split(","))
    out = {}
    for k, v in defaults.items():
        t = TYPES.get(k)
        if k in base or t is None:
            out[k] = v
        elif k == "wiping_volumes_matrix":
            out[k] = ",".join("0" if i // tools == i % tools else "140" for i in range(tools * tools))
        elif t in COMMA_VECTORS and k not in NOT_PER_TOOL and v and "," not in v:
            out[k] = ",".join([v] * tools)
        elif t == "coStrings" and k not in NOT_PER_TOOL and v and ";" not in v:
            out[k] = ";".join([v] * tools)
        else:
            out[k] = v
    return out

def validate(cfg):
    """Catch values current PrusaSlicer would reject when opening the 3MF."""
    tools = len(cfg["nozzle_diameter"].split(","))
    bad = []
    for k, v in cfg.items():
        t = TYPES[k]
        if t in ("coEnum", "coBool", "coInt", "coFloat", "coPercent") and ("," in v or ";" in v):
            bad.append(f"{k} ({t}) has several values: {v[:60]}")
        if t in COMMA_VECTORS and ";" in v:
            bad.append(f"{k} ({t}) must use ',' between values: {v[:60]}")
        if k.startswith("filament_") and t in COMMA_VECTORS and v and len(v.split(",")) != tools:
            bad.append(f"{k} needs {tools} values (one per tool): {v[:60]}")
    return bad

def tool_changes_xml(spec, colours):
    """'2.6:2, 6.0:1' -> PrusaSlicer's Metadata/Prusa_Slicer_custom_gcode_per_print_z.xml."""
    rows = []
    for item in spec.split(","):
        z, _, tool = item.strip().partition(":")
        tool = int(tool)
        colour = colours[tool - 1] if tool - 1 < len(colours) else ""
        rows.append(f'<code print_z="{float(z):g}" type="2" extruder="{tool}" color="{colour}" '
                    f'extra="" gcode="tool_change"/>')
    return ('<?xml version="1.0" encoding="utf-8"?>\n<custom_gcodes_per_print_z>\n' + "\n".join(rows)
            + '\n<mode value="MultiAsSingle"/>\n</custom_gcodes_per_print_z>\n')

TOWER_SIZE = (60, 40)   # wipe_tower_width x generous depth incl. brim/cone, at rotation 0
TOWER_GAP = 20

def wipe_tower_xml(stl, spec):
    """Front-left corner of the wipe tower: PrusaSlicer >= 2.9 keeps it in the 3MF, not in the config.
    Without this file it lands at (180, 140), i.e. under any part centred on the XL bed."""
    if spec:
        x, y = (float(v) for v in spec.split(","))
    else:
        import trimesh
        ex, ey = trimesh.load(stl, force="mesh").bounding_box.extents[:2]
        cx, cy = (float(v) for v in BED_CENTER.split(","))
        bed, edge = 2 * cx, 10
        if cy + ey / 2 + TOWER_GAP + TOWER_SIZE[1] <= bed - edge:      # behind
            x, y = cx - TOWER_SIZE[0] / 2, cy + ey / 2 + TOWER_GAP
        elif cx + ex / 2 + TOWER_GAP + TOWER_SIZE[0] <= bed - edge:    # right
            x, y = cx + ex / 2 + TOWER_GAP, cy - TOWER_SIZE[1] / 2
        else:
            sys.exit("no room for the wipe tower next to the part: set '# wipe_tower = x,y' in slicer.ini")
    return (x, y), ('<?xml version="1.0" encoding="utf-8"?>\n'
                    f'<wipe_tower_information bed_idx="0" position_x="{x:g}" position_y="{y:g}" rotation_deg="0"/>\n')

def read_ini(path):
    cfg = {}
    for line in open(path, encoding="utf-8"):
        line = line.rstrip("\n")
        if not line.strip() or line.lstrip().startswith(("#", ";")):
            continue
        k, _, v = line.partition(" =")
        cfg[k.strip()] = v[1:] if v.startswith(" ") else v
    return cfg

def main(stl, project_ini, out):
    material, overrides, tool_changes, start_tool, tower_spec = "pla", {}, None, None, None
    if project_ini != "-" and os.path.exists(project_ini):
        m = re.search(r"^#\s*material\s*=\s*(\w+)", open(project_ini).read(), re.M)
        material = m[1].lower() if m else material
        m = re.search(r"^#\s*tool_change\s*=\s*(.+)$", open(project_ini).read(), re.M)
        tool_changes = m[1].strip() if m else None
        m = re.search(r"^#\s*start_tool\s*=\s*(\d+)", open(project_ini).read(), re.M)
        start_tool = int(m[1]) if m else None
        m = re.search(r"^#\s*wipe_tower\s*=\s*([\d.]+\s*,\s*[\d.]+)", open(project_ini).read(), re.M)
        tower_spec = m[1] if m else None
        overrides = read_ini(project_ini)
    base_path = os.path.join(ROOT, "slicer", f"xl_{material}.ini")
    if not os.path.exists(base_path):
        sys.exit(f"unknown material '{material}' (no {base_path})")
    base = read_ini(base_path)

    with tempfile.TemporaryDirectory() as tmp:
        merged_path = os.path.join(tmp, "merged.ini")
        defaults_path = os.path.join(tmp, "defaults.ini")
        raw_3mf = os.path.join(tmp, "raw.3mf")
        with open(merged_path, "w") as f:
            for k, v in {**base, **overrides}.items():
                f.write(f"{k} = {v}\n")
        # Full key set (fills anything the presets leave out) and the geometry, placed on the bed.
        subprocess.run(["prusa-slicer", "--load", merged_path, "--save", defaults_path],
                       check=True, capture_output=True)
        subprocess.run(["prusa-slicer", "--export-3mf", "--center", BED_CENTER,
                        "-o", raw_3mf, stl], check=True, capture_output=True)
        defaults = read_ini(defaults_path)
        cfg = {**fix_defaults(defaults, base), **base, **overrides}
        cfg = {k: v for k, v in cfg.items() if k in TYPES}   # drop keys current PrusaSlicer doesn't know
        tools = len(cfg["nozzle_diameter"].split(","))
        for k, v in cfg.items():   # per-extruder printer options the vendor file gives once
            if TYPES[k] in COMMA_VECTORS and k not in NOT_PER_TOOL and not k.startswith("machine_max_") \
                    and v and "," not in v and k.startswith(("retract_", "wipe", "travel_", "deretract_")):
                cfg[k] = ",".join([v] * tools)

        problems = validate(cfg)
        if problems:
            sys.exit("invalid settings for PrusaSlicer:\n  " + "\n  ".join(problems))
        with zipfile.ZipFile(raw_3mf) as src, \
             zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as dst:
            for item in src.infolist():
                if item.filename == "Metadata/Slic3r_PE_model.config" and start_tool:
                    xml = src.read(item.filename).decode("utf-8").replace(
                        '<metadata type="object" key="name"',
                        f'<metadata type="object" key="extruder" value="{start_tool}"/>\n'
                        '  <metadata type="object" key="name"')
                    dst.writestr(item.filename, xml)
                elif item.filename != "Metadata/Slic3r_PE.config":
                    dst.writestr(item, src.read(item.filename))
            text = "; generated by PrusaSlicer 2.7.2 (settings injected by scripts/make_3mf.py)\n\n"
            text += "".join(f"; {k} = {cfg[k]}\n" for k in sorted(cfg))
            dst.writestr("Metadata/Slic3r_PE.config", text)
            tower_pos, tower_xml = wipe_tower_xml(stl, tower_spec)
            dst.writestr("Metadata/Prusa_Slicer_wipe_tower_information.xml", tower_xml)
            if tool_changes:
                dst.writestr("Metadata/Prusa_Slicer_custom_gcode_per_print_z.xml",
                             tool_changes_xml(tool_changes, cfg.get("extruder_colour", "").split(";")))
    print(f"   3mf   : {os.path.relpath(out, ROOT)}  ({material.upper()}, {cfg['print_settings_id']}, "
          f"{cfg.get('perimeters')} walls, {cfg.get('fill_density')} infill"
          + (f", starts on tool {start_tool}" if start_tool else "")
          + (f", tool changes {tool_changes}, wipe tower at {tower_pos[0]:g},{tower_pos[1]:g}" if tool_changes else "") + ")")

if __name__ == "__main__":
    main(*sys.argv[1:4])
