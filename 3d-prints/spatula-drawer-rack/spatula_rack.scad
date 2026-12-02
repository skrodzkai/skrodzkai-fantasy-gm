// =====================================================================
//  SPATULA DRAWER COMB (v3)  -  holds spatulas standing on edge
//  Fully parametric.  Units: millimetres.  OpenSCAD 2021.01 or newer.
// =====================================================================
//
//  Drawer coordinates (looking down into the drawer):
//     X = along the drawer front.  X = 0 at the RIGHT wall, negative toward the bowl.
//     Y = 0 at the inside face of the drawer FRONT, positive toward the back.
//     Z = 0 at the drawer floor.
//
//  One comb sits in the strip along the drawer front, where all four blades
//  overlap. Each blade stands on its edge in its own slot and the handles
//  splay freely, matching the layout you chose:
//
//     slot 1  4" turner                handle -> right wall, swings toward the back
//     slot 2  scraper                  handle -> left (bowl side)
//     slot 3  3" turner                handle -> left, swings toward the back
//     slot 4  3" turner (perforated)   handle -> left, swings toward the back
//
//  Each spatula's balance point sits over its blade, so the handles need no
//  support: the comb only has to stop the blades tipping sideways.
//
//  The floor under each blade is only `trough_t` thick, so the 4" blade
//  stands 102.6 mm tall in a drawer with 108 mm (4.25 in) of usable height.
// =====================================================================

/* [Output] */
// What to render / export
part = "assembled"; // [assembled:Preview - comb + ghost spatulas, comb:PRINT - comb standing on end (recommended), comb_flat:PRINT - comb lying base-down, test_fit:PRINT - 10 mm test slice, comb_in_place:Comb in drawer position, spatulas:Ghost spatulas, spatula_steel:Ghost blades, spatula_handles:Ghost handles, drawer_floor:Drawer floor, drawer_walls:Drawer walls, drawer_tray:Black tray, drawer_bamboo:Bamboo organizer, drawer_bowl:Glass bowl, drawer_ceiling:Drawer ceiling (preview), clash:CHECK comb vs spatulas, clash_spatulas:CHECK spatula vs spatula, clash_drawer:CHECK spatulas vs drawer contents]

/* [Drawer - measured 2026-12-02] */
// Usable height inside the drawer (4.25 in)
drawer_clearance = 108;
// Inside width of the drawer (~22.3 in)
drawer_inner_w = 566;
// Free depth in front of the black tray (~4.65 in at the right wall, ~5.0 in mid-tray)
front_to_tray = 118;
// Free depth in front of the bamboo organizer (~6.1 in)
front_to_bamboo = 155;
// Width of the black tray, from the right wall (~12.4 in)
tray_w = 315;
// Glass bowl diameter (~5.5 in)
bowl_d = 140;
// Gap between the glass bowl and the LEFT wall (push it against the wall)
bowl_wall_gap = 2;
// Gap between the glass bowl and the drawer front
bowl_front_gap = 2;
// Printer bed size [X, Y]
bed = [256, 256];

/* [Comb placement] */
// Right end of the comb, measured from the right wall (7.2 in)
comb_from_wall = 183;
// Comb length along the drawer front (3 in)
comb_len = 76;

/* [Comb geometry] */
// Base thickness between the slots
base_t = 3;
// Floor thickness under each blade (kept thin to save height)
trough_t = 1.0;
// Slot wall (fin) thickness
fin_t = 2.6;
// Fin height above the drawer floor
fin_h = 42;
// The first slot's front fin stays low so it clears the drawer-pull screws
front_fin_h = 15;
// Lead-in chamfer on the top inside edge of each fin
chamfer = 1.4;
// Slot width = blade thickness + this (total, not per side)
gap_clear = 3;
// Base extends this far behind the last fin
back_margin = 1.5;

/* [Hidden] */
// ---------------------------------------------------------------------
//  SLOTS - front of the drawer first.
//    y        slot centre, measured from the inside of the drawer front
//             (positions copied from your mock-up)
//    blade_t  blade thickness
// ---------------------------------------------------------------------
//   name                        y    blade_t
SLOTS = [
  ["4in turner",                10,   1.5],
  ["Scraper",                   41,   1.2],
  ["3in turner",                69,   1.2],
  ["3in turner (perforated)",   94,   1.2],
];

