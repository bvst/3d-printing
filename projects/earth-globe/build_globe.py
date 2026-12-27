#!/usr/bin/env python3
"""Build the two globe halves: out/globe_north and out/globe_south (.stl, .3mf).

Usage: build_globe.py            Needs numpy, trimesh, manifold3d; pyvista only for the preview PNG.
Python and not OpenSCAD because OpenSCAD can't cut holes in a mesh this detailed in reasonable time.
Dimensions come from _dims.scad. Row 0 of the data is the north pole, column 0 is 180 W.
"""
import os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
import numpy as np, trimesh
from manifold3d import Error, Manifold, Mesh

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPTS = os.path.join(HERE, "..", "..", "scripts")
D = {k: float(v) for k, v in re.findall(r"^(\w+)\s*=\s*([\d.]+);", open(os.path.join(HERE, "_dims.scad")).read(), re.M)}
SIMPLIFY = 0.04      # mm, largest surface change when merging triangles
RIB_START = 1.6      # mm of wall between the post hole and a rib slot: thin, so their walls fuse
RIB_Z0 = 1.5         # mm, slots start above the bottom layers

A = D["GLOBE_D"] / 2
MM_PER_M = A / D["EARTH_A_M"]
B = D["EARTH_B_M"] * MM_PER_M
E2 = 1 - (B / A) ** 2

def load_height():
    d = np.load(os.path.join(HERE, "data", "earth_relief.npz"))
    return d["elev_m"] * MM_PER_M * D["RELIEF_X"] - D["COAST_STEP"] * (1 - d["land_pct"] / 100.0)

def surface(lat, lon, h):
    """Ellipsoid point (geodetic latitude) moved h mm along the surface normal."""
    n = A / np.sqrt(1 - E2 * np.sin(lat) ** 2)
    return np.stack([(n + h) * np.cos(lat) * np.cos(lon), (n + h) * np.cos(lat) * np.sin(lon),
                     (n * (1 - E2) + h) * np.sin(lat)], -1)

def half(height, south):
    """Closed half globe, cut face down on z=0. The south half is turned over (rotated, not mirrored)."""
    rows, cols = height.shape
    step = np.pi / rows
    mid = rows // 2
    equator = (height[mid - 1] + height[mid]) / 2          # same edge on both halves
    band = height[mid:] if south else height[:mid][::-1]    # equator -> pole
    lon = -np.pi + (np.arange(cols) + 0.5) * step
    lat = np.r_[0, (np.arange(mid) + 0.5) * step]
    h = np.vstack([equator, band])
    v = surface(lat[:, None], lon[None, :], h).reshape(-1, 3)
    v[:cols, 2] = 0
    pole, centre = len(v), len(v) + 1
    v = np.vstack([v, [0, 0, B + band[-1].mean()], [0, 0, 0]])
    i, j = np.meshgrid(np.arange(mid), np.arange(cols), indexing="ij")
    k = (j + 1) % cols
    a, b, c, d = (i * cols + j).ravel(), (i * cols + k).ravel(), ((i + 1) * cols + k).ravel(), ((i + 1) * cols + j).ravel()
    j = np.arange(cols); k = (j + 1) % cols
    f = np.vstack([np.c_[a, b, c], np.c_[a, c, d], np.c_[mid * cols + j, mid * cols + k, np.full(cols, pole)],
                   np.c_[k, j, np.full(cols, centre)]])
    if south:                       # built as if z were up; y -> -y makes it the real south half turned over
        v[:, 1] *= -1
        f = f[:, ::-1]
    m = Manifold(Mesh(vert_properties=v.astype("f4"), tri_verts=f.astype("u4")))
    assert m.status() == Error.NoError, m.status()
    m = m.simplify(SIMPLIFY)
    depth = D["DOWEL_L"] / 2 + 0.5
    for n in "123":
        t = np.radians(D["DOWEL_A" + n]) * (-1 if south else 1)
        d_hole = D["DOWEL_D"] + D["DOWEL_FIT"]
        cut = Manifold.cylinder(depth + 1, d_hole / 2, d_hole / 2, 48).translate([0, 0, -1])
        lead = Manifold.cylinder(0.6, d_hole / 2 + 0.6, d_hole / 2, 48)     # room for elephant foot
        m -= (cut + lead).translate([D["DOWEL_R"] * np.cos(t), D["DOWEL_R"] * np.sin(t), 0])
    if south:
        r = (D["POST_D"] + D["POST_FIT"]) / 2
        m -= Manifold.cylinder(100, r, r, 96).translate([0, 0, B - D["POST_IN"]])
        # Hidden hairline slots: the slicer puts walls on both sides, which gives solid ribs that tie the
        # post hole to the cut face (the infill alone is too light to hold the globe's weight on the post).
        r0, r1 = r + RIB_START, D["RIB_R"]
        for n in range(int(D["RIB_N"])):
            slot = Manifold.cube([r1 - r0, D["RIB_SLOT"], D["RIB_TOP"] - RIB_Z0]).translate([r0, -D["RIB_SLOT"] / 2, RIB_Z0])
            m -= slot.rotate([0, 0, 360 / D["RIB_N"] * n + 15])
    out = m.to_mesh()
    return trimesh.Trimesh(out.vert_properties[:, :3], out.tri_verts, process=False)

