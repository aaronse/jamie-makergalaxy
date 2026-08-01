// MPR&P-V3 Alpha3 — one complete linear stage, reusable.
//
// stage(): canonical machine orientation — beam along X, end supports at
// the left/right ends with their table tabs down (-Z), and the carriage's
// z-lift on the front (-Y) face with its travel along Z.
//
// Frames: the beam group is exported feet-down with the beam along Z and
// the rack on its -60deg face. The core + z-lift group is exported in ONE
// coherent frame (z-rail_support nested into core3's window band, bolt rows
// matched): mapping it onto the beam is a single rigid 180deg rotation
// about the vertical (y) axis — rails land exactly on rails, core2's
// NEMA-window face lands on the rack face, core3's grid face (carrying the
// z-lift) lands at 180 (vertical z rails), and the export's internal
// nesting is preserved. Then rotate([90,0,90]) maps the whole stage to the
// canonical orientation (old Z -> +X, old Y -> +Z, old X -> +Y).
use <helpers.scad>
include <params.scad>

use <tri_support.scad>
use <end_support.scad>
use <linear_rack.scad>
use <linear_pinion.scad>
use <core.scad>
use <z_rack.scad>
use <z_pinion.scad>
use <z_rail_support.scad>
use <z_rail_cap.scad>
use <z_lift_plate.scad>
use <z_tool_plate.scad>
use <tool_stick.scad>

// ---- frame helpers (for composing multi-stage machines) ----
// exported-assembly frame -> canonical stage frame
module stage_frame() { rotate([90, 0, 90]) children(); }
// core + z-lift exported frame -> beam frame at carriage position dz
module carriage_frame(dz) { tz(dz) ry(180) children(); }
// carriage mid-beam default positions (beam stack mid z=175)
function carriage_dz(wide) = 175 + (wide ? 72.5 : 100.5);
// core2 motor-window centers in beam-frame z, for a carriage at dz
function pinion_zs(wide, dz) = wide ? [dz - 44.5, dz - 100.5] : [dz - 100.5];
// z-lift (and its plate) beam-frame position for a carriage at dz: the wide
// core's -28 z-lift shift exactly cancels the wide/narrow dz difference, so
// the plate lands at the same station for either core width
function zlift_dz(wide, dz) = dz + (wide ? 28 : 0);

// drive pinions (beam-frame parts, meshed with the rack); zs absolute
module drive_pinions(zs) {
  for (z = zs) tz(z - lin_pinion_z) color("magenta") linear_pinion();
}

// beam group in its exported frame (beam along Z)
module beam_group(ends = true, rails = true, rail_len = 400, rail_z0 = -25) {
  color("orange")     tri_support();
  color("purple")     linear_rack();
  if (ends) {
    color("lightgray") end_support("left");
    color("lightgray") end_support("right");
  }
  if (rails)
    color("silver") for (k = [0 : 2])
      translate(rail_center(k)) tz(rail_z0)
        cylinder(d = rail_od, h = rail_len, $fn = 48);
}

// core + z-lift group, drawn in ITS exported frame (use carriage_frame()
// to place on a beam). The exported z-lift is nested for the NARROW core;
// on the wide core it shifts -28 along the beam (bolt rows 60.5/140.5 ->
// 32.5/112.5, nesting pad into the wide window band at 57.7..87.3).
module carriage_group(wide = true, zlift = true, tool_plate = false,
                      stick = false) {
  color("red")      core("core1", wide);
  color("green")    core("core2", wide);
  color("blue")     core("core3", wide);
  if (zlift) tz(wide ? -28 : 0) {
    color("pink")     z_rack();
    color("magenta")  z_pinion();
    color("skyblue")  z_rail_support();
    color("skyblue")  z_rail_cap();
    color(tool_plate ? "wheat" : "tan")
      if (tool_plate) z_tool_plate(); else z_lift_plate();
    // the two vertical EMT rails (context)
    color("silver") for (zc = [58, 143])
      translate([84.588, -78.764, zc]) rx(-90)
        cylinder(d = rail_od, h = 262.136 + 78.764, $fn = 48);
  }
  if (stick) color("brown") tool_stick();
}

// the canonical stage
module stage(wide = true, zlift = true, tool_plate = false, ends = true,
             dz = undef) {
  d = is_undef(dz) ? carriage_dz(wide) : dz;
  rotate([90, 0, 90]) {
    beam_group(ends = ends);
    carriage_frame(d)
      carriage_group(wide = wide, zlift = zlift, tool_plate = tool_plate);
    drive_pinions(pinion_zs(wide, d));
  }
}

stage();
