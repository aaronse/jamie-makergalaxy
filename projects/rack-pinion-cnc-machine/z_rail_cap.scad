// MPR&P-V3 Alpha3 Z-rail cap: obround plate tying the two vertical EMT rail
// tops together, with two tapered spigots the tubes drop over (shoulder plane
// y = 262.136, rail cut length 340.9). Assembly frame as exported.
// Matches Alpha3/z-rail_cap.3mf.
use <helpers.scad>
include <params.scad>

zc_rail_xz = [[84.5877, 58], [84.5877, 143]];  // vertical rail axes (|| Y)
zc_end_r = 11.75;               // obround end radius = rail_od/2
zc_shoulder_y = 262.136;        // tube end face rests here
zc_top_y = 266.136;             // plate 4.0 thick
zc_chamfer = 1.0;               // 1x1 top rim chamfer
// spigot: measured cone stack (tip at shoulder - 14): d20 at the shoulder
// tapering to d17.213 at 0.994 above the tip, then tip chamfer to d14.747
zc_spig_len = 14.0;
zc_spig_d = [20.0, 17.2131, 14.7472];
zc_spig_cham_h = 0.9943;

module zc_obround(r, h) {       // obround prism along +Y from y=0
  hull() txz(zc_rail_xz) rx(-90) cylinder(r = r, h = h);
}

module zc_spigot() {            // pointing -Y, shoulder plane at y=0
  ty(-zc_spig_len) rx(-90) {
    cylinder(d1 = zc_spig_d[2], d2 = zc_spig_d[1], h = zc_spig_cham_h);
    tz(zc_spig_cham_h)
      cylinder(d1 = zc_spig_d[1], d2 = zc_spig_d[0],
               h = zc_spig_len - zc_spig_cham_h);
  }
}

module z_rail_cap() {
  hull() {                      // plate with chamfered top rim
    ty(zc_shoulder_y) zc_obround(zc_end_r, zc_top_y - zc_shoulder_y - zc_chamfer);
    ty(zc_top_y - 0.001) zc_obround(zc_end_r - zc_chamfer, 0.001);
  }
  txz(zc_rail_xz) ty(zc_shoulder_y) zc_spigot();
}

z_rail_cap();
