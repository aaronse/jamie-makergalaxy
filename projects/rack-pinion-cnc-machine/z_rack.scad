// MPR&P-V3 Alpha3 Z-lift rack: m=1.25 herringbone 40deg, teeth toward +Z,
// length along Y (assembly frame as exported), ends cropped square.
// Matches Alpha3/z-lift_involuterack.3mf.
use <helpers.scad>
use <gears.scad>
include <params.scad>

z_rack_width_x = [75.941, 86.941];    // width extent (apex mid at 81.441)
z_rack_root_z = 90.801;               // tooth root plane
z_rack_back_z = 75.801;               // back plane (thickness 15 from root)
z_rack_y = [-78.864, 129.136];        // cropped length
z_rack_apex_root_mid = -79.262;       // apex-station root-gap midpoint (y)

// mounting holes: axis along X, every 25 mm from rack start + 15, skipping
// every 4th position; Ø4.5 through with Ø8.245 x 4.0 counterbore on -x face
z_rack_hole_z = 82.051;         // back plane + 6.25
z_rack_hole_ys = [for (k = [0 : 6]) if (k % 4 != 3) z_rack_y[0] + 15 + 25 * k];
z_rack_hole_d = 4.499;
z_rack_cb_d = 8.245;
z_rack_cb_depth = 4.0;

module z_rack() {
  pitch = PI * z_module;
  n = ceil((z_rack_y[1] - z_rack_apex_root_mid) / pitch) + 1;
  difference() {
    z_rack_body();
    for (y = z_rack_hole_ys)
      translate([z_rack_width_x[0] - 1, y, z_rack_hole_z]) ry(90) {
        cylinder(d = z_rack_hole_d, h = gear_width + 2);
        cylinder(d = z_rack_cb_d, h = 1 + z_rack_cb_depth);
      }
  }
}

module z_rack_body() {
  pitch = PI * z_module;
  n = ceil((z_rack_y[1] - z_rack_apex_root_mid) / pitch) + 1;
  intersection() {
    // start 2 pitches early so the skewed herringbone start edge is fully
    // formed before the square crop (ref part has square-cut ends)
    ty(z_rack_apex_root_mid - 2 * pitch) tz(z_rack_root_z + 1.25 * z_module)
      tx((z_rack_width_x[0] + z_rack_width_x[1]) / 2)
        rz(90) rx(90)   // local x(length)->+Y, y(teeth)->+Z, z(width)->X
          herringbone_rack(z_module, n + 2, gear_width,
                           z_rack_root_z - z_rack_back_z,
                           helix = z_helix, pa = gear_pa);
    // crop to exported envelope
    translate([z_rack_width_x[0], z_rack_y[0], z_rack_back_z - 1])
      cube([gear_width, z_rack_y[1] - z_rack_y[0],
            z_rack_root_z + 2.25 * z_module - z_rack_back_z + 2]);
  }
}

z_rack();
