#!/usr/bin/env python3
"""Build a PrusaSlicer project (.3mf) with printer, print and filament settings embedded.

Usage: make_3mf.py <part.stl> <project slicer.ini or -> <out.3mf>
       make_3mf.py <a.stl@2,b.stl@1,...> <ini> <out.3mf>   one object, each STL a part on that tool

The project's slicer.ini picks the material with a line '# material = pla|petg|tpu'
and may override any PrusaSlicer setting (perimeters = 3, fill_density = 30%, ...).
Two colours by layer: '# toolchange = <print_z>:<tool>' (tool 1 or 2, one line per change) switches
to that tool from the layer printed at <print_z> upward (like a tool-change tick in the preview slider).
'# extruder = <tool>' sets the tool the object starts on (default 1), as in the object list's Extruder column.
Base settings come from slicer/xl_<material>.ini (flattened Prusa XL system presets).
"""
import json, os, re, subprocess, sys, tempfile, zipfile
from xml.sax.saxutils import escape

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

def multipart_model(parts):
    """3dmodel.model + Slic3r_PE_model.config for ONE object whose parts (volumes) use given tools.
    Part coordinates are kept as modelled (they line up); the object is centred on the bed."""
    import numpy as np, trimesh
    meshes = [(os.path.basename(p), trimesh.load(p, force="mesh"), t) for p, t in parts]
    allv = np.vstack([m.vertices for _, m, _ in meshes])
    lo, hi = allv.min(0), allv.max(0)
    shift = np.array([-(lo[0] + hi[0]) / 2, -(lo[1] + hi[1]) / 2, -lo[2]])
    bx, by = (float(v) for v in BED_CENTER.split(","))
    verts, tris, vols, off, tri0 = [], [], [], 0, 0
    for name, m, tool in meshes:
        verts += [f'     <vertex x="{x:.6f}" y="{y:.6f}" z="{z:.6f}"/>' for x, y, z in m.vertices + shift]
        tris += [f'     <triangle v1="{a + off}" v2="{b + off}" v3="{c + off}"/>' for a, b, c in m.faces]
        vols.append((name, tool, tri0, tri0 + len(m.faces) - 1))
        off += len(m.vertices); tri0 += len(m.faces)
    model = ('<?xml version="1.0" encoding="UTF-8"?>\n<model unit="millimeter" xml:lang="en-US" '
             'xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
             'xmlns:slic3rpe="http://schemas.slic3r.org/3mf/2017/06">\n'
             ' <metadata name="slic3rpe:Version3mf">1</metadata>\n <resources>\n  <object id="1" type="model">\n'
             '   <mesh>\n    <vertices>\n' + "\n".join(verts) + '\n    </vertices>\n    <triangles>\n'
             + "\n".join(tris) + '\n    </triangles>\n   </mesh>\n  </object>\n </resources>\n <build>\n'
             f'  <item objectid="1" transform="1 0 0 0 1 0 0 0 1 {bx:g} {by:g} 0" printable="1"/>\n'
             ' </build>\n</model>\n')
    obj = os.path.splitext(meshes[0][0])[0].rsplit("_", 1)[0]
    cfg = ('<?xml version="1.0" encoding="UTF-8"?>\n<config>\n <object id="1" instances_count="1">\n'
           f'  <metadata type="object" key="name" value="{escape(obj)}"/>\n'
           f'  <metadata type="object" key="extruder" value="{vols[0][1]}"/>\n')
    for name, tool, first, last in vols:
        cfg += (f'  <volume firstid="{first}" lastid="{last}">\n'
                f'   <metadata type="volume" key="name" value="{escape(name)}"/>\n'
                '   <metadata type="volume" key="volume_type" value="ModelPart"/>\n'
                '   <metadata type="volume" key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>\n'
                f'   <metadata type="volume" key="extruder" value="{tool}"/>\n'
                '   <mesh edges_fixed="0" degenerate_facets="0" facets_removed="0" facets_reversed="0" backwards_edges="0"/>\n'
                '  </volume>\n')
    cfg += ' </object>\n</config>\n'
    return model, cfg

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
    parts = [(p.rsplit("@", 1)[0], int(p.rsplit("@", 1)[1])) if "@" in p else (p, 1) for p in stl.split(",")]
    multipart = len(parts) > 1 or "@" in stl
    stl = parts[0][0]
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
                if multipart and item.filename in ("3D/3dmodel.model", "Metadata/Slic3r_PE_model.config"):
                    continue
                if item.filename != "Metadata/Slic3r_PE.config":
                    dst.writestr(item, data)
            if multipart:
                model, mcfg = multipart_model(parts)
                dst.writestr("3D/3dmodel.model", model)
                dst.writestr("Metadata/Slic3r_PE_model.config", mcfg)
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
          + ("".join(f"\n   part  : {os.path.basename(p)} on T{t}" for p, t in parts) if multipart else "")
          + "".join(f"\n   tool  : T{t} from z={z:g}" for z, t in sorted(toolchanges)))

if __name__ == "__main__":
    main(*sys.argv[1:4])
