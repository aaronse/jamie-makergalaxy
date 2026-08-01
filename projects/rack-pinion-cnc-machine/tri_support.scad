// MPR&P-V3 Alpha3 triangular inner support (idealized full-length prism, as
// exported; print in segments and stack). Assembly frame, beam axis Z.
// Matches Alpha3/tri_support-inner.3mf (with the 0.097deg floor-tilt CAD
// slop normalized to a parallel floor — see analysis/findings/beam_ends.md).
use <helpers.scad>
include <params.scad>

tri_len = 356;                  // exported stack length (between end supports)
tri_z0 = -3;
chan_w = 48;                    // rack channel width, centered on face median
chan_floor = 13.5544;           // channel floor distance from origin
                                //   (= 2*rack_rod_w - tri_flat_ir: rack centered in depth)

module hex_seat_2d() {
  polygon([for (k = [0 : 5]) hex_seat_r * [cos(30 + 60 * k), sin(30 + 60 * k)]]);
}

module tri_support_2d() {
  difference() {
    circle(r = 2 * tri_flat_ir, $fn = 3);   // flats normal to 180, +-60
    for (k = [0 : 2]) translate(rail_center(k)) hex_seat_2d();
    // rack channel in the -60deg face, floor parallel to the face
    rz(-150) ty(chan_floor) sq([chan_w, 2 * tri_flat_ir], [1, 0]);
    // interior cavity (weight relief): walls inset rail_od/4 from the 180 and
    // +60 flats, a wall behind the rack channel at 7.7874 from origin, and a
    // bevel closing the rail-2 corner (measured quad, exact)
    polygon([[-24.5374, -23.1588], [-24.5374, 23.1588],
             [-7.7874, 32.8294], [32.3248, 9.6706]]);
  }
}

module tri_support() {
  tz(tri_z0) linear_extrude(tri_len, convexity = 4) tri_support_2d();
}

tri_support();
