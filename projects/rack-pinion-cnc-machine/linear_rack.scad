// MPR&P-V3 Alpha3 linear (X/Y) rack, 40T m=5/3 herringbone 45deg.
// Modeled in the assembly frame: length along Z, rod bore on rack_rod_xy,
// teeth facing rack_tooth_v. Matches Alpha3/linear_beam-mprp-v3_rack40.3mf.
use <helpers.scad>
use <gears.scad>
include <params.scad>

// derived layout (see analysis/findings/gears.md)
rack_pitch_off = rack_back + 1.25 * lin_module;   // rod axis -> pitch line = 7.6833
rack_thickness = 2 * rack_back;   // root plane (+5.6) down to back (-5.6)
rack_z0 = -4.72;                                  // apex profile start in Z

module linear_rack(teeth = lin_rack_teeth) {
  ang = atan2(rack_tooth_v[1], rack_tooth_v[0]);  // -150
  difference() {
    translate(rack_rod_xy)
      rz(ang - 90)                // local +y (teeth) -> rack_tooth_v
        ry(-90)                   // local +x (length) -> +Z, local z (width) -> w
          tx(rack_z0) ty(rack_pitch_off)
            herringbone_rack(lin_module, teeth, gear_width, rack_thickness,
                             helix = lin_helix, pa = gear_pa);
    // 1/4" rod bore, full length
    translate(rack_rod_xy) tz(rack_z0 - 1)
      cylinder(d = rod_clear_d, h = teeth * PI * lin_module + gear_width + 2);
  }
}

linear_rack();
