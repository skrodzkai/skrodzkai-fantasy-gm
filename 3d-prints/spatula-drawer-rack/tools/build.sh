#!/usr/bin/env bash
# Export the printable comb (and preview meshes) from spatula_rack.scad and run fit checks.
# Works on Linux and macOS (bash 3.2+).
# Usage: tools/build.sh [extra openscad -D overrides...]
#   e.g. tools/build.sh -D 'comb_len=90'
# macOS: brew install --cask openscad   (or set OPENSCAD=/path/to/OpenSCAD)
set -eo pipefail
cd "$(dirname "$0")/.."
SCAD=spatula_rack.scad
OUT=stl
PREV=renders/mesh
mkdir -p "$OUT" "$PREV"

# find OpenSCAD (PATH, then the default macOS app location)
if [ -z "$OPENSCAD" ]; then
  if command -v openscad >/dev/null 2>&1; then OPENSCAD=openscad
  elif [ -x /Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD ]; then OPENSCAD=/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD
  else echo "OpenSCAD not found - install it (macOS: brew install --cask openscad) or set OPENSCAD=..." >&2; exit 1
  fi
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# printable parts
for p in comb comb_flat test_fit; do
  "$OPENSCAD" -q -o "$OUT/$p.stl" -D "part=\"$p\"" "$@" "$SCAD"
done

# preview meshes (drawer coordinates) used by tools/render.mjs
for p in comb_in_place spatula_steel spatula_handles drawer_floor drawer_walls drawer_tray drawer_bamboo drawer_bowl drawer_ceiling; do
  "$OPENSCAD" -q -o "$PREV/$p.stl" -D "part=\"$p\"" "$@" "$SCAD"
done

# report
"$OPENSCAD" -o "$WORK/report.csg" -D 'part="comb_in_place"' "$@" "$SCAD" 2>&1 | { grep 'COMB' || true; } | sed 's/^ECHO: //; s/"//g'

# fit checks: each intersection must be empty
check() {  # $1 = part, $2 = description, rest = overrides
  local part="$1" desc="$2"; shift 2
  local out="$PREV/${part}_overlap.stl"
  local log; log="$("$OPENSCAD" -o "$out" -D "part=\"$part\"" "$@" "$SCAD" 2>&1 || true)"
  case "$log" in
    *"Current top level object is empty"*) echo "CHECK OK   - $desc"; rm -f "$out" ;;
    *) echo "CHECK FAIL - $desc (overlap saved to $out)" ;;
  esac
}
check clash          "comb does not touch any spatula" "$@"
check clash_spatulas "spatulas do not touch each other" "$@"
check clash_drawer   "spatulas clear the tray, organizer, bowl, walls and ceiling" "$@"
ls -l "$OUT"
