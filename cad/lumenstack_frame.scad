not locki// LumenStack – cassette frame (19" 1U rack or desk frame)
//   openscad -D 'part="seg1"' -o frame_seg1.stl lumenstack_frame.scad
//   part = "rack" (whole, for preview) | "seg1" | "seg2" | "seg3" | "desk" | "assembly"
// A 19" frame (~483 mm) does not fit common print beds, so "rack" is split into
// 3 segments (2 + 1 + 2 slots, each <= ~200 mm) with dovetail keys at slot
// boundaries (keys + glue hold it).
// The desk frame is one piece: 2 slots fit a 220 mm bed, 3 slots need ~260 mm.

include <lumenstack_params.scad>

part      = "assembly";
rack_n    = 5;            // slots in the 19" frame
rack_split = [2, 3];      // segment boundaries → seg1 = slots 0-1, seg2 = 2, seg3 = 3-4
desk_n    = 2;            // slots in the desk frame

slot_off  = (slot_pitch - mod_w) / 2;          // module x offset inside a slot
bar_y0    = mod_d + pogo_gap;
bar_y1    = bar_y0 + pogo_bar_t;
rear_y0   = bar_y1 + channel_d;
frame_d   = rear_y0 + rear_wall_t;
frame_h   = frame_base_t + mod_h;
tab_front = 4;                                 // base sticks out for the latch tab

function inner_w(n) = n * slot_pitch;
function outer_w(n) = inner_w(n) + 2 * frame_wall;
// module-coordinate → frame-coordinate helpers
function mx(i, x) = frame_wall + i * slot_pitch + slot_off + x;
function mz(z)    = frame_base_t + z;

module slot_features(i) {
    // pogo receptacle holes for this slot (through the pogo bar)
    for (p = [pad_pos_c, pad_neg_c])
        translate([mx(i, p[0]), bar_y0 - 0.01, mz(p[1])])
            rotate([-90, 0, 0]) cylinder(d = pogo_d, h = pogo_bar_t + 0.02);
    // rear wall window: reach the module's own USB-C input (incl. lock screws)
    translate([mx(i, 6), rear_y0 - 0.01, mz(14)])
        cube([28, rear_wall_t + 0.02, 24]);
    // latch tongue: two slits, free at the front edge, hinged at y = 22
    for (x = [mx(i, notch_x[0]) - 1, mx(i, notch_x[1])])
        translate([x, -tab_front - 0.01, -0.01])
            cube([1, 22 + tab_front, frame_base_t + 0.02]);
}

module latch_bump(i) {
    // ramp-shaped bump on the tongue that snaps into the module floor notch
    w = notch_x[1] - notch_x[0] - 1;
    translate([mx(i, notch_x[0]) + 0.5, notch_y[0] + 0.3, frame_base_t])
        rotate([90, 0, 90]) linear_extrude(w)
            polygon([[0, 0], [notch_y[1] - notch_y[0] - 0.6, 0],
                     [notch_y[1] - notch_y[0] - 0.6, notch_h - 0.2]]);
}

