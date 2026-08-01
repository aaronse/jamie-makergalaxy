// MPR&P-V3 Alpha3 Z-lift carriage: geometry shared by z_lift_plate.scad and
// z_tool_plate.scad (the two exports are identical except the central face
// hole pattern). Assembly frame as exported. `use <>` this file and difference
// the face pattern out of zp_body().
use <helpers.scad>

// ---- shared carriage constants (measured; see findings/zlift.md) ----
zpc_rail_lo = [84.5877, 58];    // rail axes (|| Y)
zpc_rail_hi = [84.5877, 143];
zpc_zmid = 100.5;
zpc_env_r = 38.1478;            // outer silhouette radius about the rails
zpc_bore_r = 12.75;             // rail bores (1.0 clearance)
zpc_web_x = 97.338;             // rail-side web face (tangent to the bores)
zpc_face_x = 114.738;           // central face plate
zpc_tower_x = 122.738;          // end towers = common +x tangent plane
zpc_y = [-78.864, 101.136];     // plate length 180
zpc_ymid = 11.136;              // y mirror plane
// C-opening: 60 deg cut lines from (68.624, 23.350) up-right to the bore
zpc_ll = [68.624, 23.350];      // line / outer-arc junction (lower)
zpc_lj = [81.489, 45.632];      // line / bore junction (lower)
// central face plate y-extent, 45 deg chamfered into the towers
zpc_facep_y = [-38.564, 60.836];
// rack ledge (lower half only)
zpc_ledge_x = 86.941;
zpc_ledge_z = [75.801, 88.301];
zpc_rack_hole_z = 82.051;
zpc_rack_hole_ys = [-63.864, -38.864, -13.864, 36.136, 61.136, 86.136];
// bearing columns
zpc_axle_x = 107.338;
zpc_axle_ys = [-61.864, 84.136];
zpc_axle_bore_z = [41.5, 159.5]; // O8 bore, O20 end recesses / access bores
zpc_void_z = [53.5, 62.5];      // 608 pocket at the lower rail (upper mirror)
zpc_void_back_x = 119.338;
zpc_void_hw = 12;               // pocket y half-width
zpc_incl_sh = [87.37, 0, 29.81];  // inclined-counterbore shoulder center

function zp_web_x() = zpc_web_x;
function zp_face_x() = zpc_face_x;
function zp_ymid() = zpc_ymid;

function zp_arc(c, r, a0, a1, n = 48) =
  [for (i = [0 : n]) c + r * [cos(a0 + (a1 - a0) * i / n), sin(a0 + (a1 - a0) * i / n)]];

// regular hex, af across flats, vertices on local x (flats normal to y)
module zp_hex(af)
  polygon([for (k = [0 : 5]) af / cos(30) / 2 * [cos(60 * k), sin(60 * k)]]);

// main (x,z) profile: outer silhouette (two R38.15 arcs + tangent face) with
// the C-opening (60 deg lines + rail bores + web with rack ledge)
module zp_prof() {
  al = atan2(zpc_ll[1] - zpc_rail_lo[1], zpc_ll[0] - zpc_rail_lo[0]);  // -114.74
  aj = atan2(zpc_lj[1] - zpc_rail_lo[1], zpc_lj[0] - zpc_rail_lo[0]);  // -104.07
  m = [[1, 0], [0, -1]];
  zm = [0, 2 * zpc_zmid];       // p -> zm + m*p mirrors about z = zmid
  polygon(concat(
    [zpc_ll],
    zp_arc(zpc_rail_lo, zpc_env_r, al, 0, 72),           // lower outer arc
    zp_arc(zpc_rail_hi, zpc_env_r, 0, -al, 72),          // upper outer arc
    [zm + m * zpc_lj],                                   // upper 60 deg line
    zp_arc(zpc_rail_hi, zpc_bore_r, -aj, 0, 32),         // upper bore
    [[zpc_web_x, zpc_ledge_z[1]], [zpc_ledge_x, zpc_ledge_z[1]],
     [zpc_ledge_x, zpc_ledge_z[0]], [zpc_web_x, zpc_ledge_z[0]]],
    zp_arc(zpc_rail_lo, zpc_bore_r, 0, aj, 32)           // lower bore
  ));                           // closes with the lower 60 deg line
}

// towers-to-face trim: everything +x of the face plate between the 45 deg
// chamfer planes (through (face_x, facep_y), sloping into the towers)
module zp_face_trim() {
  linear_extrude(250, convexity = 2)
    polygon([[zpc_face_x, zpc_facep_y[0]], [zpc_face_x, zpc_facep_y[1]],
             [zpc_tower_x + 2, zpc_facep_y[1] + zpc_tower_x + 2 - zpc_face_x],
             [zpc_tower_x + 2, zpc_facep_y[0] - zpc_tower_x - 2 + zpc_face_x]]);
}

