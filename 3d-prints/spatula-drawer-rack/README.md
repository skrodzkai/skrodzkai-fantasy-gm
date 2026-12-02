# Spatula drawer rack

A 3D-printable insert that stores spatulas **standing on edge** in a kitchen drawer, side by
side about 22 mm apart instead of piled flat.

> **Status: v2.** The drawer layout and spatula lengths come from tape-measure photos
> (2026-12-02). **Blade width, handle width and neck offset are still estimates.** Print
> `stl/test_fit.stl` first, or send those three numbers; see [Still needed](#still-needed).
> The model is fully parametric, so updating it takes seconds.

![Rack in the drawer](renders/07_in_drawer.png)

## How it works

| Part | What it does |
|---|---|
| **Blade cradle** (left) | Narrow slots. Each blade stands on its long edge on the base, held upright by two thin walls with lead-in chamfers. |
| **Handle cradle** (right) | Wider U-slots with a raised floor ("saddle") that holds each handle at its natural height. Each handle slot is **shifted sideways by that spatula's neck offset**. This lets offset spatulas pack tightly, because the crank no longer forces wide gaps. |
| **Rails ×2** | Flat bars with dovetail ends. Lay them in the drawer and press the cradles down onto them. They lock the cradles at the right spacing with no glue or screws. |

![End view](renders/03_end_view.png)

Slot order, front of the drawer first. This matches the mock-up in your photos:

| Slot | Spatula | Blade slot | Handle slot |
|---|---|---|---|
| 1 | Scraper (straight handle) | Y = 0 | Y = 0 |
| 2 | Angled-tip offset spatula | Y = 12 | Y = 34 (offset toward the back) |
| 3 | Slotted offset spatula | Y = 34.5 | Y = 56.5 |
| 4 | Round-tip offset spatula | Y = 57 | Y = 79 |

Put the offset spatulas in with their **handles jogging toward the back of the drawer**, the
way they sat naturally in your mock-up.

## Fit in your drawer (v2)

![Top view in the drawer](renders/06_in_drawer_top.png)

Measured from your photos:

| Measurement | Value |
|---|---|
| Drawer inside width | ~22.3 in (566 mm) |
| Free depth in front of the black tray | ~4.65 in at the right wall, ~5.0 in mid-tray |
| Free depth in front of the bamboo organizer | ~6.1 in |
| Right wall to glass bowl | ~16 in |
| Drawer side-wall height | ~4 in (102 mm). Confirm the tape was on the drawer floor. |
| Offset spatulas | ~12.6 in overall: blade ~7.25 in, neck ~1.3 in, handle ~4 in, ~⅝ in thick |

Result:

* **Rack: 180 × 108 mm (7.1 × 4.2 in), about 39 mm tall.** It sits against the drawer front
  and leaves **8.5 mm spare** before the black tray at its tightest point (~17 mm mid-tray).
* Spatulas stand about 68 mm (2.7 in) tall, well under the 4 in side walls.
* The blade tips reach about 12.7 in from the right wall. The glass bowl at 16 in is clear,
  but **the blue Chefmate clip (currently 11–16 in from the right wall) needs a new spot.**

## Files

| File | What it is |
|---|---|
| `spatula_rack.scad` | Parametric source (OpenSCAD 2021.01+). All sizes are in the `SPATULAS` table and the Customizer panel. Drawer measurements are under "Drawer". |
| `stl/test_fit.stl` | **Print this first.** 10 mm thick slices of both cradles (about 20–30 min). Drop each spatula into its slot to check widths and handle heights. |
| `stl/one_piece.stl` | The whole rack as one piece (180 × 108 mm). This is the simplest option for most printers. |
| `stl/blade_cradle.stl`, `stl/handle_cradle.stl`, `stl/rail.stl` | Separate parts (print the rail ×2). The cradles are oriented on end for maximum wall strength. |
| `stl/plate.stl` | All separate parts laid out on one plate. |
| `renders/` | Preview images and the measuring guide. |
| `tools/build.sh` | Re-exports every STL, prints a size report, and runs a collision check between the rack and model spatulas. |
| `tools/render.mjs` | Renders the preview PNGs (three.js in headless Chromium). |

## Printing

* **No supports needed.** Print `one_piece.stl` flat as exported. Alternatively, print the
  separate cradles standing on end, as exported: every layer is the same cross-section, so
  the slot walls are strongest that way.
* PLA works well in a drawer. Use PETG if hot or wet utensils go straight back in.
* 0.2 mm layers, 3 walls, 15–20 % infill. Plastic is about 145 cm³ of solid model, roughly
  **130–170 g** (mostly thin walls); your slicer gives the real number.
* Dovetail clearance is 0.2 mm per side (`fit_clear`). Use 0.25 if the rails are too tight,
  or 0.15 if they are loose.

![Print layout](renders/05_print_plate.png)

## Assembly (separate parts)

1. Lay the two rails in the drawer, parallel, with the dovetail ends pointing left and right.
2. Lower the blade cradle (narrow slots) onto the left ends and the handle cradle onto the
   right ends, so the dovetails drop into the sockets underneath.
3. Push the rack against the drawer front, with the handle cradle toward the right wall.
4. Drop the spatulas in: blade into the left cradle, handle into the right cradle.

## Still needed

![Measuring guide](renders/00_measuring_guide.png)

Measure one offset spatula and the scraper:

* **3. Blade width** at the widest point. This becomes the height when standing; v2 assumes
  2.5 in.
* **5. Top of the handle above the counter**, with the spatula lying flat. This sets the
  sideways shift of the handle slot; v2 assumes ~1.2 in.
* **6a. Handle width** seen from above, with it lying flat. Together with the blade width,
  this sets the saddle height; v2 assumes ~0.95 in.

Also confirm that the ~4 in drawer height was measured from the drawer floor. In the photos,
the tape's hook looked like it might be resting on the wooden-handled tool.

## Customising

Edit the `SPATULAS` table near the top of `spatula_rack.scad`. There is one row per slot,
front of the drawer first. Then run:

```bash
tools/build.sh                      # export all STLs + report + collision check
tools/build.sh -D 'lean_deg=20'     # example: lean every spatula 20° for a shallow drawer
```

Useful knobs: `lean_deg`, `blade_clear` / `handle_clear` (slot looseness), `min_pitch`,
`blade_cradle_len` / `handle_cradle_len`, and the drawer measurements (`front_to_tray`,
`zone_length`, `drawer_clearance`), which drive the warnings and the drawer preview. A
negative `crank` shifts that handle toward the front instead of the back.

To re-render the previews, run `npm i three` somewhere, then
`THREE_DIR=/path/to/node_modules/three node tools/render.mjs`.
