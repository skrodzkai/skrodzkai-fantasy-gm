// =====================================================================
//  SPATULA DRAWER RACK  -  stores spatulas standing on edge in a drawer
//  Fully parametric.  Units: millimetres.  OpenSCAD 2021.01 or newer.
// =====================================================================
//
//  Axes (looking down into the drawer):
//     X = along the spatulas: blades toward -X (left), handles toward +X (right)
//     Y = front of the drawer (-Y) to the back (+Y)
//     Z = up
//
//  The rack is three kinds of parts:
//   * BLADE CRADLE  - narrow slots; each blade stands on its long edge.
//   * HANDLE CRADLE - wider U-slots with a raised floor ("saddle") that holds
//                     each handle at its natural height. Every handle slot is
//                     shifted sideways by that spatula's neck offset (crank),
//                     so offset spatulas pack tightly instead of needing
//                     extra-wide gaps.
//   * RAILS (x2)    - flat bars with dovetail ends that lock the two cradles
//                     at the right spacing. No glue, no hardware.
//
//  To customise: edit the SPATULAS table (bottom of the parameter section)
//  with your measurements, then pick a `part` and export (F6, then F7).
// =====================================================================

/* [Output] */
// What to render / export
part = "assembled"; // [assembled:Preview - rack with ghost spatulas, rack:Rack only (as it sits in the drawer), blade_cradle:PRINT - blade cradle, handle_cradle:PRINT - handle cradle, rail:PRINT - one rail (print 2), one_piece:PRINT - whole rack as one piece, plate:PRINT - all parts on one plate, test_fit:PRINT - 10 mm test slices of both cradles, spatulas:Ghost spatulas only, blade_cradle_in_place:Blade cradle in drawer position, handle_cradle_in_place:Handle cradle in drawer position, spatula_steel:Ghost blades only, spatula_handles:Ghost handles only, clash:CHECK - rack/spatula overlap (must be empty)]

/* [Drawer - measured 2026-12-02 from tape photos] */
// Height from the drawer floor to the top of the drawer side walls (~4 in)
drawer_clearance = 102;
// Inside width of the drawer, left wall to right wall (~22.3 in)
drawer_inner_w = 566;
// Free depth in front of the black tray, measured at the right wall (~4.65 in; ~5.0 in mid-tray)
front_to_tray = 118;
// Free depth in front of the bamboo organizer (~6.1 in)
front_to_bamboo = 155;
// Width of the black tray, from the right wall (~12.4 in)
tray_w = 315;
// Free length from the right wall to the glass bowl (~16 in)
zone_length = 406;
// Gap left between the handle ends and the right wall
handle_wall_gap = 5;
// Gap left between the rack and the inside of the drawer front
front_gap = 2;
// Printer bed size [X, Y]
bed = [256, 256];

/* [Rack geometry] */
// Lean every spatula this many degrees from vertical (only if the drawer is too shallow)
lean_deg = 0; // [0:1:45]
// Thickness of the base plate (also the rail thickness)
base_t = 4;
// Slot wall thickness
wall_t = 3.0;
// Lead-in chamfer on the top inside edge of every slot wall
chamfer = 1.6;
// Extra width added to each blade slot (total, not per side)
blade_clear = 3;
// Extra width added to each handle slot (total, not per side)
handle_clear = 2.5;
// Blade-slot wall height as a fraction of that blade's width
blade_wall_frac = 0.55;
// ...but never taller than this
blade_wall_max = 40;
// Handle-slot wall height above the saddle
handle_wall_h = 14;
// Saddle sits this far below the handle so the blade always rests on the base
handle_drop = 0.5;
// Thickness of the saddle floor (it is hollow underneath to save plastic)
saddle_t = 2.4;
// Minimum spacing between neighbouring blade slots
min_pitch = 12;
// Length of the blade cradle (along the spatulas)
blade_cradle_len = 60;
// Length of the handle cradle (along the spatulas)
handle_cradle_len = 50;
// Gap between the blade cradle and the back edge of the shortest blade
blade_end_margin = 12;
// Handle cradle stops this far short of the handle ends
handle_end_margin = 25;
// Base plate extends this far past the outermost slot walls
margin_y = 1.5;

