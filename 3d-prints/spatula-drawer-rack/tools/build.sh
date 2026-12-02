#!/usr/bin/env bash
# Export the printable comb (and preview meshes) from spatula_rack.scad and run fit checks.
# Usage: tools/build.sh [extra openscad -D overrides...]
#   e.g. tools/build.sh -D 'comb_len=90'
set -euo pipefail
cd "$(dirname "$0")/.."
SCAD=spatula_rack.scad
OUT=stl
PREV=renders/mesh
mkdir -p "$OUT" "$PREV"

# printable parts
for p in comb comb_flat test_fit; do
  openscad -q -o "$OUT/$p.stl" -D "part=\"$p\"" "${@}" "$SCAD"
done

# preview meshes (drawer coordinates) used by tools/render.mjs
for p in comb_in_place spatula_steel spatula_handles drawer_floor drawer_walls drawer_tray drawer_bamboo drawer_bowl drawer_ceiling; do
  openscad -q -o "$PREV/$p.stl" -D "part=\"$p\"" "${@}" "$SCAD"
done

# report
TMPCSG="$(mktemp --suffix=.csg)"
openscad -o "$TMPCSG" -D 'part="comb_in_place"' "${@}" "$SCAD" 2>&1 | { grep 'COMB' || true; } | sed 's/^ECHO: //; s/"//g'
rm -f "$TMPCSG"

# fit checks: each intersection must be empty
check() {  # $1 = part, $2 = description, rest = overrides
  local tmp; tmp="$(mktemp --suffix=.stl)"
  local log; log="$(openscad -o "$tmp" -D "part=\"$1\"" "${@:3}" "$SCAD" 2>&1 || true)"
  if [[ "$log" == *"Current top level object is empty"* ]]; then
    echo "CHECK OK   - $2"
  else
    echo "CHECK FAIL - $2 (overlap saved to $tmp)"
  fi
}
check clash          "comb does not touch any spatula" "${@}"
check clash_spatulas "spatulas do not touch each other" "${@}"
check clash_drawer   "spatulas clear the tray, organizer, bowl, walls and ceiling" "${@}"
ls -l "$OUT"