def report(name, m):
    n, area = m.face_normals, m.area_faces
    over = (n[:, 2] < -np.sin(np.radians(45))) & (m.triangles_center[:, 2] > 0.3)
    r = np.linalg.norm(m.vertices, axis=1)
    return (f"== {name}: {len(m.faces)} triangles, overhang > 45 deg {area[over].sum():.1f} mm2 "
            f"of {area.sum():.0f}, max radius {r.max():.2f}")

def build(args):
    name, south, height = args
    m = half(height, south)
    stl = os.path.join(HERE, "out", name + ".stl")
    m.export(stl)
    log = report(name, m) + "\n"
    for cmd in (["check_stl.py", stl], ["make_3mf.py", stl, os.path.join(HERE, "slicer.ini"), stl[:-4] + ".3mf"]):
        p = subprocess.run([sys.executable, os.path.join(SCRIPTS, cmd[0]), *cmd[1:]], capture_output=True, text=True)
        log += p.stdout + p.stderr
        if p.returncode:
            sys.exit(log)
    return m, log

def preview(north, south):
    import pyvista as pv
    s = south.copy(); s.apply_transform(np.diag([1, -1, -1, 1]))      # turn it back under the north half
    globe = pv.merge([pv.wrap(north), pv.wrap(s)])
    views = []
    for lon, lat in [(10, 40), (85, 25), (-75, 10), (-160, 5), (135, -25), (0, -80)]:
        lo, la = np.radians([lon, lat])
        eye = np.array([np.cos(la) * np.cos(lo), np.cos(la) * np.sin(lo), np.sin(la)])
        east = np.array([-np.sin(lo), np.cos(lo), 0]); up = np.cross(eye, east)
        p = pv.Plotter(off_screen=True, window_size=(500, 500), lighting="none")
        p.add_mesh(globe, color="#d9d4c8", ambient=0.12, diffuse=0.9)
        p.add_light(pv.Light(position=tuple((eye - .8 * east + .8 * up) * 1000), focal_point=(0, 0, 0), intensity=1.0))
        p.set_background("#20242c")
        p.camera_position = [tuple(eye * 600), (0, 0, 0), (0, 0, 1)]
        p.camera.parallel_projection = True; p.camera.parallel_scale = 108
        views.append(p.screenshot(None, return_img=True)); p.close()
    from PIL import Image
    Image.fromarray(np.vstack([np.hstack(views[:3]), np.hstack(views[3:])])).save(os.path.join(HERE, "out", "globe.png"))

if __name__ == "__main__":
    height = load_height()
    os.makedirs(os.path.join(HERE, "out"), exist_ok=True)
    with ThreadPoolExecutor(2) as ex:
        (n, ln), (s, ls) = ex.map(build, [("globe_north", False, height), ("globe_south", True, height)])
    print(ln + ls, end="")
    try:
        preview(n, s)
    except ImportError:
        print("   (preview PNG skipped: pip install pyvista)")