// ---------------------------------------------------------------------
//  GHOST SPATULAS - only for previews and the fit checks.
//  Measured from your photos (2026-12-02); handle angles are approximate.
//   slot      index into SLOTS
//   tip       distance of the blade tip from the right wall (as in your mock-up)
//   dir       +1 = handle points toward the right wall, -1 = toward the bowl
//   blade     length, width at tip, width at back, corner radius
//   neck      length, width at the handle, sideways step at the handle
//   handle    length, swing angle (deg, toward the back), width, thickness
//   pitch     tilt (deg); the scraper rests on its tip corner and handle end
// ---------------------------------------------------------------------
//         slot tip  dir  bl    w_tip  w_back r   nl  nw  no  hl   ha  hw  ht    pitch
SPATS = [
  [0,      338,  1,   168,  101.6, 101.6, 4,  41, 20, 15, 135, 33, 25, 16.5, 0],
  [1,      160, -1,   112,  101.6, 33,    3,   0, 33,  0, 122,  0, 24, 16.5, 9.4],
  [2,       82, -1,   208,  76.2,  76.2, 14,  28, 20, 12, 112, 20, 24, 16.5, 0],
  [3,       82, -1,   208,  76.2,  76.2, 14,  28, 20, 12, 112, 20, 24, 16.5, 0],
];

// ======================= derived values ==============================
N = len(SLOTS);
function sy(i)  = SLOTS[i][1];
function sbt(i) = SLOTS[i][2];
function gap(i) = sbt(i) + gap_clear;
function front_fin_y(i) = sy(i) - gap(i) / 2 - fin_t;     // front face of the slot's front fin
function back_fin_y(i)  = sy(i) + gap(i) / 2 + fin_t;     // back face of the slot's back fin

Y_BACK = back_fin_y(N - 1) + back_margin;
X1 = -comb_from_wall;            // right end of the comb
X0 = X1 - comb_len;              // left end of the comb

// ========================= comb profile ==============================
// A fin with its lead-in chamfer on the side that faces the slot
module fin(y0, h, gap_side) {
    c = min(chamfer, fin_t - 0.6);
    if (gap_side > 0)   // slot is on the +Y side (front fin)
        polygon([[y0, 0], [y0 + fin_t, 0], [y0 + fin_t, h - c], [y0 + fin_t - c, h], [y0, h]]);
    else                // slot is on the -Y side (back fin)
        polygon([[y0, 0], [y0 + fin_t, 0], [y0 + fin_t, h], [y0 + c, h], [y0, h - c]]);
}

module comb_profile() {
    difference() {
        union() {
            square([Y_BACK, base_t]);
            for (i = [0:N-1]) {
                fin(front_fin_y(i), i == 0 ? front_fin_h : fin_h, +1);
                fin(sy(i) + gap(i) / 2, fin_h, -1);
            }
        }
        for (i = [0:N-1]) translate([sy(i) - gap(i) / 2, trough_t]) square([gap(i), 1000]);
    }
}

// ========================= 3D parts ==================================
module comb_in_place() translate([X0, 0, 0]) rotate([90, 0, 90]) linear_extrude(comb_len) comb_profile();
module comb_print()    linear_extrude(comb_len) comb_profile();          // on end: every layer identical
module comb_flat()     translate([-X0, 0, 0]) comb_in_place();
module test_fit()      linear_extrude(10) comb_profile();

// ========================= ghost spatulas ============================
function sp(k, f) = SPATS[k][f];

// Local frame: x along the spatula from the tip, y toward the side the handle
// swings to, z up in the blade plane (blade centreline at z = 0).
module spatula_local(k, which = "all") {
    bl = sp(k,3); wt = sp(k,4); wb = sp(k,5); r = sp(k,6);
    nl = sp(k,7); nw = sp(k,8); no = sp(k,9);
    hl = sp(k,10); ha = sp(k,11); hw = sp(k,12); ht = sp(k,13);
    bt = sbt(sp(k,0));
    if (which != "handle") {
        rotate([90, 0, 0]) linear_extrude(bt, center = true)
            offset(r = r, $fn = 24) offset(delta = -r)
                polygon([[0, -wt/2], [bl, -wb/2], [bl, wb/2], [0, wt/2]]);
        if (nl > 0) hull() {
            translate([bl - 1, -bt/2, -wb/2]) cube([1, bt, wb]);
            translate([bl + nl - 1, no - bt/2, -nw/2]) cube([1, bt, nw]);
        }
    }
    if (which != "steel")
        translate([bl + nl, no, 0]) rotate([0, 0, ha]) translate([0, -ht/2, -hw/2]) cube([hl, ht, hw]);
}