module frame_body(n, ears = false, ear_total = 0, feet = false) {
    difference() {
        union() {
            // base plate
            translate([0, -tab_front, 0]) cube([outer_w(n), frame_d + tab_front, frame_base_t]);
            // side walls
            for (x = [0, outer_w(n) - frame_wall])
                translate([x, 0, 0]) cube([frame_wall, frame_d, frame_h]);
            // guide ridges between slots
            for (i = [1 : n - 1])
                translate([frame_wall + i * slot_pitch - ridge_w / 2, 0, 0])
                    cube([ridge_w, mod_d, frame_base_t + ridge_h]);
            // pogo bar + module stop ribs
            translate([frame_wall, bar_y0, 0])
                cube([inner_w(n), pogo_bar_t, frame_base_t + pogo_bar_h]);
            // (aligned with the module side walls, which reach y = mod_d)
            for (i = [0 : n - 1], x = [0.5, mod_w - 2.5])
                translate([mx(i, x), mod_d, frame_base_t])
                    cube([2, pogo_gap + 0.01, pogo_bar_h]);
            // rear wall
            translate([0, rear_y0, 0]) cube([outer_w(n), rear_wall_t, frame_h]);
            // latch bumps
            for (i = [0 : n - 1]) latch_bump(i);
            // rack ears (front plate + gusset)
            if (ears) {
                ear = (ear_total - outer_w(n)) / 2;
                for (side = [0, 1]) {
                    ex = side == 0 ? -ear : outer_w(n);
                    translate([ex, -3, 0]) cube([ear, 3, frame_h]);
                    translate([side == 0 ? -6 : outer_w(n), -3, 0])
                        cube([6, 25, frame_h]);
                }
            }
            // pedestal for the frame's PD trigger board, in the wiring channel
            translate([mx(0, frame_usbc_c[0]) - pd_board[0] / 2 - 1, rear_y0 - pd_board[1] + 1, 0])
                cube([pd_board[0] + 2, pd_board[1] - 1, mz(frame_usbc_c[1]) - pd_rx_h]);
            if (feet)
                for (x = [10, outer_w(n) - 10], y = [10, frame_d - 10])
                    translate([x, y, -3]) cylinder(d = 10, h = 3.01);
        }
        for (i = [0 : n - 1]) slot_features(i);
        // frame USB-C power input in the rear wall, slot 0 (same cut-out as a module)
        translate([0, rear_y0 + rear_wall_t + 0.01, 0]) rotate([90, 0, 0])
            linear_extrude(rear_wall_t + 0.02)
                usbc_cutout([mx(0, frame_usbc_c[0]), mz(frame_usbc_c[1])]);
        // rack ear slots
        if (ears)
            for (s = [-1, 1], z = rack_hole_z)
                translate([outer_w(n) / 2 + s * rack_hole_sp / 2, 0.01, z])
                    rotate([90, 0, 0]) hull()
                        for (d = [-1, 1])
                            translate([d * (rack_slot[0] - rack_slot[1]) / 2, 0, 0])
                                cylinder(d = rack_slot[1], h = 3.1);
        // cable exit in the side wall next to the wiring channel
        translate([-0.01, bar_y1 + 4, frame_base_t + 4]) cube([frame_wall + 0.02, 12, 10]);
    }
}

// ---------- splitting into printable segments ----------
key_len = 7;
module key_prisms(xj, grow = 0) {
    // trapezoid dovetails, wide end at +x; extruded over the full height
    ys = [15, 55, 95, bar_y0 + pogo_bar_t / 2, rear_y0 + rear_wall_t / 2];
    for (y = ys)
        translate([xj, y, -5]) linear_extrude(frame_h + 10)
            offset(delta = grow) polygon([[-0.01, -3], [key_len, -5], [key_len, 5], [-0.01, 3]]);
}

module segment(n_total, from, to) {
    // slots [from, to) of an n_total frame, in full-frame coordinates
    big = 1000;
    xa = from == 0 ? -big : frame_wall + from * slot_pitch;
    xb = to == n_total ? big : frame_wall + to * slot_pitch;
    difference() {
        union() {
            intersection() {
                frame_body(n_total, true, rack_ear_w);
                translate([xa, -big / 2, -big / 2]) cube([xb - xa, big, big]);
            }
            if (to < n_total)
                intersection() {
                    frame_body(n_total, true, rack_ear_w);
                    key_prisms(xb);
                }
        }
        if (from > 0) key_prisms(xa, clr);
    }
}

// ---------- module stand-in for the assembly view ----------
module module_ghost(i) {
    color("#e5c100", 0.5)
        translate([mx(i, 0), 0, frame_base_t]) cube([mod_w, mod_d, mod_h]);
}

if (part == "rack") frame_body(rack_n, true, rack_ear_w);
bounds = concat([0], rack_split, [rack_n]);
if (part == "seg1") segment(rack_n, bounds[0], bounds[1]);
if (part == "seg2") segment(rack_n, bounds[1], bounds[2]);
if (part == "seg3") segment(rack_n, bounds[2], bounds[3]);
if (part == "desk") frame_body(desk_n, false, 0, true);
if (part == "assembly") {
    for (k = [0 : len(bounds) - 2])
        color(k % 2 ? "#555" : "#333") segment(rack_n, bounds[k], bounds[k + 1]);
    for (i = [0 : rack_n - 1]) module_ghost(i);
}
