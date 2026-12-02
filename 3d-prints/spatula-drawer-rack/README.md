# Spatula drawer comb

A small 3D-printed comb that holds four spatulas **standing on edge** along the front of a
kitchen drawer, in the layout from your mock-up (2026-12-02).

> **Status: v3.** This version is built from your tape-measure photos and the layout you
> chose. Print `stl/test_fit.stl` (a 10 mm slice, about 15–20 min) to check the slot fit
> before printing the full comb.

![The comb in your drawer](renders/01_in_drawer.png)

## How it works

One comb sits in the strip along the drawer front, at the spot where all four blades overlap.
Each blade stands on its edge in its own slot, and the handles splay freely, as in your
mock-up. **The handles need no support:** each spatula's balance point sits over its blade
(about 6.5 in from the tip on the 3 in turners, about 5.5 in on the 4 in turner). The comb
only has to stop the blades tipping sideways.

| Slot (front → back) | Spatula | Handle points | Slot centre from drawer front |
|---|---|---|---|
| 1 | 4 in turner | right wall (swings toward the back) | 10 mm |
| 2 | Scraper | left, toward the bowl | 41 mm |
| 3 | 3 in turner | left (swings toward the back) | 69 mm |
| 4 | 3 in turner, perforated | left (swings toward the back) | 94 mm |

* Slot 1's front fin is only 15 mm tall, so it clears the drawer-pull screws on the inside of
  the front.
* Each blade stands on a **1 mm floor**. The 4 in blade tops out at **102.6 mm** under your
  **108 mm (4.25 in)** usable height, leaving **5.4 mm (~7/32 in)** of headroom.

![End view](renders/04_end_view.png)

## Placing it

![Top view in the drawer](renders/02_in_drawer_top.png)

1. Put the comb **against the drawer front**, with its right end **about 7¼ in from the
   right wall** (the left end lands about 10¼ in from the wall). It sits in front of the black
   tray with about 18 mm to spare.
2. **4 in turner** goes in the front slot, handle toward the right wall. Its tip ends up
   about 13¼ in from the right wall.
3. **Scraper** goes in slot 2, handle toward the bowl, with the tip about 6¼ in from the
   right wall.
4. **3 in turners** go in slots 3 and 4, handles toward the bowl, with the tips about 3¼ in
   from the right wall. That keeps the blade tips just clear of the 4 in turner's handle as
   it swings back.
5. **Push the glass bowl against the left wall.** The front 3 in turner's handle ends very
   close to the bowl.

The previews and fit checks use spatula shapes measured from your photos. The handle angles
are approximate, so treat the two tight spots above (bowl, and 3 in tips vs the 4 in
handle) as "slide until it clears", just as you did in the mock-up.

## Size and printing

![The comb](renders/03_comb.png)

* **Comb: 76 × 100 × 55 mm (3 × 3.9 × 2.2 in).** It fits any printer. The slot walls are 55 mm
  tall: about ¾ of the 3 in blades' height and over half the 4 in blade's, so one comb in the middle
  holds everything upright.
* **Print `stl/comb.stl` standing on end, as exported. No supports needed.** Every layer is the
  same cross-section, so the slot walls come out as strong as possible. If you prefer
  base-down, `stl/comb_flat.stl` also prints without supports.
* PLA is fine in a drawer. Use PETG if hot or wet spatulas go straight back in.
* 0.2 mm layers, 3 walls, 15–20 % infill. It's about 94 cm³ of mostly thin walls, so roughly
  **90–115 g** of filament and a couple of hours; your slicer gives the real numbers.
* Slots are blade thickness + 3 mm. If they feel loose or tight after the test slice, change
  `gap_clear`.

![Print orientation](renders/05_print.png)

## Measurements used

| Item | Value |
|---|---|
| Usable drawer height | 4.25 in (108 mm) |
| Free depth in front of the black tray | ~4.65 in at the right wall, ~5.0 in mid-tray |
| Free depth in front of the bamboo organizer | ~6.1 in |
| 4 in turner | blade 4 × ~6.6 in, handle rises ~4.5 in when lying flat |
| 3 in turners | blade 3 × ~8.2 in, ~13.6 in overall, handle rises ~2.2–2.5 in |
| Scraper | blade ~4.4 in long, 4 in wide at the tip tapering to ~1.3 in; straight handle; ~9.2 in overall |

## Files

| File | What it is |
|---|---|
| `spatula_rack.scad` | Parametric source (OpenSCAD 2021.01+). Edit the `SLOTS` table (slot positions and blade thicknesses) and the Customizer values (`comb_len`, `fin_h`, `trough_t`, `gap_clear`, placement). `SPATS` only drives the previews and fit checks. |
| `stl/comb.stl` | **The part to print** (oriented on end). |
| `stl/comb_flat.stl` | Same comb, oriented base-down. |
| `stl/test_fit.stl` | 10 mm slice for checking the slot fit. |
| `renders/` | Preview images. |
| `tools/build.sh` | Re-exports the STLs, prints a size report, and runs three fit checks: comb vs spatulas, spatula vs spatula, and spatulas vs tray, organizer, bowl, walls and ceiling. |
| `tools/render.mjs` | Renders the previews (three.js in headless Chromium). |

```bash
tools/build.sh                         # export STLs + report + fit checks
tools/build.sh -D 'comb_len=90'        # example override
THREE_DIR=/path/to/node_modules/three node tools/render.mjs   # re-render previews
```

### Rebuilding on a Mac

```bash
brew install --cask openscad          # once
git fetch origin claude/3d-spatula-drawer-organizer-hkpt1o
git checkout claude/3d-spatula-drawer-organizer-hkpt1o
cd 3d-prints/spatula-drawer-rack
tools/build.sh                        # finds OpenSCAD.app automatically; or set OPENSCAD=...
```

You only need this to change the design. The STLs in `stl/` are ready to slice as-is.

Earlier versions (v1 two-cradle rack, v2) are in the git history.
