// MPR&P-V3 Alpha3 linear (X/Y) pinion, 8T m=5/3 herringbone 45deg + press hub.
// Modeled in the assembly frame at its exported (engaged) position.
// Matches Alpha3/linear_beam-mprp-v3_pinion8.3mf.
use <helpers.scad>
use <gears.scad>
include <params.scad>

pinion_phase = 0.405;           // tooth-center angle in the (Z, v) plane, deg

// pinion axis passes through rod axis + center_dist along the tooth direction
axis_xy = rack_rod_xy + lin_pinion_center_dist * rack_tooth_v;

module linear_pinion() {
  translate([axis_xy[0], axis_xy[1], lin_pinion_z])
    rz(atan2(rack_face_n[1], rack_face_n[0]))   // -60: local +z -> face normal w
      ry(90)
        tz(-gear_width / 2)
          pinion_body();
}

// Local frame: gear z 0..11 (apex 5.5), hub z 11..19.5. The D-bore flat is
// axis-aligned in the assembly sketch (local +y), independent of the tooth
// phase — David cut the bore over the imported gear mesh. Flat spans the
// gear width only; the hub bore is round.
module pinion_body() {
  difference() {
    union() {
      rz(pinion_phase)
        herringbone_gear(lin_module, lin_pinion_teeth, gear_width,
                         helix = -lin_helix, pa = gear_pa, bore = 0,
                         hd = gear_hd, steps = 10);
      tz(gear_width) cylinder(d = pinion_hub_d, h = pinion_hub_len);
    }
    difference() {
      tz(-1) cylinder(d = pinion_bore_d, h = gear_width + pinion_hub_len + 2);
      ty(pinion_bore_flat) tz(-2)
        cub([pinion_bore_d + 2, pinion_bore_d, gear_width + 2], c = [1, 0, 0]);
    }
  }
}

linear_pinion();