/* [Rails and joints] */
// Rail width
rail_w = 14;
// Rail distance from the front/back edge of the base
rail_inset = 3;
// Dovetail width at the cradle face
dt_neck = 9;
// Dovetail length into each cradle
dt_len = 12;
// Clearance per side in the dovetail sockets (0.15-0.25 for most FDM printers)
fit_clear = 0.2;

/* [Test print] */
// Length of the test slices
test_len = 10;

/* [Hidden] */
// ---------------------------------------------------------------------
//  SPATULA TABLE - one row per slot, front of the drawer first.
//  All values in mm.  Measure each spatula LYING FLAT on the counter:
//
//   name        label only
//   blade_len   blade length, tip to where the neck starts
//   blade_w     blade width (short side) - becomes its HEIGHT when standing
//   blade_t     blade thickness (metal)
//   neck_len    length of the neck between blade and handle
//   crank       how far the CENTRE of the handle sits above the blade's
//               plane (lay it flat: height of handle centre off the counter).
//               0 = straight spatula. Negative = shift that handle toward
//               the front instead of the back.
//   handle_len  handle length
//   handle_w    handle width seen from above - becomes its height when standing
//   handle_t    handle thickness seen from the side
//   [handle_ctr] optional: height of the handle centre above the blade's edge
//               when standing. Default = blade_w / 2 (neck centred on blade).
//
//  v2 (2026-12-02): lengths and handle thickness read from your tape photos;
//  BLADE WIDTH and CRANK are still estimates - please measure those.
// ---------------------------------------------------------------------
//   name                     blade_len blade_w blade_t neck crank handle_len handle_w handle_t
SPATULAS = [
  ["Scraper (straight)",         102,    64,    1.5,   25,    0,     100,      24,     17],
  ["Angled-tip offset spatula",  184,    64,    1.2,   33,   22,     100,      24,     17],
  ["Slotted offset spatula",     184,    64,    1.2,   33,   22,     100,      24,     17],
  ["Round-tip offset spatula",   184,    64,    1.2,   33,   22,     100,      24,     17],
];

// ======================= derived values ==============================
SP = SPATULAS;
N  = len(SP);
function nm(i) = SP[i][0];
function bl(i) = SP[i][1];
function bw(i) = SP[i][2];
function bt(i) = SP[i][3];
function nl(i) = SP[i][4];
function cr(i) = SP[i][5];
function hl(i) = SP[i][6];
function hw(i) = SP[i][7];
function ht(i) = SP[i][8];
function hc(i) = len(SP[i]) > 9 ? SP[i][9] : bw(i) / 2;   // handle centre height

ca = cos(lean_deg);
sa = sin(lean_deg);

function gb(i)    = bt(i) + blade_clear;                     // blade slot gap
function gh(i)    = ht(i) + handle_clear;                    // handle slot gap
function sad(i)   = max(0, hc(i) - hw(i) / 2 - handle_drop); // saddle height (local)
function bwall(i) = min(blade_wall_max, blade_wall_frac * bw(i));
function htop(i)  = sad(i) + handle_wall_h;

// Spacing between consecutive slots: blade walls must not overlap, and the
// (sideways-shifted) handle walls must not overlap. Neighbouring slots may
// share one wall.
function step(i) = max(min_pitch,
                       (gb(i) / 2 + gb(i + 1) / 2 + wall_t) / ca,
                       (gh(i) / 2 + gh(i + 1) / 2 + wall_t + cr(i) - cr(i + 1)) / ca);
function sy(i) = i <= 0 ? 0 : sy(i - 1) + step(i - 1);       // slot origin (Y)

// Local slot frame (u = sideways, v = up the blade) -> drawer (Y, Z)
function py(i, u, v) = sy(i) + u * ca + v * sa;
function pz(i, u, v) = base_t - u * sa + v * ca;

function flat(l) = [for (a = l) for (b = a) b];

BLADE_PTS  = [for (i = [0:N-1]) for (u = [-gb(i)/2 - wall_t, gb(i)/2 + wall_t])
                for (v = [0, bwall(i)]) [py(i, u, v), pz(i, u, v)]];
HANDLE_PTS = [for (i = [0:N-1]) for (u = [cr(i) - gh(i)/2 - wall_t, cr(i) + gh(i)/2 + wall_t])
                for (v = [0, htop(i)]) [py(i, u, v), pz(i, u, v)]];
ALL_PTS = concat(BLADE_PTS, HANDLE_PTS);

