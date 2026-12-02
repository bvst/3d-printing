#!/usr/bin/env python3
"""Build a PrusaSlicer project (.3mf) with printer, print and filament settings embedded.

Usage: make_3mf.py <project slicer.ini or -> <out.3mf> <part.stl> [part2.stl ...]

One STL: a normal single-tool object. Several STLs: ONE object with one part per STL, part k printed
by tool k (two colours / two materials). The STLs must share coordinates (rendered from the same .scad).
A colour name at the end of a part's file name (case_white.stl, case_red.stl) sets that tool's colour.

The project's slicer.ini picks the material with a line '# material = pla|petg|tpu'
and may override any PrusaSlicer setting (perimeters = 3, fill_density = 30%, ...).
Base settings come from slicer/xl_<material>.ini (flattened Prusa XL system presets).
"""
import json, os, re, subprocess, sys, tempfile, zipfile
from xml.sax.saxutils import quoteattr

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BED_CENTER = "180,180"   # Prusa XL: 360 x 360
COLOURS = {"white": "#F2F2F2", "red": "#C8102E", "black": "#262626", "blue": "#1F4FBF"}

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

def multipart_model(stls):
    """3dmodel.model + Slic3r_PE_model.config for one object whose part k goes to tool k."""
    import numpy as np, trimesh
    meshes = [trimesh.load(p, force="mesh") for p in stls]
    lo = np.min([m.bounds[0] for m in meshes], axis=0)
    hi = np.max([m.bounds[1] for m in meshes], axis=0)
    shift = np.array([-(lo[0] + hi[0]) / 2, -(lo[1] + hi[1]) / 2, -lo[2]])
    verts, tris, vols, nv, nt = [], [], [], 0, 0
    for k, (path, m) in enumerate(zip(stls, meshes)):
        verts += [f'     <vertex x="{x:.5f}" y="{y:.5f}" z="{z:.5f}"/>\n' for x, y, z in m.vertices + shift]
        tris += [f'     <triangle v1="{a + nv}" v2="{b + nv}" v3="{c + nv}"/>\n' for a, b, c in m.faces]
        name = quoteattr(os.path.basename(path))
        vols.append(f'  <volume firstid="{nt}" lastid="{nt + len(m.faces) - 1}">\n'
                    f'   <metadata type="volume" key="name" value={name}/>\n'
                    f'   <metadata type="volume" key="volume_type" value="ModelPart"/>\n'
                    f'   <metadata type="volume" key="extruder" value="{k + 1}"/>\n'
                    f'   <metadata type="volume" key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>\n'
                    f'  </volume>\n')
        nv += len(m.vertices); nt += len(m.faces)
    cx, cy = (float(v) for v in BED_CENTER.split(","))
    obj = quoteattr(os.path.splitext(os.path.basename(stls[0]))[0].rsplit("_", 1)[0])
    model = ('<?xml version="1.0" encoding="UTF-8"?>\n'
             '<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02"'
             ' xmlns:slic3rpe="http://schemas.slic3r.org/3mf/2017/06">\n'
             ' <metadata name="slic3rpe:Version3mf">1</metadata>\n <resources>\n  <object id="1" type="model">\n'
             '   <mesh>\n    <vertices>\n' + "".join(verts) + '    </vertices>\n    <triangles>\n' + "".join(tris) +
             '    </triangles>\n   </mesh>\n  </object>\n </resources>\n <build>\n'
             f'  <item objectid="1" transform="1 0 0 0 1 0 0 0 1 {cx} {cy} 0" printable="1"/>\n </build>\n</model>\n')
    config = ('<?xml version="1.0" encoding="UTF-8"?>\n<config>\n <object id="1" instances_count="1">\n'
              f'  <metadata type="object" key="name" value={obj}/>\n'
              '  <metadata type="object" key="extruder" value="1"/>\n' + "".join(vols) + ' </object>\n</config>\n')
    return model, config

def part_colours(stls, cfg):
    """Tool colours from a colour word at the end of each part's file name."""
    for key, sep in (("extruder_colour", ";"), ("filament_colour", ";")):
        vals = cfg[key].split(sep)
        for k, p in enumerate(stls):
            word = os.path.splitext(os.path.basename(p))[0].rsplit("_", 1)[-1].lower()
            if word in COLOURS and k < len(vals):
                vals[k] = COLOURS[word]
        cfg[key] = sep.join(vals)

def main(project_ini, out, *stls):
    stl = stls[0]
    material, overrides = "pla", {}
    if project_ini != "-" and os.path.exists(project_ini):
        m = re.search(r"^#\s*material\s*=\s*(\w+)", open(project_ini).read(), re.M)
        material = m[1].lower() if m else material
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

        if len(stls) > 1:
            if len(stls) > tools:
                sys.exit(f"{len(stls)} parts but the printer has {tools} tools")
            part_colours(stls, cfg)
        problems = validate(cfg)
        if problems:
            sys.exit("invalid settings for PrusaSlicer:\n  " + "\n  ".join(problems))
        with zipfile.ZipFile(raw_3mf) as src, \
             zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as dst:
            replace = {"Metadata/Slic3r_PE.config"}
            if len(stls) > 1:
                model, config = multipart_model(stls)
                dst.writestr("3D/3dmodel.model", model)
                dst.writestr("Metadata/Slic3r_PE_model.config", config)
                replace |= {"3D/3dmodel.model", "Metadata/Slic3r_PE_model.config"}
            for item in src.infolist():
                if item.filename not in replace:
                    dst.writestr(item, src.read(item.filename))
            text = "; generated by PrusaSlicer 2.7.2 (settings injected by scripts/make_3mf.py)\n\n"
            text += "".join(f"; {k} = {cfg[k]}\n" for k in sorted(cfg))
            dst.writestr("Metadata/Slic3r_PE.config", text)
    parts = "" if len(stls) == 1 else ", " + " + ".join(
        f"T{k + 1}={os.path.splitext(os.path.basename(p))[0].rsplit('_', 1)[-1]}" for k, p in enumerate(stls))
    print(f"   3mf   : {os.path.relpath(out, ROOT)}  ({material.upper()}, {cfg['print_settings_id']}, "
          f"{cfg.get('perimeters')} walls, {cfg.get('fill_density')} infill{parts})")

if __name__ == "__main__":
    if len(sys.argv) < 4:
        sys.exit(__doc__)
    main(*sys.argv[1:])
