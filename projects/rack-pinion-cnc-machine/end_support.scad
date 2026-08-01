// MPR&P-V3 Alpha3 beam end support. piece = "left" | "right" (exact z-mirror
// across the beam midplane z=175; the part is chiral, both are needed).
// Assembly frame. Matches Alpha3/end_support-left.3mf / -right.3mf.
use <helpers.scad>
include <params.scad>

piece = "left";

es_thick = 25;
es_inner_z = -3;                // inner (beam-side) face, left part
es_wall_r = 22.75;              // rail seat inradius 11.75 + 11 wall
es_base_y = -81.6359;           // top of foot bar
es_table_y = -103.1826;         // table plane
es_base_w = 160;
es_base_cx = 12.2687;           // foot bar center = midpoint of side walls
es_foot_hole_d = 9;
es_foot_hole_x = [-57.5093, 82.0467];
beam_mid_z = 175;

module hex_seat_2d() {
  polygon([for (k = [0 : 5]) hex_seat_r * [cos(30 + 60 * k), sin(30 + 60 * k)]]);
}

module end_support_2d() {
  hull() for (k = [0 : 2]) translate(rail_center(k)) circle(r = es_wall_r, $fn = 60);
  // side walls (vertical tangents) down to the foot bar
  polygon([[rail_center(1)[0] - es_wall_r, es_base_y],
           [rail_center(1)[0] - es_wall_r, rail_center(1)[1]],
           [rail_center(0)[0] + es_wall_r, rail_center(0)[1]],
           [rail_center(0)[0] + es_wall_r, es_base_y]]);
  // foot bar
  txy([es_base_cx, es_table_y]) sq([es_base_w, es_base_y - es_table_y], [1, 0]);
}

// left part solid, outer face at z=0 (local), spans 0..25
module end_support_body() {
  difference() {
    linear_extrude(es_thick, convexity = 8) end_support_2d();
    for (k = [0 : 2]) translate(rail_center(k)) {
      tz(-1) cylinder(d = hex_seat_thru_d, h = es_thick + 2);        // through
      tz(es_thick - hex_seat_depth) linear_extrude(hex_seat_depth + 1)
        hex_seat_2d();                                               // seat pocket
    }
    for (p = [[0, 0], rack_rod_xy]) translate(p) {
      tz(-1) cylinder(d = rod_clear_d, h = es_thick + 2);            // rod hole
      tz(-1) cylinder(d = rod_cb_d, h = rod_cb_depth + 1);           // nut recess
    }
    for (x = es_foot_hole_x)                                          // table bolts
      translate([x, es_table_y - 1, es_thick / 2]) rx(-90)
        cylinder(d = es_foot_hole_d, h = es_base_y - es_table_y + 2);
  }
}

module end_support(piece) {
  if (piece == "left") tz(es_inner_z - es_thick) end_support_body();
  else translate([0, 0, 2 * beam_mid_z]) mz() tz(es_inner_z - es_thick) end_support_body();
}

end_support(piece);
