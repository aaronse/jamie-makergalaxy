// MPR&P-V3 Alpha3 Z-lift plate: riding carriage with the beam-interface face
// pattern (3x O18 + 23.5AF hex sockets on the 85-triangle, 2x M6 with O20
// counterbores). Body shared with z_tool_plate via z_plate_common.scad.
// Assembly frame as exported. Matches Alpha3/z-lift_plate.3mf.
use <helpers.scad>
use <z_plate_common.scad>
include <params.scad>

// beam-pattern triangle: side 85, apex +z, circumcenter (y=11.136, z=88.425)
zl_tri_c = [11.136, 88.425];
zl_tri_yz = [for (k = [0 : 2])
  zl_tri_c + rail_cr * [sin(120 * k), cos(120 * k)]];
zl_hex_af = 23.5;               // socket across flats, flats normal to z
zl_hex_x = 100.738;             // hex pocket start (web is 3.4 thick there)
zl_bore_d = 18.0;
// 2x M6: at the triangle center and one auxiliary (breaks the y symmetry)
zl_m6_yz = [zl_tri_c, [1.298, 115.352]];
zl_m6_d = 6.55;
zl_m6_cb_d = 20.0;
zl_m6_cb_x = 106.738;           // counterbore from the web face

module z_lift_plate() {
  difference() {
    zp_body();
    for (p = zl_tri_yz) tyz(p) {
      tx(zp_web_x() - 1) ry(90)
        cylinder(d = zl_bore_d, h = zl_hex_x - zp_web_x() + 1.01);
      tx(zl_hex_x) ry(90) linear_extrude(125 - zl_hex_x, convexity = 2)
        rz(30) zp_hex(zl_hex_af);   // flats normal to z
    }
    for (p = zl_m6_yz) tyz(p) tx(85) ry(90) {   // cbore cuts the rack ledge
      cylinder(d = zl_m6_d, h = zp_face_x() - 85 + 1);
      cylinder(d = zl_m6_cb_d, h = zl_m6_cb_x - 85);
    }
  }
}

z_lift_plate();
