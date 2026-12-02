# Spatula drawer rack

A 3D-printable insert that stores spatulas **standing on edge** in a kitchen drawer, so they
sit side by side about 21 mm apart instead of piled flat.

> **Status: v1 concept.** Every spatula and drawer size below was **estimated from one photo**,
> using the meat mallet and OXO corkscrew in the photo for scale. Measure before printing the
> full rack; see [What to measure](#what-to-measure). The model is fully parametric, so changing
> the numbers and re-exporting takes seconds.

![Rack with spatulas](renders/01_hero_with_spatulas.png)

## How it works

| Part | What it does |
|---|---|
| **Blade cradle** (left) | Narrow slots. Each blade stands on its long edge on the base, held upright by two thin walls with lead-in chamfers. |
| **Handle cradle** (right) | Wider U-slots with a raised floor ("saddle") that holds each handle at its natural height. Each handle slot is **shifted sideways by that spatula's neck offset**. This lets offset spatulas pack tightly, because the crank no longer forces wide gaps. |
| **Rails ×2** | Flat bars with dovetail ends. Lay them in the drawer and press the cradles down onto them. They lock the cradles at the right spacing with no glue or screws. |

![End view](renders/03_end_view.png)

Slot order (front of the drawer first) in v1:

| Slot | Spatula (from the photo) | Blade slot | Handle slot |
|---|---|---|---|
| 1 | Dark scraper (straight handle) | Y = 0 | Y = 0 |
| 2 | Angled-tip offset spatula | Y = 12 | Y = 37 (offset toward the back) |
| 3 | Slotted offset spatula | Y = 32.7 | Y = 57.7 |
| 4 | Round-tip offset spatula | Y = 53.4 | Y = 78.4 |

Put the offset spatulas in with their **handles shifted toward the back of the drawer**. Any
offset spatula can be flipped over to face either way.

## Sizes (v1, estimated)

* Rack footprint: **232 × 109 mm**; rack height about 34 mm.
* With spatulas in place, the space used is about **415 mm long × 109 mm deep**. Blades
  stand about **59 mm** tall.
* Separate parts: blade cradle 109 × 34 × 60 mm, handle cradle 109 × 33 × 50 mm,
  rails 146 × 14 × 4 mm. These fit any common printer.
* Plastic: about 135 cm³ of solid model, roughly **130–170 g of PLA** (the parts are mostly
  thin walls). Your slicer gives the real number.

![Top view](renders/04_top_view.png)

## Files

| File | What it is |
|---|---|
| `spatula_rack.scad` | Parametric source (OpenSCAD 2021.01+). All sizes are in the `SPATULAS` table and the Customizer panel. |
| `stl/test_fit.stl` | **Print this first.** 10 mm thick slices of both cradles (about 20–30 min). Drop each spatula into its slot to check widths and handle heights. |
| `stl/blade_cradle.stl` | Blade cradle, oriented to print standing on end. |
| `stl/handle_cradle.stl` | Handle cradle, oriented to print standing on end. |
| `stl/rail.stl` | One rail. **Print 2.** |
| `stl/plate.stl` | All four parts laid out on one plate (146 × 117 mm). |
| `stl/one_piece.stl` | The whole rack as one piece, printed base-down. Needs a bed at least 232 mm long. |
| `renders/` | Preview images and the measuring guide. |
| `tools/build.sh` | Re-exports every STL, prints a size report, and runs a collision check between the rack and model spatulas. |
| `tools/render.mjs` | Renders the preview PNGs (three.js in headless Chromium). |

## Printing

* **No supports needed.** The cradles are exported **standing on end**, so every layer is the
  same cross-section. This makes the slot walls much stronger than printing them upright,
  and avoids overhangs entirely.
* PLA works well in a drawer. Use PETG if hot or wet utensils go straight back in.
* 0.2 mm layers, 3 walls, 15–20 % infill.
* Dovetail clearance is 0.2 mm per side (`fit_clear`). Go to 0.25 if the rails are too tight
  to press in, or 0.15 if they are loose.

![Print layout](renders/05_print_plate.png)

## Assembly

1. Lay the two rails in the drawer, parallel, with the dovetail ends pointing left and right.
2. Lower the blade cradle (narrow slots) onto the left ends and the handle cradle onto the
   right ends, so the dovetails drop into the sockets underneath.
3. Drop the spatulas in: blade into the left cradle, handle into the right cradle.

## What to measure

![Measuring guide](renders/00_measuring_guide.png)

For each spatula (if your three offset spatulas are the same size, measure one):
1. overall length, 2. blade length, 3. blade width, 4. handle length,
5. height of the **top** of the handle above the counter when the spatula lies flat,
6. handle width (seen from above) and thickness (seen from the side).

For the drawer:
* **A.** the free space for the rack, left-to-right and front-to-back.
* **B.** the height clearance. Quickest test: stand the widest spatula on edge in the drawer
  and slowly close it.
* **C.** your printer model and filament.

## Customising

Edit the `SPATULAS` table near the top of `spatula_rack.scad`. There is one row per slot,
front of the drawer first. Then run:

```bash
tools/build.sh                      # export all STLs + report + collision check
tools/build.sh -D 'lean_deg=20'     # example: lean every spatula 20° for a shallow drawer
```

Useful knobs: `lean_deg` (tilt every spatula if the drawer is too shallow), `blade_clear` /
`handle_clear` (slot looseness), `min_pitch`, `blade_cradle_len` / `handle_cradle_len`.
A negative `crank` shifts that handle toward the front instead of the back.

To re-render the previews, run `npm i three` somewhere, then
`THREE_DIR=/path/to/node_modules/three node tools/render.mjs`.
