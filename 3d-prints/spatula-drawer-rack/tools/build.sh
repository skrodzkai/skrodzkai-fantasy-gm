#!/usr/bin/env bash
# Export every printable part (and the preview meshes) from spatula_rack.scad.
# Usage: tools/build.sh [extra openscad -D overrides...]
#   e.g. tools/build.sh -D 'lean_deg=20'
set -euo pipefail
cd "$(dirname "$0")/.."
SCAD=spatula_rack.scad
OUT=stl
PREV=renders/mesh
mkdir -p "$OUT" "$PREV"


# printable parts (already in print orientation)
for p in blade_cradle handle_cradle rail one_piece test_fit plate; do
  openscad -q -o "$OUT/$p.stl" -D "part=\"$p\"" "${@}" "$SCAD"
done

# preview meshes (drawer coordinates) used by tools/render.mjs
for p in rack blade_cradle_in_place handle_cradle_in_place spatula_steel spatula_handles drawer_floor drawer_walls drawer_tray drawer_bamboo drawer_bowl; do
  openscad -q -o "$PREV/$p.stl" -D "part=\"$p\"" "${@}" "$SCAD"
done

# report
TMPCSG="$(mktemp --suffix=.csg)"
openscad -o "$TMPCSG" -D 'part="rack"' "${@}" "$SCAD" 2>&1 | { grep 'RACK' || true; } | sed 's/^ECHO: //; s/"//g'
rm -f "$TMPCSG"

# interference check: the rack and the ghost spatulas must not overlap
TMPCLASH="$(mktemp --suffix=.stl)"
CLASH_LOG="$(openscad -o "$TMPCLASH" -D 'part="clash"' "${@}" "$SCAD" 2>&1 || true)"
if [[ "$CLASH_LOG" == *"Current top level object is empty"* ]]; then
  echo "CLASH CHECK: OK - no overlap between rack and spatulas"
else
  echo "CLASH CHECK: FAILED - rack overlaps a spatula (see $TMPCLASH)"
fi
rm -f "$TMPCLASH"
ls -l "$OUT"
