// MPR&P-V3 Alpha3 wrap-around core, three-piece pinwheel.
//   piece = "core1" | "core2" | "core3", wide = true | false
// Exported-core frame (rails at (24.5374,±42.5), (−49.0748,0)); rotate the
// whole group 180° about Z to mate the beam parts. See findings/cores.md.
use <helpers.scad>
include <params.scad>

piece = "core3";
wide = true;
WIDE = wide;   // file-scope alias (the core() param below shadows 'wide')

// ---- core constants (measured; see analysis/findings/cores.md) ----
crail = [24.5374, 42.5];        // core3's rail (rail_60)
bore_r = rail_r + 1.0;          // 12.75 bore around the rail
slab = 25.4;                    // 1" slab thickness
env_r = bore_r + slab;          // 38.15 outer envelope about the rail
face_x = 54.6874;               // front (tool) face
wall_x = crail[0] + bore_r;     // 37.2874 inner wall, 1.0 off the rail
step_x = crail[0] + env_r;      // 62.6874 outer corner
roof_y = 72.65;                 // roof flat
bolt_off = crail[0] + rail_r + 11;  // 47.2874: bolt axes, 608 tangent to rail
end_w30 = 30.0;                 // end-face plane (w30 = x cos30 + y sin30)
edge_y = -28.0;                 // slab-edge face (2.0 gap to neighbour's end)

zhi = 147.5;
function _zlo(w) = w ? -2.5 : 53.5;             // part z extent start
function _zb(w) = [_zlo(w) + 17, zhi - 17];     // bolt levels
function _bc(w) = (_zlo(w) + zhi) / 2;          // window band center
band_h = 29.6;                  // window band height
// roof flat spans the middle; shell stays fully round over the bolt bands
// (the apparent mid-band narrowing is the channel cuts, not the roof)
function _roofz(w) = [[_zlo(w) + 32.5, zhi - 32.5]];
function _gridz(w) = w ? [32.5, 112.5] : [60.5, 88.5, 112.5, 140.5];

function arcp(c, r, a0, a1, n = 48) =
  [for (i = [0 : n]) c + r * [cos(a0 + (a1 - a0) * i / n), sin(a0 + (a1 - a0) * i / n)]];

// master profile, full round shell (roof flat cut separately, z-dependent)
module core3_2d() {
  polygon(concat(
    [[face_x, edge_y], [face_x, 30.2], [step_x, 30.2]],
    arcp(crail, env_r, 0, 120),                      // outer shell to tangent
    [[-5.3629, 69.2889]],                            // outer arm face u30=62.6874
    [[7.3371, 47.2918]],                             // end face w30=30
    arcp(crail, bore_r, 120, 0),                     // rail bore
    [[wall_x, edge_y]]
  ));
}

module hex_prism_af(af, h) {   // point-up hexagon extruded along +Y (local)
  r = af / 2 / cos(30);
  rx(-90) linear_extrude(h)
    polygon([for (k = [0 : 5]) r * [cos(30 + 60 * k), sin(30 + 60 * k)]]);
}

// Ø8 bolt bore along the channel axis (subtracted again after the bosses
// are added back, so the bore passes through the boss cones)
module channel_bore() {
  rx(-90) tz(-29) cylinder(d = 8, h = 59 + 29 + 0.01);
}

// full channel subtractions along +Y axis at x=0 (absolute x = bolt_off);
// cavity side openings span absolute x 37.2874..58.2256, 1x1 45deg chamfers
module channel_neg(hexed) {
  rx(-90) tz(-29) cylinder(d = 8, h = 59 + 29 + 0.01);      // bolt bore, full run
  // bearing cavity: box, 24 tall (z +-12), +-12-ish about the axis, 9 wide;
  // reaches past the inner wall into the rail bore (clears the tangent
  // crescents so the bearing OD can touch the rail)
  translate([-13, 38, -12]) cube([25, 9, 24]);
  // outer end: hex head captive pocket on the axis-B side of each core;
  // plain deep access recess (nut side, socket reaches through) on axis A
  if (hexed) {
    ty(59) hex_prism_af(13.0004, 6.0);
    rx(-90) tz(65) cylinder(d = 20, h = 20);
  } else
    rx(-90) tz(59) cylinder(d = 20, h = 26);
}