// 1.0-offset 60 deg relief over the bearing bands (print clearance step);
// (x,z) region above the offset line, capped below the ledge / at the web.
// (The exported part blends this into the outer arc with a rounded corner
// near (69, 24); approximated by the straight offset line — sub-mm slivers.)
module zp_relief_2d() {
  x0 = zpc_ll[0] + 2 / tan(60);
  polygon([[x0, zpc_ll[1]],
           [zpc_web_x, zpc_ll[1] + tan(60) * (zpc_web_x - x0)],
           [zpc_web_x, 74.5], [x0 - 12, 74.5], [x0 - 12, zpc_ll[1]]]);
}

module zp_bearing_column(ay) {
  txy([zpc_axle_x, ay]) {
    tz(zpc_axle_bore_z[0]) cylinder(d = 8, h = zpc_axle_bore_z[1] - zpc_axle_bore_z[0]);
    // O20 end recesses continued as the outer access bores through the skin
    tz(15) cylinder(d = 20, h = zpc_axle_bore_z[0] - 15);
    tz(zpc_axle_bore_z[1]) cylinder(d = 20, h = 186 - zpc_axle_bore_z[1]);
    tz(zpc_zmid) mz([0, 1]) tz(-zpc_zmid) {   // both rails
      difference() {
        // 608 pocket: 7.0 core, 1.0 bridging tiers with 45 deg chamfered
        // back wall (119.338 -> 118.338 at the tier faces)
        ty(zpc_void_hw) rx(90) linear_extrude(2 * zpc_void_hw)
          polygon([[95.5 - zpc_axle_x, zpc_void_z[0]],
                   [zpc_void_back_x - 1 - zpc_axle_x, zpc_void_z[0]],
                   [zpc_void_back_x - zpc_axle_x, zpc_void_z[0] + 1],
                   [zpc_void_back_x - zpc_axle_x, zpc_void_z[1] - 1],
                   [zpc_void_back_x - 1 - zpc_axle_x, zpc_void_z[1]],
                   [95.5 - zpc_axle_x, zpc_void_z[1]]]);
        // sacrificial print collars around the bore at the pocket faces
        tz(zpc_void_z[0]) cylinder(d1 = 12, d2 = 10, h = 1);
        tz(zpc_void_z[1] - 1) cylinder(d1 = 10, d2 = 12, h = 1);
      }
      // inclined M8 insertion counterbore, 30 deg below horizontal in the
      // y = ay plane: O20 from the vertical access pocket up to the shoulder,
      // O8 continuing up-left, ending exactly flush with the original 60 deg
      // C-face (13.01 = shoulder plane 60.76 - C-face plane 47.75)
      translate(zpc_incl_sh - [zpc_axle_x, 0, 0]) ry(120) {
        mz() tz(-0.01) cylinder(d = 8, h = 13.01 + 0.01);
        cylinder(d = 20, h = 20);
      }
    }
  }
}

module zp_rack_hole(y, deep = true) {
  translate([zpc_ledge_x - 1, y, zpc_rack_hole_z]) ry(90) {
    if (deep) {                 // pilot to x=100.941 plus drill tip
      cylinder(d = 4.499, h = 15);
      tz(15) cylinder(d1 = 4.499, d2 = 0, h = 1.352);
    } else                      // pilot blind at the web face plane
      cylinder(d = 4.499, h = zpc_web_x - zpc_ledge_x + 1);
  }
  // square-nut slot, open at the ledge top, 30 deg V bottom
  translate([90.941, y, 0]) ry(90) rz(90) linear_extrude(94.441 - 90.941)
    polygon([[-3.6, 90], [-3.6, 79.969], [0, 77.894], [3.6, 79.969], [3.6, 90]]);
}

// deep_inner_rack_holes: the lift plate drills all six rack pilots 14 deep;
// the tool plate stops the four inner ones at the web face (grid behind)
module zp_body(deep_inner_rack_holes = true) {
  difference() {
    ty(zpc_y[1]) rx(90) linear_extrude(zpc_y[1] - zpc_y[0], convexity = 8)
      zp_prof();
    zp_face_trim();
    for (ay = zpc_axle_ys) {
      zp_bearing_column(ay);
      // 60 deg relief band, both z halves, sparing a rib over the exit of
      // each inclined O8 hole (|dy| < 5, z ~35..42)
      difference() {
        ty(ay + zpc_void_hw)
          tz(zpc_zmid) mz([0, 1]) tz(-zpc_zmid)
            rx(90) linear_extrude(2 * zpc_void_hw) zp_relief_2d();
        ty(ay) tz(zpc_zmid) mz([0, 1]) tz(-zpc_zmid)
          translate([74, -5, 34.9]) cub([6.5, 10, 7.1]);
      }
    }
    for (y = zpc_rack_hole_ys)
      zp_rack_hole(y, deep_inner_rack_holes || abs(y - zpc_ymid) > 70);
  }
}
