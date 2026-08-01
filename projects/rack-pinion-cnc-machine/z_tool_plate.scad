// MPR&P-V3 Alpha3 Z-tool plate: riding carriage with the 4x3 M6 tool grid
// (25 x 40 pitch, AF10 hex nut traps from the rail side). Body shared with
// z_lift_plate via z_plate_common.scad. Assembly frame as exported.
// Matches Alpha3/z-tool_plate.3mf.
use <helpers.scad>
use <z_plate_common.scad>
include <params.scad>

zt_grid_y = [-26.364, -1.364, 23.636, 48.636];  // pitch 25, centered 11.136
zt_grid_z = [60.5, 100.5, 140.5];               // pitch 40
zt_hole_d = 6.6;
zt_nut_af = 10.0;               // hex trap across flats, flats normal to y
zt_nut_x = 104.738;             // trap depth from the web face

module z_tool_plate() {
  difference() {
    zp_body(deep_inner_rack_holes = false);
    // vestigial O20 notch through the rack ledge (inherited from the lift
    // plate's counterbore, here ending flush with the web face)
    tyz([zp_ymid(), 88.425]) tx(85) ry(90)
      cylinder(d = 20, h = zp_web_x() - 85);
    for (y = zt_grid_y, z = zt_grid_z) tyz([y, z]) tx(zp_web_x() - 1) ry(90) {
      cylinder(d = zt_hole_d, h = zp_face_x() - zp_web_x() + 2);
      linear_extrude(zt_nut_x - zp_web_x() + 1, convexity = 2)
        zp_hex(zt_nut_af);      // vertex up: flats normal to y
    }
  }
}

z_tool_plate();