// bearing-seat bosses (added back inside the cavity)
module channel_boss() {
  for (yb = [38, 47]) ty(yb)
    rx(yb == 38 ? -90 : 90) cylinder(d1 = 12, d2 = 10, h = 1);
}

// place channel k at level z: k=0 axis A (dir +Y at x=47.2874); k=1 axis B
// (dir 30deg at u120-offset 47.2874) = axis A mirrored across the 60deg
// rail direction (core3's two channels are mirror images, not rotations)
module place_channel(k, z) {
  tz(z) {
    if (k == 0) tx(bolt_off) children();
    else rz(120) my() tx(bolt_off) children();
  }
}

// hex1: whether the k=1 (axis B) channel outer end carries the hex pocket.
// Pinwheel hex ends: axis B hex on core3, axis C hex on core2, axis A none —
// so core1 = rot120(core3) with hex1=false (plain Ø20 recess to w=59), and
// no other differences (§8.1's "deleted bulge" was this plain end).
// band: whether the window band exists (false for core1-narrow only)
module core3_body(hex1 = true, band = true, w = wide) {
  zlo = _zlo(w); H = zhi - zlo; zb = _zb(w);
  band_c = _bc(w); roof_z = _roofz(w); grid_z = _gridz(w);
  difference() {
    union() {
      difference() {
        linear_extrude(H) core3_2d();
        // roof flat, banded (bolt-band shells stay fully round on every core)
        for (r = roof_z) if (r[1] > r[0])
          translate([-100, roof_y, r[0] - zlo])
            cube([250, 100, r[1] - r[0]]);
        // window band: corner block cut back to the front face
        if (band)
          translate([face_x, -100, band_c - zlo - band_h / 2])
            cube([100, 250, band_h]);
        for (z = zb) for (k = [0, 1]) place_channel(k, z - zlo) channel_neg(hexed = k == 1 && hex1);
        // front M6 grid
        for (y = [-11.5, 13.5], z = grid_z) translate([0, y, z - zlo]) {
          tx(45.2874 - 0.01) ry(90) cylinder(d = 6.6, h = face_x - 45.2874 + 0.02);
          if (w || z == 88.5 || z == 112.5)
            tx(wall_x - 0.01) rz(-90) hex_prism_af(10.0, 8.02);  // nut trap thru wall
          else
            tx(wall_x - 0.01) ry(90) cylinder(d = 11.25, h = 8.02);  // counterbore
        }
      }
      for (z = zb) for (k = [0, 1]) place_channel(k, z - zlo) channel_boss();
    }
    for (z = zb) for (k = [0, 1]) place_channel(k, z - zlo) channel_bore();
  }
}

// ---- core2 (its own design, NOT rot240 or mirror of core3) ----
// Modeled in the rot240 frame F (X = w240 dir, Y = -u150 dir), then rotated
// 240 into assembly position. In F it shares core3's hook: same bore/envelope
// arcs about crail, wall x=37.2874, edge y=-28, end face w30=30, outer arm
// face w120=62.6874. Differences: no front block/54.6874 face -- its own face
// is x=43.2874 (6.0 wall) between shoulders y=+-27, kept full-depth only near
// the bolt bands and as a mid bar; the face wall carries two stadium windows
// and eight screw slots instead of the M6 grid; the roof flat is the tilted
// plane w30=72.65 (world y=-72.65 after rz240); the hexed/plain channel ends
// are swapped vs core3 (mirror-image role in the pinwheel).
c2_face = wall_x + 6.0;         // 43.2874 own mounting face (6.0 wall)
c2_shoulder = 27.0;             // face spans y=-27..27; block beyond
c2_keep = 5.0;                  // face block kept to 5.0 past bolt levels
c2_bar_h = 6.0;                 // full-depth bar across the face, mid-height
c2_win_r = 11.5;                // stadium windows in the face wall
c2_win_y = 3.9831;              // window end-circle centers y=+-3.9831
c2_win_dz = 28.0;               // window centers at band_c -+ 28
c2_slot_r = 1.6;                // screw slots (Ø3.2) through the face wall
c2_slot_y = [11.5, 19.5];       // slot end centers (and mirrored pair)
c2_slot_dz = [12.5, 43.5];      // slot rows at band_c -+ 12.5 and -+ 43.5

