#!/usr/bin/env python3
"""Check the print-in-place joints: pieces must not touch, straight or bent, and must stay captive.

Usage: python3 check_joints.py [preview.stl [dragon.stl]]
       preview = posed in an S-curve; dragon.stl = print-ready, same as dragon.scad but built in ~2 min, not 15
Needs openscad, trimesh, manifold3d.
"""
import os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
import manifold3d as mf, numpy as np, trimesh

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "dragon.scad")

def main():
    with tempfile.TemporaryDirectory() as tmp:
        probe = os.path.join(tmp, "p.scad"); echo = os.path.join(tmp, "p.echo")
        open(probe, "w").write(f'include <{HERE}/_dragon.scad>\necho(P=[for(i=[0:last]) pos(i)], M=[for(i=[0:last-1]) pieces[i][3]]);\n')
        subprocess.run(["openscad", "-o", echo, probe], check=True)
        t = open(echo).read()
        pos = eval(re.search(r"P = (\[.*?\])", t)[1]); moves = eval(re.search(r"M = (\[\[.*?\]\])", t)[1])
        def load(i):
            f = os.path.join(tmp, f"{i}.stl")
            subprocess.run(["openscad", "-q", "-D", f"only={i}", "-o", f, SCAD], check=True, capture_output=True)
            m = trimesh.load(f)
            solid = mf.Manifold(mf.Mesh(np.asarray(m.vertices, np.float32), np.asarray(m.faces, np.uint32)))
            n = len(solid.decompose())
            assert m.is_watertight and n == 1, f"piece {i}: not one solid ({n} bodies)"
            return solid
        with ThreadPoolExecutor(os.cpu_count()) as ex:
            parts = list(ex.map(load, range(len(pos))))
    ok = True
    for i, (gap, bend) in enumerate(moves):
        # piece i placed so its rear joint is at the origin; piece i+1 has its front joint there
        a = parts[i].translate((pos[i] - pos[i + 1], 0, 0)); b = parts[i + 1]
        free = 0   # largest angle (symmetric) the joint reaches before anything touches
        for d in range(0, int(bend) + 1, 2):
            if max((a ^ b.rotate((0, 0, s * d))).volume() for s in (-1, 1)) > 0.01:
                break
            free = d
        dist = a.min_gap(b, 3)
        # Moved 2 mm in any of these directions it must collide, i.e. it is locked in.
        lock = {n: (a ^ b.translate(v)).volume() for n, v in
                {"pull": (-2, 0, 0), "up": (0, 0, 2), "down": (0, 0, -2), "back+down": (-2, 0, -2)}.items()}
        good = free >= min(bend, 26) and dist > gap - 0.05 and min(lock.values()) > 0.5
        ok &= good
        print(f"joint {i}-{i+1}: gap {dist:.2f}  free to {free:2d} of {bend} deg  "
              f"locked {', '.join(f'{k} {v:.1f}' for k, v in lock.items())}  {'ok' if good else 'FAIL'}")
    if len(sys.argv) > 1:
        rows, angle, at = [], 0.0, np.zeros(3)
        for i, part in enumerate(parts):
            if i:
                angle += moves[i - 1][1] * 0.8 * (1 if 2 < i < 8 else -1)
            mesh = part.rotate((0, 0, angle)).translate(tuple(at)).to_mesh()
            rows.append(trimesh.Trimesh(mesh.vert_properties[:, :3], mesh.tri_verts))
            step = pos[i + 1] - pos[i] if i + 1 < len(parts) else 0
            at = at + step * np.array([np.cos(np.radians(angle)), np.sin(np.radians(angle)), 0])
        trimesh.util.concatenate(rows).export(sys.argv[1])
    if len(sys.argv) > 2 and ok:
        whole = [p.translate((x, 0, 0)).to_mesh() for p, x in zip(parts, pos)]
        trimesh.util.concatenate([trimesh.Trimesh(m.vert_properties[:, :3], m.tri_verts) for m in whole]).export(sys.argv[2])
    sys.exit(0 if ok else 1)

main()
