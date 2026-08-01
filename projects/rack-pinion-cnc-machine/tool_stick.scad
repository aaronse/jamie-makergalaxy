// MPR&P-V3 Alpha3 tool stick: flat cross-shaped tool proxy, 6 thick, lying
// on the core front face plane; 8x M6 clearance holes on the standard 2x4
// core-face pattern (25 wide, rows z 60.5/88.5/112.5/140.5).
// Assembly frame as exported. Matches Alpha3/tool_stick.3mf.
use <helpers.scad>
include <params.scad>

ts_face_x = 54.6874;            // core front face plane
ts_thick = 6;
ts_vbar_y = [-28.0, 29.7];      // tall bar (spans core height)
ts_vbar_z = [53.5, 147.5];
ts_xbar_y = [-98.0, 65.875];    // cross bar (long arm hangs to -y)
ts_xbar_z = [86.2, 114.8];
ts_hole_d = 6.6;
ts_hole_y = [-11.5, 13.5];
ts_hole_z = [60.5, 88.5, 112.5, 140.5];

module tool_stick_2d() {        // (y, z) plane
  txy([ts_vbar_y[0], ts_vbar_z[0]])
    sq([ts_vbar_y[1] - ts_vbar_y[0], ts_vbar_z[1] - ts_vbar_z[0]]);
  txy([ts_xbar_y[0], ts_xbar_z[0]])
    sq([ts_xbar_y[1] - ts_xbar_y[0], ts_xbar_z[1] - ts_xbar_z[0]]);
}

module tool_stick() {
  difference() {
    tx(ts_face_x) rz(90) rx(90) linear_extrude(ts_thick) tool_stick_2d();
    for (y = ts_hole_y, z = ts_hole_z)
      translate([ts_face_x - 1, y, z]) ry(90)
        cylinder(d = ts_hole_d, h = ts_thick + 2);
  }
}

tool_stick();