Y0 = min([for (p = ALL_PTS) p[0]]) - margin_y;
Y1 = max([for (p = ALL_PTS) p[0]]) + margin_y;
ZB = max(concat([base_t], [for (p = BLADE_PTS)  p[1]]));   // blade cradle height
ZH = max(concat([base_t], [for (p = HANDLE_PTS) p[1]]));   // handle cradle height

// Along X: handle butts sit at X = 0
hx1 = -handle_end_margin;
hx0 = hx1 - handle_cradle_len;
bx1 = -max([for (i = [0:N-1]) hl(i) + nl(i)]) - blade_end_margin;
bx0 = bx1 - blade_cradle_len;
TIP = -max([for (i = [0:N-1]) hl(i) + nl(i) + bl(i)]);        // furthest blade tip
SHORT_TIP = -min([for (i = [0:N-1]) hl(i) + nl(i) + bl(i)]);  // nearest blade tip
RAIL_LEN = hx0 - bx1;
zone_depth = front_to_tray;
// Drawer reference lines in rack coordinates (preview + checks)
YF  = Y0 - front_gap;                 // inside face of the drawer front
XW  = handle_wall_gap;                // inside face of the right wall
YR = [Y0 + rail_inset + rail_w / 2, Y1 - rail_inset - rail_w / 2];

// Tallest point of any spatula (from drawer floor)
SPAT_TOP = max(flat([for (i = [0:N-1]) concat(
    [for (u = [-bt(i)/2, bt(i)/2]) pz(i, u, bw(i))],
    [for (u = [cr(i) - ht(i)/2, cr(i) + ht(i)/2]) pz(i, u, hc(i) + hw(i)/2)])]));

// ========================= 2D profiles ===============================
module place(i) translate([sy(i), base_t]) rotate(-lean_deg) children();

// Sweep a convex 2D shape straight down (so every wall is supported)
module sweep() hull() { children(); translate([0, -1000]) children(); }

// One slot wall with a lead-in chamfer on its top inside corner
module wall_poly(cu, g, top, side) {
    t = wall_t;
    c = min(chamfer, t - 0.4);
    pts = [[-g/2 - t, -base_t], [-g/2, -base_t], [-g/2, top - c], [-g/2 - c, top], [-g/2 - t, top]];
    translate([cu, 0]) {
        if (side < 0) polygon(pts);
        else mirror([1, 0]) polygon(pts);
    }
}

module base_strip() translate([Y0, 0]) square([Y1 - Y0, base_t]);
module upper_half() translate([Y0 - 200, 0]) square([Y1 - Y0 + 400, 1000]);

module blade_profile() {
    difference() {
        intersection() {
            union() {
                base_strip();
                for (i = [0:N-1]) {
                    sweep() place(i) wall_poly(0, gb(i), bwall(i), -1);
                    sweep() place(i) wall_poly(0, gb(i), bwall(i), +1);
                    sweep() place(i) translate([-gb(i)/2 - wall_t, -base_t])
                                         square([gb(i) + 2 * wall_t, base_t]);
                }
            }
            upper_half();
        }
        for (i = [0:N-1]) place(i) translate([-gb(i)/2, 0]) square([gb(i), 1000]);
    }
}

module handle_profile() {
    difference() {
        intersection() {
            union() {
                base_strip();
                for (i = [0:N-1]) {
                    sweep() place(i) wall_poly(cr(i), gh(i), htop(i), -1);
                    sweep() place(i) wall_poly(cr(i), gh(i), htop(i), +1);
                    // saddle floor: a bridge between the two walls, hollow below
                    // (solid if it would sit almost on the base anyway)
                    if (sad(i) - saddle_t < 3)
                        sweep() place(i) translate([cr(i) - gh(i)/2 - wall_t, -base_t])
                                             square([gh(i) + 2 * wall_t, sad(i) + base_t]);
                    else
                        place(i) translate([cr(i) - gh(i)/2 - 0.01, sad(i) - saddle_t])
                                     square([gh(i) + 0.02, saddle_t]);
                }
            }
            upper_half();
        }
        for (i = [0:N-1]) place(i) translate([cr(i) - gh(i)/2, sad(i)]) square([gh(i), 1000]);
    }
}

// ========================= 3D parts ==================================
// Extrude a (Y,Z) profile along +X starting at x0
module ext_x(x0, len) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(len) children();