module core2_2d() {
  polygon(concat(
    [[step_x, edge_y]],
    arcp(crail, env_r, 0, 120),                      // outer shell to tangent
    [[-5.3629, 69.2889]],                            // outer arm face w120=62.6874
    [[7.3371, 47.2918]],                             // end face w30=30
    arcp(crail, bore_r, 120, 0),                     // rail bore
    [[wall_x, edge_y]]
  ));
}

module core2_body(w = wide) {
  zlo = _zlo(w); H = zhi - zlo; zb = _zb(w);
  band_c = _bc(w); roof_z = _roofz(w);
  // face z-schedule: blocks kept to 5.0 past the bolt levels on both parts;
  // wide adds the mid bar and a second window/slot-row pair below (narrow's
  // face features coincide with the wide part's upper half: window 89..112,
  // slot rows 85/116)
  face_zr = w
    ? [[zb[0] + c2_keep - zlo, band_c - zlo - c2_bar_h / 2],
       [band_c - zlo + c2_bar_h / 2, zb[1] - c2_keep - zlo]]
    : [[zb[0] + c2_keep - zlo, zb[1] - c2_keep - zlo]];
  win_zc = w ? [band_c - c2_win_dz, band_c + c2_win_dz] : [band_c];
  slot_zc = w ? [for (d = c2_slot_dz, s = [-1, 1]) band_c + s * d]
                 : [band_c - 15.5, band_c + 15.5];
  difference() {
    union() {
      difference() {
        linear_extrude(H) core2_2d();
        // roof flat: tilted plane w30 = 72.65, banded like core3's roof
        for (r = roof_z) if (r[1] > r[0])
          rz(30) translate([roof_y, -150, r[0] - zlo])
            cube([100, 300, r[1] - r[0]]);
        // own face cut back to c2_face between the shoulders
        for (r = face_zr)
          translate([c2_face, -c2_shoulder, r[0]]) cube([100, 2 * c2_shoulder, r[1] - r[0]]);
        // stadium windows through the face wall
        for (zc = win_zc) tz(zc - zlo)
          hull() ty([-c2_win_y, c2_win_y])
            tx(wall_x - 1) ry(90) cylinder(r = c2_win_r, h = 8);
        // screw slots (both columns)
        for (zc = slot_zc) tz(zc - zlo)
          my([0, 1]) hull() ty(c2_slot_y)
            tx(wall_x - 1) ry(90) cylinder(r = c2_slot_r, h = 8);
        // window band: corner block cut to the plane w120 = 54.6874
        // (world x = 54.6874 after rz240, the y-mirror of core3's band cut)
        rz(120) translate([face_x, -150, band_c - zlo - band_h / 2])
          cube([100, 300, band_h]);
        // channels: k=0 hexed, k=1 plain (swapped vs core3)
        for (z = zb) for (k = [0, 1]) place_channel(k, z - zlo) channel_neg(hexed = k == 0);
      }
      for (z = zb) for (k = [0, 1]) place_channel(k, z - zlo) channel_boss();
    }
    for (z = zb) for (k = [0, 1]) place_channel(k, z - zlo) channel_bore();
  }
}

module core(piece, wide = WIDE) {
  tz(_zlo(wide)) {
    if (piece == "core3") core3_body(w = wide);
    if (piece == "core1") rz(120) core3_body(hex1 = false, band = wide, w = wide);
    if (piece == "core2") rz(240) core2_body(w = wide);
  }
}

core(piece, wide);
