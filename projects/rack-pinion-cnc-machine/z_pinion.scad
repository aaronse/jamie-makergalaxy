// MPR&P-V3 Alpha3 Z-lift pinion: 8T m=1.25 herringbone 40deg + press hub.
// Assembly frame: axis along X at (y,z) = (109.336, 100.5); gear spans
// x 75.556..86.556 (apex mid 81.056), hub outboard toward -x.
// Matches Alpha3/z-lift_involutegear.3mf.
use <helpers.scad>
use <gears.scad>
include <params.scad>

z_pinion_axis = [81.056, 109.3360, 100.5000];  // apex point on the axis
z_pinion_phase = -0.244;        // tooth phase, deg (local frame)

module z_pinion() {
  translate(z_pinion_axis)
    ry(-90)                     // local +z -> -X, +x -> +Z, +y -> +Y
      tz(-gear_width / 2)
        pinion_body();
}

// Local frame: gear z 0..11 (apex 5.5), hub z 11..19.5. D-bore flat is
// axis-aligned (local -y side), gear span only; hub bore round.
module pinion_body() {
  difference() {
    union() {
      rz(z_pinion_phase)
        herringbone_gear(z_module, z_pinion_teeth, gear_width,
                         helix = z_helix, pa = gear_pa, bore = 0,
                         hd = gear_hd, steps = 10);
      tz(gear_width) cylinder(d = pinion_hub_d, h = pinion_hub_len);
    }
    difference() {
      tz(-1) cylinder(d = pinion_bore_d, h = gear_width + pinion_hub_len + 2);
      ty(-pinion_bore_flat) tz(-2)
        cub([pinion_bore_d + 2, pinion_bore_d, gear_width + 2], c = [1, -1, 0]);
    }
  }
}

z_pinion();