// Dovetail outline: opens at x = 0, widens toward +x
module dovetail2d(clr) polygon([[-0.01, -(dt_neck/2 + clr)], [dt_len + clr, -(rail_w/2 + clr)],
                                [dt_len + clr,  rail_w/2 + clr], [-0.01,  dt_neck/2 + clr]]);

module blade_cradle_raw()  ext_x(bx0, bx1 - bx0) blade_profile();
module handle_cradle_raw() ext_x(hx0, hx1 - hx0) handle_profile();

module blade_cradle() difference() {
    blade_cradle_raw();
    for (y = YR) translate([bx1, y, -1]) mirror([1, 0, 0])
        linear_extrude(base_t + 1.3) dovetail2d(fit_clear);
}
module handle_cradle() difference() {
    handle_cradle_raw();
    for (y = YR) translate([hx0, y, -1]) linear_extrude(base_t + 1.3) dovetail2d(fit_clear);
}

module rail_at(y) translate([0, y, 0]) {
    translate([bx1, -rail_w/2, 0]) cube([RAIL_LEN, rail_w, base_t]);
    translate([bx1, 0, 0]) mirror([1, 0, 0]) linear_extrude(base_t) dovetail2d(0);
    translate([hx0, 0, 0]) linear_extrude(base_t) dovetail2d(0);
}

module rack() {
    blade_cradle();
    handle_cradle();
    for (y = YR) rail_at(y);
}

module one_piece() {
    blade_cradle_raw();
    handle_cradle_raw();
    for (y = YR) translate([bx1 - 1, y - rail_w/2, 0]) cube([RAIL_LEN + 2, rail_w, base_t]);
}

// ---- print orientations: cradles stand on their end, so every layer is
//      the same profile -> no supports and the slot walls are strongest.
module blade_cradle_print()
    rotate([-90, 0, 0]) rotate([0, 0, -90]) translate([-bx0, 0, 0]) blade_cradle();
module handle_cradle_print()   // flipped so the dovetail sockets face up
    translate([0, 0, hx1 - hx0]) mirror([0, 0, 1])
        rotate([-90, 0, 0]) rotate([0, 0, -90]) translate([-hx0, 0, 0]) handle_cradle();
module rail_print() translate([-bx1 + dt_len, rail_w/2, 0]) rail_at(0);

module plate() {
    translate([-Y0, 0, 0]) blade_cradle_print();
    translate([-Y0, ZB + 8, 0]) handle_cradle_print();
    for (k = [0, 1]) translate([0, ZB + ZH + 16 + k * (rail_w + 6), 0]) rail_print();
}

module test_fit() {
    translate([-Y0, 0, 0]) linear_extrude(test_len) blade_profile();
    translate([-Y0, ZB + 6, 0]) linear_extrude(test_len) handle_profile();
}

// ========================= ghost spatulas ============================
module spatula_local(i, which = "all") {
    xt = -(hl(i) + nl(i) + bl(i));   // blade tip
    xb = -(hl(i) + nl(i));           // blade back edge
    xh = -hl(i);                     // handle start
    r  = min(8, bw(i) / 4);
    if (which != "handle") {
        translate([xt, 0, 0]) rotate([90, 0, 0]) linear_extrude(bt(i), center = true)
            offset(r = r, $fn = 24) offset(delta = -r) square([bl(i), bw(i)]);
        hull() {
            translate([xb - 1, 0, hc(i)]) cube([2, 2, min(16, bw(i) * 0.4)], center = true);
            translate([xh,     cr(i), hc(i)]) cube([2, 2, min(12, hw(i) * 0.6)], center = true);
        }
    }
    if (which != "steel")
        translate([xh, cr(i) - ht(i)/2, hc(i) - hw(i)/2]) cube([hl(i), ht(i), hw(i)]);
}
module spatulas(which = "all", lift = 0) {
    for (i = [0:N-1])
        translate([0, sy(i), base_t + lift]) rotate([-lean_deg, 0, 0]) spatula_local(i, which);
}

// ========================= drawer context (preview only) =============
module drawer_floor() translate([XW - drawer_inner_w, YF, -3]) cube([drawer_inner_w, 260, 3]);
module drawer_walls() {
    translate([XW, YF - 12, -3]) cube([12, 272, drawer_clearance + 3]);                          // right wall
    translate([XW - drawer_inner_w, YF - 12, -3]) cube([drawer_inner_w + 12, 12, drawer_clearance + 3]); // box front
}
module drawer_tray()   // black cutlery tray
    translate([XW - tray_w, YF + front_to_tray, 0]) cube([tray_w, 240, 50]);
