# Handoff: spatula drawer comb

## Where things are
- Repo `skrodzkai/skrodzkai-fantasy-gm`, branch `claude/3d-spatula-drawer-organizer-hkpt1o`,
  folder `3d-prints/spatula-drawer-rack/`.
- This project is unrelated to the fantasy-GM app. It lives on its own branch, with no PR.
- Origin: cloud session `session_01ViuxuMgJNVL83Zecv3esnU` (started from the iPhone app,
  2026-12-02). To bring that conversation to a local CLI, run `claude --teleport` (or `/teleport`)
  from a clean checkout of this repo.

## Goal
Hold four griddle spatulas standing on edge in the strip along the front of a kitchen drawer.
The user approved the current design (v3, a single comb).

## Current design (v3)
- **One printed comb, 76 × 100.2 × 55 mm** (3 × 3.9 × 2.2 in). It has four slots, and the
  handles are left free.
- **Why no handle supports:** each spatula's centre of mass sits over its blade (about 6.5 in
  from the tip on the 3 in turners, about 5.5 in on the 4 in turner). The comb only resists
  sideways tipping.
- **Slots,** front to back. Centre positions are measured from the inside face of the drawer
  front and copied from the user's mock-up:

  | Slot | Spatula | Centre | Handle direction |
  |---|---|---|---|
  | 1 | 4 in turner | 10 mm | right wall, swings toward the back |
  | 2 | Scraper | 41 mm | left (bowl side) |
  | 3 | 3 in turner | 69 mm | left, swings toward the back |
  | 4 | 3 in turner, perforated | 94 mm | left, swings toward the back |

- **Geometry:**
  - Slot width = blade thickness + 3 mm (4.5 / 4.2 mm).
  - Fins are 2.6 mm thick and 55 mm tall. Slot 1's front fin is only 15 mm tall, to clear the
    drawer-pull screws.
  - The base is 3 mm, with a 1.0 mm floor under each blade.
  - Lead-in chamfers on the inside top edge of each fin.
- **Placement:**
  - The comb sits against the drawer front, from 183 to 259 mm (7.2 to 10.2 in) from the
    right wall, in front of the black tray (17.8 mm spare).
  - Spatula tips sit about 13.3 in (4 in turner), 6.3 in (scraper) and 3.2 in (3 in turners)
    from the right wall.
  - The glass bowl goes against the left wall.
- **Height:** the 4 in blade top is at 102.6 mm against 108 mm usable, so 5.4 mm clearance.
- **Print:**
  - `stl/comb.stl` is oriented on end, with no supports (every layer is the same profile).
  - About 94 cm³, roughly 90–115 g.
  - About 1.5–2 h on a fast modern printer, 4–5 h on an older one.
  - Settings: PLA (PETG if utensils go back hot or wet), 0.2 mm layers, 3 walls, 15–20 % infill.

## Measurements (from tape photos, 2026-12-02)

| Item | Value |
|---|---|
| Drawer inside width | ~22.3 in (566 mm) |
| Usable height | 4.25 in (108 mm), confirmed by the user |
| Free depth in front of the black tray | 4.65 in (118 mm) at the right wall, ~5.0 in mid-tray |
| Free depth in front of the bamboo organizer | ~6.1 in (155 mm) |
| Black tray width | ~12.4 in (315 mm), from the right wall |
| Right wall to glass bowl | ~16 in (406 mm); bowl about 5.5 in diameter |

| Spatula | Blade | Neck / handle | Handle rise when lying flat |
|---|---|---|---|
| 4 in turner | 4 × ~6.6 in | neck ~1.6 in, handle ~5.3 in | ~4.5 in (steep angle) |
| 3 in turners (×2) | 3 × ~8.2 in, rounded tip | neck ~1.1 in, handle ~4.4 in, ~⅝ in thick | ~2.2–2.5 in |
| Scraper | ~4.4 in long, 4 in wide at the tip tapering to ~1.3 in | straight handle ~4.8 in | — |

- The 3 in turners are ~13.6 in overall; the scraper is ~9.2 in overall.
- Blade thickness was not measured; 1.2–1.5 mm is assumed.
- Handle swing angles in the model are approximate: 33° for the 4 in turner, 20° for the 3 in
  turners.

## Files
- `spatula_rack.scad`: the source.
  - The `SLOTS` table holds slot positions and blade thicknesses.
  - The Customizer holds the drawer and comb parameters.
  - `SPATS` holds the ghost spatulas, used only for previews and checks.
  - Coordinates: X = 0 at the right wall, negative toward the bowl. Y = 0 at the inside of the
    drawer front. Z = 0 at the floor.
- `stl/comb.stl` (print this), `stl/comb_flat.stl` (base-down variant), and `stl/test_fit.stl`
  (10 mm slice).
- `tools/build.sh`: exports the STLs and runs three fit checks (comb vs spatulas, spatula vs
  spatula, spatulas vs tray/organizer/bowl/walls/ceiling). All three pass. It works on macOS
  with `brew install --cask openscad`.
- `tools/render.mjs` and `render.html`: render the preview PNGs. They need
  `THREE_DIR=<node_modules/three>` and Playwright.
- `README.md`: the user-facing guide.

## Open items / next steps
1. The user prints `stl/test_fit.stl` and checks the slot widths. Adjust `gap_clear` if slots
   are loose or tight. If a spatula leans or twists from its handle's pull, angle that slot.
2. Check the design against the user's Obsidian notes (printer model and profile, tolerances,
   material settings) using `/add-dir`. The printer model is still unknown.
3. Two tight spots, handled by sliding spatulas as in the user's mock-up:
   - The 3 in tips must stay clear of the 4 in turner's swung-back handle.
   - The front 3 in turner's handle end comes close to the glass bowl.
4. The wood-handled tool and the skewers are not included; the user's final layout had only
   the four items.

## History
- **v1:** two cradles (blade cradle plus a handle cradle with crank-shifted slots) joined by
  dovetail rails. Sizes were estimated from one photo.
- **v2:** drawer measurements applied. The spatulas turned out shorter than guessed.
- **v3:** the user's layout had mixed handle directions and angled (not parallel) handles, which
  made the handle cradle unworkable. Replaced with a single comb. Walls raised from 42 to 55 mm
  at the user's request. Build script made macOS-compatible.

## User context
- Works in inches.
- Wants thorough reasoning.
- Keeps 3D-printing workflows, lessons learned and best practices in an Obsidian vault on their
  Mac.
