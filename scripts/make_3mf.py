#!/usr/bin/env python3
"""Build a PrusaSlicer project (.3mf) with printer, print and filament settings embedded.

Usage: make_3mf.py <part.stl> <project slicer.ini or -> <out.3mf>

The project's slicer.ini picks the material with a line '# material = pla|petg|tpu'
and may override any PrusaSlicer setting (perimeters = 3, fill_density = 30%, ...).
Two colours by layer: '# toolchange = <print_z>:<tool>' (tool 1 or 2, one line per change) switches
to that tool from the layer printed at <print_z> upward (like a tool-change tick in the preview slider).
'# extruder = <tool>' sets the tool the object starts on (default 1), as in the object list's Extruder column.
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
    material, overrides, toolchanges, extruder = "pla", {}, [], None
    if project_ini != "-" and os.path.exists(project_ini):
        m = re.search(r"^#\s*material\s*=\s*(\w+)", open(project_ini).read(), re.M)
        material = m[1].lower() if m else material
        e = re.search(r"^#\s*extruder\s*=\s*(\d)", open(project_ini).read(), re.M)
        extruder = int(e[1]) if e else None
        toolchanges = [(float(z), int(t)) for z, t in
                       re.findall(r"^#\s*toolchange\s*=\s*([\d.]+)\s*:\s*(\d)", open(project_ini).read(), re.M)]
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
                data = src.read(item.filename)
                if item.filename == "Metadata/Slic3r_PE_model.config" and extruder:
                    data = re.sub(rb'(<metadata type="object" key="name"[^>]*/>)',
                                  rb'\1\n  <metadata type="object" key="extruder" value="%d"/>' % extruder, data, count=1)
                if item.filename != "Metadata/Slic3r_PE.config":
                    dst.writestr(item, data)
            text = "; generated by PrusaSlicer 2.7.2 (settings injected by scripts/make_3mf.py)\n\n"
            text += "".join(f"; {k} = {cfg[k]}\n" for k in sorted(cfg))
            dst.writestr("Metadata/Slic3r_PE.config", text)
            if toolchanges:
                colours = cfg.get("extruder_colour", "").split(";")
                xml = '<?xml version="1.0" encoding="utf-8"?>\n<custom_gcodes_per_print_z>\n'
                for z, t in sorted(toolchanges):
                    c = colours[t - 1] if t - 1 < len(colours) else ""
                    xml += (f'<code print_z="{z:g}" type="2" extruder="{t}" color="{c}" extra="" '
                            f'gcode="tool_change"/>\n')
                xml += '<mode value="MultiAsSingle"/>\n</custom_gcodes_per_print_z>\n'
                dst.writestr("Metadata/Prusa_Slicer_custom_gcode_per_print_z.xml", xml)
    print(f"   3mf   : {os.path.relpath(out, ROOT)}  ({material.upper()}, {cfg['print_settings_id']}, "
          f"{cfg.get('perimeters')} walls, {cfg.get('fill_density')} infill)"
          + (f"\n   tool  : starts on T{extruder}" if extruder else "")
          + "".join(f"\n   tool  : T{t} from z={z:g}" for z, t in sorted(toolchanges)))

if __name__ == "__main__":
    main(*sys.argv[1:4])
