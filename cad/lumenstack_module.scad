// LumenStack – module cassette (tray, lid, front panel, rear panel)
// Render one part at a time for STL export:
//   openscad -D 'part="tray"'  -o tray.stl  lumenstack_module.scad
//   part = "tray" | "lid" | "front" | "rear" | "assembly"
// Print: PETG, 0.2 mm layers, 4 perimeters. Panels print flat, face down.

include <lumenstack_params.scad>

part = "assembly";

inner_w = mod_w - 2 * wall;
inner_h = mod_h - floor_t - lid_t;

// Panel outline (in module x/z): reaches `groove` into walls, floor and lid.
panel_x0 = wall - groove;
panel_z0 = floor_t - groove;
panel_w  = inner_w + 2 * groove - 2 * clr;
panel_hh = inner_h + 2 * groove - clr;

// ---------------- tray ----------------
module panel_slot(y) {
    // groove for a panel at depth y in floor and both side walls
    translate([panel_x0 - clr, y - clr, panel_z0])
        cube([panel_w + 4 * clr, panel_t + 2 * clr, mod_h]);
}

module tray() {
    difference() {
        union() {
            // floor
            cube([mod_w, mod_d, floor_t]);
            // side walls (up to the lid underside)
            for (x = [0, mod_w - wall])
                translate([x, 0, 0]) cube([wall, mod_d, mod_h - lid_t]);
            // lid bosses
            for (y = boss_y, x = [wall, mod_w - wall - boss_s])
                translate([x, y - boss_s / 2, 0])
                    cube([boss_s, boss_s, mod_h - lid_t]);
            // card standoffs (antenna end) – card is mounted inverted
            for (s = [-1, 1])
                translate([mod_w / 2 + s * card_hole_span / 2,
                           card_y0 + card_l - card_hole_from_end, 0])
                    cylinder(d = 6, h = floor_t + standoff_h);
            // support pad under the header plastic (header end)
            translate([card_x0 + 4, card_y0 + 1, 0])
                cube([card_w - 8, 6, floor_t + header_pad_h]);
            // pedestal for the USB-C PD trigger board (receptacle at the rear panel)
            translate([usbc_c[0] - pd_board[0] / 2 - 1, rear_panel_y - pd_board[1] + 1, 0])
                difference() {
                    cube([pd_board[0] + 2, pd_board[1] - 1.5, usbc_c[1] - pd_rx_h]);
                    // shallow seat for hot glue / double-sided tape
                    translate([1, -0.01, usbc_c[1] - pd_rx_h - 0.8])
                        cube([pd_board[0], pd_board[1], 1]);
                }
            // perfboard rails (30 × 20 board beside the card, rear-right)
            for (y = [62, 62 + 30 - 2])
                translate([card_x0 + card_w + 3, y, 0])
                    cube([20, 2, floor_t + 4]);
        }
        // panel grooves
        panel_slot(front_panel_y);
        panel_slot(rear_panel_y);
        // M2.5 holes in standoffs (self-tapping)
        for (s = [-1, 1])
            translate([mod_w / 2 + s * card_hole_span / 2,
                       card_y0 + card_l - card_hole_from_end, floor_t])
                cylinder(d = 2.2, h = standoff_h + 1);
        // heat-set insert holes in bosses
        for (y = boss_y, x = [wall + boss_s / 2, mod_w - wall - boss_s / 2])
            translate([x, y, mod_h - lid_t - insert_depth])
                cylinder(d = insert_d, h = insert_depth + 1);
        // frame latch notch (underside, front)
        translate([notch_x[0], notch_y[0], -0.01])
            cube([notch_x[1] - notch_x[0], notch_y[1] - notch_y[0], notch_h]);
        // recesses for stick-on rubber feet (standalone use)
        for (x = [10, mod_w - 10], y = [15, mod_d - 15])
            translate([x, y, -0.01]) cylinder(d = 10.5, h = 0.6);
    }
}

// ---------------- lid ----------------
module lid() {
    difference() {
        translate([0, 0, mod_h - lid_t]) cube([mod_w, mod_d, lid_t]);
        // panel grooves underside
        for (y = [front_panel_y, rear_panel_y])
            translate([panel_x0 - clr, y - clr, mod_h - lid_t - 0.01])
                cube([panel_w + 4 * clr, panel_t + 2 * clr, groove + clr]);
        // countersunk screw holes
        for (y = boss_y, x = [wall + boss_s / 2, mod_w - wall - boss_s / 2])
            translate([x, y, mod_h - lid_t - 0.01]) {
                cylinder(d = lid_screw_d, h = lid_t + 1);
                translate([0, 0, lid_t - 1.7]) cylinder(d1 = 3.4, d2 = 6.4, h = 1.71);
            }
        // vent slots above the card
        for (i = [0 : 5])
            translate([card_x0 + 2, card_y0 + 8 + i * 9, mod_h - lid_t - 0.01])
                cube([card_w - 4, 2.5, lid_t + 1]);
    }
}

// ---------------- panels ----------------
module label(txt, pos, size = 3.2) {
    translate([pos[0], pos[1], 0])
        linear_extrude(0.6) text(txt, size = size, halign = "center",
                                 valign = "center", font = "Liberation Sans:style=Bold");
}

