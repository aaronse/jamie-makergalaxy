// MPR&P-V3 Alpha3 Z-rail support: C-section bracket bolted to a core front
// face; V-groove arms pinch the two vertical EMT rails, base slab + tapered
// spigots capture the rail bottoms, inner wall carries the NEMA17 pinion
// motor. Assembly frame as exported. Matches Alpha3/z-rail_support.3mf.
use <helpers.scad>
include <params.scad>

zs_face_x = 54.6874;            // core front face plane
zs_zmid = 100.5;                // plane of symmetry
zs_rail_xz = [[84.5877, 58], [84.5877, 143]];  // vertical rail axes (|| Y)
zs_y = [-78.764, 162.136];      // profile prism extent (shoulder..top)
zs_slab_y0 = -82.864;           // base slab bottom (4.1 thick)

// main (x,z) cross-section: back wall + two V-groove arms, C open toward +x;
// V faces exactly tangent to the O23.5 rails (recess wall has a 0.02 draft
// step at x 83.94..90.46, kept as measured)
zs_prof = [
  [96.3377,  64.7838], [84.5877,  71.5676], [72.8377,  64.7838],
  [72.8377,  53.2299], [54.6874,  53.2299], [54.6874, 147.7701],
  [72.8377, 147.7701], [72.8377, 136.2161], [84.5877, 129.4322],
  [96.3377, 136.2161], [96.3377, 125.7771], [90.4627, 125.7771],
  [83.9412, 125.7988], [67.0561, 125.7988], [67.0561,  75.2011],
  [83.9412,  75.2011], [90.4627,  75.2227], [96.3377,  75.2227]];

zs_wall1_x = 61.0561;           // outer back-wall layer 54.687..61.056
zs_wall2_x = 67.0561;           // inner (motor) layer 61.056..67.056
zs_arm_x = 96.3377;             // arm tip face

// core-face bolts: corners of the standard 2x4 M6 pattern
zs_bolt_yz = [[-11.5, 60.5], [13.5, 60.5], [-11.5, 140.5], [13.5, 140.5]];
zs_bolt_d = 6.6;
zs_bolt_shoulder_x = 60.6874;   // head seat plane (6.0 in from the face)
zs_bolt_cb_d = 11.25;           // access bore, drilled ~76 deep (nicks the
zs_bolt_cb_end_x = 76.0;        // V inner face corner, as in the export)

// back-face nesting pockets (clearance for 8-proud core bosses): 8.0 deep,
// straight edge -> flat floor to y=+-42.5 -> R38.15 cylindrical ramp back to
// the face; full height except the central rib z 85.7..115.3
zs_pock_floor_x = 62.6874;
zs_pock_edge_y = [30.2, -28.0]; // straight edges (upper, lower pocket)
zs_pock_ramp_c = [24.5374, 42.5];  // = core drum boss axis (x, |y|)
zs_pock_ramp_r = 38.1503;       // = core outer envelope radius
zs_rib_z = [85.7, 115.3];

// NEMA17 motor mount, centered (y=109.336, z=100.5), axis || X
zs_mot_c = [109.336, 100.5];
zs_win_y = [82.336, 136.336];   // body window through the outer layer
zs_win_z = [71.5, 129.5];
zs_boss_d = 23.0;               // pilot stadium, elongated +-3.985 in z
zs_boss_elong = 3.985;
zs_slot_wid = 3.4;              // 4x M3 slots, 11.4 long in z, 31x31 pattern
zs_slot_len = 11.4;
zs_slot_pitch = 31.0;

// base slab: profile-footprint rects + obround pads under the rails,
// 1.1 x 1.1 bottom chamfer around the obround
zs_slab_cham = 1.1;
zs_pad_r = 11.75;
// spigot: same cone stack as the rail cap (mirrored): d20 at the shoulder
// to d17.213 at 0.994 above the tip, tip chamfer to d14.747
zs_spig_len = 14.0;
zs_spig_d = [20.0, 17.2131, 14.7472];
zs_spig_cham_h = 0.9943;

module zs_obround(r, h) {       // obround prism along +Y from y=0
  hull() txz(zs_rail_xz) rx(-90) cylinder(r = r, h = h);
}

module zs_spigot() {            // pointing +Y, shoulder plane at y=0
  rx(-90) tz(zs_spig_len) mz() {
    cylinder(d1 = zs_spig_d[2], d2 = zs_spig_d[1], h = zs_spig_cham_h);
    tz(zs_spig_cham_h)
      cylinder(d1 = zs_spig_d[1], d2 = zs_spig_d[0],
               h = zs_spig_len - zs_spig_cham_h + 1);  // +1 into the slab
  }
}

