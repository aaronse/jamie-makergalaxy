// MPR&P-V3 Alpha3 — full 3-axis machine composed from the verified parts.
//
// Two mirrored tower stages (Y axis, beams on the table via the end
// supports; narrow cores carrying the z-lift stages) hold a gantry beam
// between their lift plates' triangular socket interfaces (hex 23.5 AF,
// 13.8 deep — the plates ARE the gantry's end supports; the plate's
// "auxiliary" M6 hole is the gantry rack rod, which pins the gantry's roll
// uniquely). A wide (two-motor) carriage rides the gantry as the X axis.
//
// Gantry sizing: stack (tri supports + rack) 356 clamped face-to-face,
// rails 356 + 2*13.8 = 383.6 seated to the socket floors.
use <helpers.scad>
include <params.scad>
use <stage.scad>
use <core.scad>

x_travel = 247.5;               // X carriage position along the gantry (mid)

// left tower: canonical stage rotated so its beam runs along Y and its
// z-lift plate interface faces +X (toward the gantry). Wide (two-motor)
// cores, as on David's prototype (wide/narrow are interchangeable: same
// wrap and bolt levels, different face schedules).
module tower() {
  rz(90) stage(wide = true, zlift = true, ends = true);
}

// gantry attach: the same transform chain as the left tower's carriage
// (rz(90) outside, then the stage/carriage frames), then the plate-socket
// map: beam z_b=366.8 rail end seats at the plate socket floor x_p=100.941.
// (zlift_dz: the plate sits at the same station for wide or narrow towers)
module gantry_attach() {
  rz(90) stage_frame() carriage_frame(zlift_dz(true, carriage_dz(true)))
    translate([467.741, 11.136, 88.425]) ry(-90) children();
}

module gantry() {
  gantry_attach() {
    beam_group(ends = false, rails = true, rail_len = 383.6, rail_z0 = -16.8);
    carriage_frame(x_travel)
      carriage_group(wide = false, zlift = false, stick = true);
    drive_pinions(pinion_zs(false, x_travel));
  }
}

gantry_mid_x = (100.941 + 484.541) / 2;   // 292.741

module machine() {
  tower();
  translate([2 * gantry_mid_x, 0, 0]) mirror([1, 0, 0]) tower();
  gantry();
}

machine();