module rlabel(txt, pos, size = 3.2) {
    translate([pos[0], pos[1], 0]) mirror([1, 0, 0])
        linear_extrude(0.6) text(txt, size = size, halign = "center",
                                 valign = "center", font = "Liberation Sans:style=Bold");
}

// 2D panel in module x/z coordinates, extruded along y
module panel_blank() {
    translate([panel_x0 + clr, panel_z0])
        square([panel_w, panel_hh]);
}

module xlr_cutout(c) {
    translate(c) circle(d = xlr_hole_d);
    translate([c[0] - xlr_screw_dx / 2, c[1] + xlr_screw_dz / 2]) circle(d = xlr_screw_d);
    translate([c[0] + xlr_screw_dx / 2, c[1] - xlr_screw_dz / 2]) circle(d = xlr_screw_d);
}

module front_panel() {
    // build in x/z, then rotate so z is up and y is depth
    translate([0, front_panel_y, 0]) rotate([90, 0, 0]) mirror([0, 0, 1])
    difference() {
        linear_extrude(panel_t) difference() {
            panel_blank();
            xlr_cutout(xlr_in_c);
            xlr_cutout(xlr_out_c);
            translate(ant_c) circle(d = ant_d);
            translate(led_sta_c) circle(d = led_d);
            translate(led_dmx_c) circle(d = led_d);
            translate(btn_c) circle(d = btn_d);
        }
        // debossed labels on the outside face (z = 0 side after mirror)
        translate([0, 0, -0.01]) {
            // the XLR flanges cover z 5.5..36.5, so IN/OUT go in the 3 mm strip below
            label("IN",   [xlr_in_c[0],  4.0], 2.4);
            label("OUT",  [xlr_out_c[0], 4.0], 2.4);
            label("STA",  [led_sta_c[0], led_sta_c[1] - 4.2], 2.2);
            label("DMX",  [led_dmx_c[0], led_dmx_c[1] - 4.2], 2.2);
            label("LINK", [btn_c[0], btn_c[1] + 6.0], 2.2);
        }
    }
}

module rear_panel() {
    translate([0, rear_panel_y, 0]) rotate([90, 0, 0]) mirror([0, 0, 1])
    difference() {
      union() {
        rear_panel_plate();
        // inside bosses for the M2 lock-screw inserts (z < 0 = inside the module)
        if (usbc_boss_h > 0) for (s = [-1, 1])
            translate([usbc_c[0] + s * usbc_screw_sp / 2, usbc_c[1], -usbc_boss_h])
                cylinder(d = usbc_boss_d, h = usbc_boss_h + 0.01);
      }
      for (s = [-1, 1])
          translate([usbc_c[0] + s * usbc_screw_sp / 2, usbc_c[1], -usbc_boss_h - 0.01])
              cylinder(d = usbc_insert_d, h = usbc_boss_h + panel_t + 0.02);
    }
}

module rear_panel_plate() {
    difference() {
        linear_extrude(panel_t) difference() {
            panel_blank();
            usbc_cutout(usbc_c);
            translate(term_c) circle(d = term_d);
            translate(pad_pos_c) circle(d = pad_d);
            translate(pad_neg_c) circle(d = pad_d);
        }
        // labels sit on the face that points rearwards (z = panel_t side);
        // mirrored in x so they read correctly when looking at the rear.
        translate([0, 0, panel_t - 0.59]) {
            rlabel("USB-C PD", [usbc_c[0], usbc_c[1] + 7], 2.6);
            rlabel("TERM",     [term_c[0], term_c[1] + 7], 2.6);
            rlabel("+",        [pad_pos_c[0] - 6, pad_pos_c[1]], 3.5);
            rlabel("-",        [pad_neg_c[0] - 6, pad_neg_c[1]], 3.5);
        }
    }
}

// ---------------- reference volumes (not printed) ----------------
module card_ghost() {
    color("green", 0.6)
        translate([card_x0, card_y0, floor_t + standoff_h]) cube([card_w, card_l, card_t]);
}

module xlr_ghost(c) {
    color("silver", 0.5)
        translate([c[0], front_panel_y + panel_t, c[1]]) rotate([-90, 0, 0])
            cylinder(d = 22, h = 20);
}

module antenna_ghost() {
    // swivel dipole standing vertical on the front RP-SMA (not printed)
    color("#1b1b1b", 0.8)
        translate([ant_c[0], front_panel_y, ant_c[1]]) {
            rotate([90, 0, 0]) cylinder(d = ant_dia - 1, h = 6);   // swivel joint
            translate([0, -3, 0]) cylinder(d = ant_dia, h = ant_len - 10);
        }
}

if (part == "tray")  tray();
if (part == "lid")   lid();
if (part == "front") front_panel();
if (part == "rear")  rear_panel();
if (part == "assembly") {
    color("#333") tray();
    color("#555", 0.35) lid();
    color("#e5c100") front_panel();
    color("#e5c100") rear_panel();
    card_ghost();
    xlr_ghost(xlr_in_c);
    xlr_ghost(xlr_out_c);
    antenna_ghost();
}