module drawer_bamboo() // bamboo organizer
    translate([XW - drawer_inner_w, YF + front_to_bamboo, 0]) cube([drawer_inner_w - tray_w - 4, 200, 60]);
module drawer_bowl()
    translate([XW - zone_length - 72, YF + 78, 0]) difference() {
        cylinder(d = 145, h = 72, $fn = 72);
        translate([0, 0, 3]) cylinder(d = 139, h = 80, $fn = 72);
    }

// ========================= report ====================================
for (i = [0:N-1])
    echo(str("RACK slot ", i + 1, " [", nm(i), "]  blade slot Y=", sy(i),
             "  handle slot Y=", py(i, cr(i), 0),
             "  blade gap=", gb(i), "  handle gap=", gh(i),
             "  saddle height above drawer floor=", pz(i, cr(i), sad(i))));
echo(str("RACK footprint (L x D) = ", hx1 - bx0, " x ", Y1 - Y0, " mm;  blade cradle ",
         bx1 - bx0, " x ", Y1 - Y0, " x ", ZB, ";  handle cradle ", hx1 - hx0, " x ",
         Y1 - Y0, " x ", ZH, ";  rails ", RAIL_LEN + 2 * dt_len, " x ", rail_w, " x ", base_t));
echo(str("RACK tallest spatula point above drawer floor = ", SPAT_TOP,
         " mm (drawer clearance set to ", drawer_clearance, ")"));
echo(str("RACK spatulas + rack occupy ", -TIP, " mm (L) x ", Y1 - Y0, " mm (D)"));
if (SPAT_TOP > drawer_clearance)
    echo(str("RACK WARNING: spatulas stand ", SPAT_TOP, " mm tall but the drawer clearance is ",
             drawer_clearance, " mm. Increase lean_deg."));
if (-TIP > zone_length) echo("RACK WARNING: spatulas are longer than zone_length.");
if (Y1 - Y0 + front_gap > zone_depth)
    echo(str("RACK WARNING: rack (", Y1 - Y0, " mm + ", front_gap, " mm gap) is deeper than the ",
             zone_depth, " mm in front of the tray."));
echo(str("RACK depth spare in front of the tray = ", zone_depth - (Y1 - Y0) - front_gap, " mm"));
echo(str("RACK blade tips reach ", -TIP + handle_wall_gap, " mm from the right wall (glass bowl at ",
         zone_length, " mm)"));
if (bx0 < SHORT_TIP + 10)
    echo("RACK WARNING: the shortest blade does not fully cover the blade cradle - shorten blade_cradle_len.");
if (hx0 < -min([for (i = [0:N-1]) hl(i)]) + 5)
    echo("RACK WARNING: the handle cradle extends past the shortest handle - shorten handle_cradle_len.");
if (hx1 - bx0 > max(bed) || Y1 - Y0 > min(bed))
    echo("RACK NOTE: one_piece does not fit the bed - print the cradles and rails separately.");

// ========================= output ====================================
if (part == "assembled") {
    color("#5aa9a1") rack();
    color("#c9ced3", 0.9) spatulas("steel");
    color("#222222", 0.9) spatulas("handle");
}
else if (part == "rack")            rack();
else if (part == "blade_cradle_in_place")  blade_cradle();
else if (part == "handle_cradle_in_place") handle_cradle();
else if (part == "blade_cradle")    blade_cradle_print();
else if (part == "handle_cradle")   handle_cradle_print();
else if (part == "rail")            rail_print();
else if (part == "one_piece")       one_piece();
else if (part == "plate")           plate();
else if (part == "test_fit")        test_fit();
else if (part == "spatulas")        spatulas();
else if (part == "spatula_steel")   spatulas("steel");
else if (part == "spatula_handles") spatulas("handle");
else if (part == "drawer_floor")    drawer_floor();
else if (part == "drawer_walls")    drawer_walls();
else if (part == "drawer_tray")     drawer_tray();
else if (part == "drawer_bamboo")   drawer_bamboo();
else if (part == "drawer_bowl")     drawer_bowl();
else if (part == "clash")           intersection() { rack(); spatulas(lift = 0.05); }