module zs_slab() {
  ty(zs_slab_y0) {
    ty(zs_y[0] - zs_slab_y0) rx(90) linear_extrude(zs_y[0] - zs_slab_y0) {
      txy([zs_face_x, 53.2299])       // back-wall footprint
        sq([72.8377 - zs_face_x, 147.7701 - 53.2299]);
      txy([zs_face_x, 64.7838])       // full-depth bands under the two arms
        sq([zs_arm_x - zs_face_x, 75.2227 - 64.7838]);
      txy([zs_face_x, 125.7771])
        sq([zs_arm_x - zs_face_x, 136.2161 - 125.7771]);
      txy([zs_face_x, 58])            // obround -x side is not chamfered
        sq([72.8377 + zs_slab_cham + 0.1 - zs_face_x, 143 - 58]);
      // corner-to-pad tangent transition wedges at the slab plan corners
      polygon([[72.8377, 53.2299], [73.683, 53.624], [73.053, 55.758],
               [72.8377, 58]]);
      polygon([[72.8377, 147.7701], [73.683, 147.376], [73.053, 145.242],
               [72.8377, 143]]);
    }
    hull() {                          // chamfered obround pads
      zs_obround(zs_pad_r - zs_slab_cham, 0.001);
      ty(zs_slab_cham) zs_obround(zs_pad_r, zs_y[0] - zs_slab_y0 - zs_slab_cham);
    }
  }
}

module zs_pocket_2d(edge_y) {   // (x,y); upper pocket, mirror for lower
  s = sign(edge_y);
  intersection() {
    union() {
      txy([zs_face_x - 1, min(edge_y, s * zs_pock_ramp_c[1])])
        sq([zs_pock_floor_x - zs_face_x + 1, abs(s * zs_pock_ramp_c[1] - edge_y)]);
      txy([zs_pock_ramp_c[0], s * zs_pock_ramp_c[1]]) circle(r = zs_pock_ramp_r);
    }
    txy([zs_face_x - 1, edge_y]) sq([20, 100], [0, s == 1 ? 0 : -1]);
  }
}

module zs_slot() {              // one M3 slot, long in z, cut through wall 2
  hull() tz([-(zs_slot_len - zs_slot_wid) / 2, (zs_slot_len - zs_slot_wid) / 2])
    ry(90) cylinder(d = zs_slot_wid, h = zs_wall2_x - zs_face_x + 2);
}

module z_rail_support() {
  difference() {
    union() {
      // profile prism, run down through the slab band (the slab shapes are a
      // superset of the footprint there, so this only guarantees overlap)
      ty(zs_y[1]) rx(90) linear_extrude(zs_y[1] - zs_slab_y0, convexity = 6)
        polygon(zs_prof);
      zs_slab();
      txz(zs_rail_xz) ty(zs_y[0]) zs_spigot();
    }
    // core-face bolts: O6.6 through the outer layer, O11.25 access bore on
    for (p = zs_bolt_yz) tyz(p) tx(zs_face_x - 1) ry(90) {
      cylinder(d = zs_bolt_d, h = zs_bolt_shoulder_x - zs_face_x + 1.01);
      tz(zs_bolt_shoulder_x - zs_face_x + 1)
        cylinder(d = zs_bolt_cb_d, h = zs_bolt_cb_end_x - zs_bolt_shoulder_x);
    }
    // nesting pockets, in two z bands leaving the central rib
    for (ze = [[46, zs_rib_z[0]], [zs_rib_z[1], 155]], edge = zs_pock_edge_y)
      tz(ze[0]) linear_extrude(ze[1] - ze[0]) zs_pocket_2d(edge);
    // NEMA17 mount
    translate([zs_face_x - 1, zs_win_y[0], zs_win_z[0]])
      cub([zs_wall1_x - zs_face_x + 1, zs_win_y[1] - zs_win_y[0],
           zs_win_z[1] - zs_win_z[0]]);
    tyz(zs_mot_c) {
      hull() tz([-zs_boss_elong, zs_boss_elong])
        tx(zs_face_x - 1) ry(90)
          cylinder(d = zs_boss_d, h = zs_wall2_x - zs_face_x + 2);
      for (sy = [-1, 1], sz = [-1, 1])
        tyz([sy * zs_slot_pitch / 2, sz * zs_slot_pitch / 2])
          tx(zs_face_x - 1) zs_slot();
    }
  }
}

z_rail_support();
