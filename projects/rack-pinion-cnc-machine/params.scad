// MPR&P-V3 Alpha3 reverse-engineered parameters.
// Source of truth: mesh measurements in analysis/findings/*.md (David
// dkj4linux's Alpha3 3MF exports, assembly frame: beam axis = Z, rail
// triangle centered on origin in XY, one rail center on +X).
//
// Parameterization policy (agreed): rail OD, gear module/teeth, segment
// lengths, core width (wide/narrow), and Z travel are parameters; everything
// else is fixed to match Alpha3 as printed.

// ---- rails / beam ----
rail_od = 23.5;                 // 3/4" EMT outside diameter
rail_r = rail_od / 2;
rail_tri_side = 85;             // rail center triangle, equilateral
rail_cr = rail_tri_side / sqrt(3);        // circumradius = 49.0748
rail_ir = rail_cr / 2;                    // inradius     = 24.5374
// rail centers: [rail_cr, 0] and rotations by +-120 deg
function rail_center(k) = [rail_cr * cos(120 * k), rail_cr * sin(120 * k)];

// hexagonal tube seats (flats tangent to the tube)
hex_seat_r = rail_r / cos(30);            // circumradius 13.5677
hex_seat_depth = 22;            // pocket depth in end supports
hex_seat_thru_d = 18;           // through-hole behind the seat

// ---- beam compression rods ----
rod_clear_d = 6.55;             // 1/4" threaded rod clearance
rod_cb_d = 20;                  // nut/washer counterbore diameter
rod_cb_depth = 10;

// tri inner support
tri_flat_ir = rail_ir + rail_od / 4;      // 30.4124 measured; face flat inradius

// ---- X/Y linear drive (rack on the face between rails 0 and -120deg) ----
// canonical measured positions (assembly frame)
rack_rod_xy = [26.9266, -9.8382];         // rack bore axis (1/4" rod)
// drive frame: teeth face v, pinion/motor axis along w (face outward normal)
rack_tooth_v = [-sqrt(3)/2, -1/2];
rack_face_n  = [ 1/2, -sqrt(3)/2];

lin_module = 5 / 3;             // linear pitch 5.2360
lin_pinion_teeth = 8;
lin_helix = 45;                 // herringbone, apex mid-width, 1.05 t phase
gear_width = 11;                // all racks and pinions
gear_pa = 20;
gear_hd = 1.31;                 // measured pinion dedendum coefficient
rack_back = 5.6;                // rack back/root planes at -+5.6 from rod axis
// rack root at +5.6, pitch line at +5.6 + 1.25*m = 7.6833 from rod axis

lin_rack_teeth = 40;            // per printed segment

// pinion press hub
pinion_hub_d = 20;
pinion_hub_len = 8.5;
pinion_bore_d = 5.2;            // over NEMA17 5.0 D-shaft
pinion_bore_flat = 2.1;         // flat distance from center

// measured pinion axis placement (mid-slot nominal is 0.42 mm shallower;
// export has it pressed 0.42 into mesh)
lin_pinion_center_dist = 13.9316;         // rod axis -> pinion axis
lin_pinion_z = 63.7323;                   // gear center along beam

// ---- Z-lift drive ----
z_module = 1.25;                // linear pitch 3.9270
z_pinion_teeth = 8;
z_helix = 40;                   // 1.175 t phase
z_rack_teeth = 52;              // 208 long as exported

$fn = $preview ? 32 : 64;
