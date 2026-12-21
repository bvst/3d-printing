#!/usr/bin/env python3
"""Print-time and filament estimate for a 3MF made by build.sh.

Usage: estimate_time.py projects/<name>/out/<part>.3mf [...]

The 3MF's start/end G-code uses macros newer than the PrusaSlicer installed here, so the
G-code templates are replaced by a harmless 'G92 E0' before slicing. The estimate therefore
excludes the printer's start sequence (heating, calibration): add about 5 minutes.
The STL next to the 3MF (same name) is what gets sliced.
"""
import os, re, subprocess, sys, tempfile, zipfile

SINGLE = {"start_gcode", "end_gcode", "before_layer_gcode", "layer_gcode", "toolchange_gcode",
          "between_objects_gcode", "color_change_gcode", "pause_print_gcode", "template_custom_gcode"}
PER_TOOL = {"start_filament_gcode", "end_filament_gcode"}

def estimate(path_3mf):
    cfg = zipfile.ZipFile(path_3mf).read("Metadata/Slic3r_PE.config").decode()
    tools = 2
    lines = []
    for line in cfg.splitlines():
        m = re.match(r"^; (\w+) = (.*)$", line)
        if not m:
            continue
        k, v = m.groups()
        if k == "nozzle_diameter":
            tools = len(v.split(","))
        if k in SINGLE:
            v = "G92 E0"
        elif k in PER_TOOL:
            v = ";".join(['"G92 E0"'] * tools)
        elif k == "binary_gcode":
            v = "0"
        lines.append(f"{k} = {v}")
    stl = os.path.splitext(path_3mf)[0] + ".stl"
    with tempfile.TemporaryDirectory() as tmp:
        ini, gcode = os.path.join(tmp, "c.ini"), os.path.join(tmp, "o.gcode")
        open(ini, "w").write("\n".join(lines) + "\n")
        r = subprocess.run(["prusa-slicer", "--export-gcode", "--load", ini, "--center", "180,180",
                            "-o", gcode, stl], capture_output=True, text=True)
        if r.returncode:
            return f"slicing failed: {(r.stderr or r.stdout).strip().splitlines()[:3]}"
        text = open(gcode, errors="ignore").read()
    t = re.search(r"estimated printing time \(normal mode\) = (.*)", text)
    g = re.search(r"filament used \[g\] = ([\d.]+)", text)
    return f"{t[1] if t else '?'}  |  {g[1] if g else '?'} g  (+ ~5 min start sequence)"

if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    for p in sys.argv[1:]:
        print(f"{os.path.basename(p)}: {estimate(p)}")
