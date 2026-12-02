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
  # Multi-colour parts: a line "// parts = <name>:<tool>, ..." renders each part (-D part="<name>")
  # to out/<base>_<name>.stl; the .3mf gets them as parts of one object, each on its own tool.
  parts="$(sed -n 's|^// *parts *= *||p' "$f" | head -1 | tr -d ' ')"
  stls=""
  if [[ -n "$parts" ]]; then
    for pt in ${parts//,/ }; do
      name="${pt%%:*}"; tool="${pt##*:}"
      openscad -q -D "part=\"$name\"" -o "$out/${base}_$name.stl" "$f"
      python3 "$here/check_stl.py" "$out/${base}_$name.stl"
      stls+="${stls:+,}$out/${base}_$name.stl@$tool"
    done
    render=()   # preview mode keeps the part colours in the PNG
  else
    openscad -q -o "$out/$base.stl" "$f"
    python3 "$here/check_stl.py" "$out/$base.stl"
    stls="$out/$base.stl"; render=(--render)
  fi
  "${shot[@]}" -q "${render[@]}" --autocenter --viewall --imgsize=800,600 \
           --colorscheme=Tomorrow -o "$out/$base.png" "$f" 2>/dev/null || \
    echo "   (preview PNG skipped: no headless display)"
  # PrusaSlicer project with settings: <base>.slicer.ini, else slicer.ini in the project folder
  ini="$dir/$base.slicer.ini"; [[ -f "$ini" ]] || ini="$dir/slicer.ini"; [[ -f "$ini" ]] || ini=-
  if command -v prusa-slicer >/dev/null; then
    python3 "$here/make_3mf.py" "$stls" "$ini" "$out/$base.3mf"
  else
    echo "   (3mf skipped: prusa-slicer not installed)"
  fi
done