module spatula(k, which = "all", lift = 0) {
    wt = sp(k,4); pitch = sp(k,14);
    // turners rest on the trough floor; the pitched scraper rests on its tip corner
    zc = (pitch == 0 ? trough_t : 0) + wt / 2 + lift;
    translate([-sp(k,1), sy(sp(k,0)), zc]) {
        if (sp(k,2) < 0) mirror([1, 0, 0]) pitched(wt, pitch) spatula_local(k, which);
        else pitched(wt, pitch) spatula_local(k, which);
    }
}
// tilt about the lower tip corner (positive = handle end down)
module pitched(wt, a) translate([0, 0, -wt/2]) rotate([0, a, 0]) translate([0, 0, wt/2]) children();

module spatulas(which = "all", lift = 0) for (k = [0:len(SPATS)-1]) spatula(k, which, lift);

// ========================= drawer context ============================
module drawer_floor()  translate([-drawer_inner_w, 0, -3]) cube([drawer_inner_w, 260, 3]);
module drawer_walls() {
    translate([0, -12, -3]) cube([12, 272, drawer_clearance + 3]);                               // right wall
    translate([-drawer_inner_w, -12, -3]) cube([drawer_inner_w + 12, 12, drawer_clearance + 3]);  // front
}
module drawer_tray()   translate([-tray_w, front_to_tray, 0]) cube([tray_w, 240, 50]);
module drawer_bamboo() translate([-drawer_inner_w, front_to_bamboo, 0]) cube([drawer_inner_w - tray_w - 4, 200, 60]);
BOWL_C = [-drawer_inner_w + bowl_wall_gap + bowl_d / 2, bowl_front_gap + bowl_d / 2];
module drawer_bowl()
    translate([BOWL_C[0], BOWL_C[1], 0]) difference() {
        cylinder(d = bowl_d, h = 72, $fn = 72);
        translate([0, 0, 3]) cylinder(d = bowl_d - 6, h = 80, $fn = 72);
    }
module drawer_ceiling() translate([-drawer_inner_w, -12, drawer_clearance]) cube([drawer_inner_w + 12, 272, 10]);
module drawer_contents() {
    drawer_walls(); drawer_tray(); drawer_bamboo(); drawer_bowl(); drawer_ceiling();
}

// ========================= report ====================================
for (i = [0:N-1])
    echo(str("COMB slot ", i + 1, " [", SLOTS[i][0], "]  centre ", sy(i), " mm from the drawer front,  slot width ", gap(i), " mm"));
echo(str("COMB size (L x D x H) = ", comb_len, " x ", Y_BACK, " x ", fin_h, " mm;  sits ",
         comb_from_wall, "-", comb_from_wall + comb_len, " mm from the right wall"));
echo(str("COMB spare depth in front of the black tray = ", front_to_tray - Y_BACK, " mm"));
echo(str("COMB 4in blade top = ", trough_t + sp(0,4), " mm (usable height ", drawer_clearance,
         " mm, clearance ", drawer_clearance - trough_t - sp(0,4), " mm)"));
for (k = [0:len(SPATS)-1]) {
    // blade coverage of the comb along X
    tip = -sp(k,1); bl = sp(k,3); dir = sp(k,2);
    lo = dir > 0 ? tip : tip - bl;  hi = dir > 0 ? tip + bl : tip;
    if (lo > X0 + 5 || hi < X1 - 5)
        echo(str("COMB WARNING: ", SLOTS[sp(k,0)][0], " blade does not span the whole comb - slide it or the comb."));
}
if (Y_BACK > front_to_tray) echo("COMB WARNING: comb is deeper than the space in front of the tray.");

// ========================= output ====================================
if (part == "assembled") {
    color("#5aa9a1") comb_in_place();
    color("#c9ced3", 0.9) spatulas("steel");
    color("#222222", 0.9) spatulas("handle");
}
else if (part == "comb")            comb_print();
else if (part == "comb_flat")       comb_flat();
else if (part == "test_fit")        test_fit();
else if (part == "comb_in_place")   comb_in_place();
else if (part == "spatulas")        spatulas();
else if (part == "spatula_steel")   spatulas("steel");
else if (part == "spatula_handles") spatulas("handle");
else if (part == "drawer_floor")    drawer_floor();
else if (part == "drawer_walls")    drawer_walls();
else if (part == "drawer_tray")     drawer_tray();
else if (part == "drawer_bamboo")   drawer_bamboo();
else if (part == "drawer_bowl")     drawer_bowl();
else if (part == "drawer_ceiling")  drawer_ceiling();
else if (part == "clash")           intersection() { comb_in_place(); spatulas(lift = 0.05); }
else if (part == "clash_spatulas")
    for (a = [0:len(SPATS)-2], b = [a+1:len(SPATS)-1])
        intersection() { spatula(a, lift = 0.05); spatula(b, lift = 0.05); }
else if (part == "clash_drawer")    intersection() { drawer_contents(); spatulas(lift = 0.05); }
