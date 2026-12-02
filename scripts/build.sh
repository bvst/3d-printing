#!/usr/bin/env bash
# Render a project's .scad files to STL + PNG preview and sanity-check the mesh.
# Usage: scripts/build.sh projects/<name>     (or a single .scad file)
set -euo pipefail
target="${1:?usage: build.sh projects/<name>|file.scad}"
here="$(cd "$(dirname "$0")" && pwd)"
# Files starting with "_" are shared includes, not parts.
if [[ -d "$target" ]]; then files=(); for f in "$target"/*.scad; do [[ "$(basename "$f")" == _* ]] || files+=("$f"); done; else files=("$target"); fi
# PNG previews need a display; use a virtual one when headless.
shot=(openscad); [[ -z "${DISPLAY:-}" ]] && command -v xvfb-run >/dev/null && shot=(xvfb-run -a openscad)
for f in "${files[@]}"; do
  dir="$(dirname "$f")"; base="$(basename "$f" .scad)"; out="$dir/out"; mkdir -p "$out"
  echo "== $f"
  openscad -q --export-format binstl -o "$out/$base.stl" "$f"   # binary STL: ~5x smaller
  "${shot[@]}" -q --render --autocenter --viewall --imgsize=800,600 \
           --colorscheme=Tomorrow -o "$out/$base.png" "$f" 2>/dev/null || \
    echo "   (preview PNG skipped: no headless display)"
  python3 "$here/check_stl.py" "$out/$base.stl"
  # PrusaSlicer project with settings: <base>.slicer.ini, else slicer.ini in the project folder
  ini="$dir/$base.slicer.ini"; [[ -f "$ini" ]] || ini="$dir/slicer.ini"; [[ -f "$ini" ]] || ini=-
  if command -v prusa-slicer >/dev/null; then
    python3 "$here/make_3mf.py" "$out/$base.stl" "$ini" "$out/$base.3mf"
  else
    echo "   (3mf skipped: prusa-slicer not installed)"
  fi
done
