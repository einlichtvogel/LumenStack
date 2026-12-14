// LumenStack – shared parameters and helpers (all mm)
// Module = 1U cassette. Origin: front-left-bottom outer corner.
// x = width (left→right seen from the front), y = depth (front→rear), z = height.
// !! Connector cut-outs are taken from typical datasheet values – verify
// !! against the parts you actually buy and print a test panel first.

$fn = 48;

// ---------- module outer box ----------
mod_w   = 80;     // width
mod_h   = 42;     // height (fits in a 1U frame with a 1.6 mm base)
mod_d   = 110;    // depth
wall    = 2.5;    // side walls
floor_t = 2.5;    // tray floor
lid_t   = 2;      // lid
panel_t = 3;      // front / rear panels
groove  = 1.2;    // how far panels sit inside wall/floor/lid grooves
clr     = 0.25;   // print clearance for sliding fits

panel_inset = 1.5;                 // panels sit this far behind the outer faces
front_panel_y = panel_inset;
rear_panel_y  = mod_d - panel_inset - panel_t;

// ---------- front panel layout (coords in the module's x/z) ----------
xlr_in_c   = [16, 21];      // NC3MD-L-1 (male, DMX IN)
xlr_out_c  = [45, 21];      // NC3FD-L-1 (female, DMX OUT/THRU)
xlr_hole_d = 24;            // Neutrik D-size main cut-out
xlr_screw_dx = 19;          // mounting holes on the diagonal: 19 × 24
xlr_screw_dz = 24;
xlr_screw_d  = 3.2;
xlr_flange   = [26, 31];    // used for drawings / keep-out only

ant_c      = [69, 34];      // RP-SMA bulkhead
ant_d      = 6.6;
ant_len    = 108;           // 2.4 GHz swivel dipole (reference only)
ant_dia    = 10;
led_sta_c  = [64, 24];      // 3 mm LED + panel clip
led_dmx_c  = [74, 24];
led_d      = 4.0;           // clip hole for 3 mm LED (check clip)
btn_c      = [69, 10];      // 7 mm momentary push button
btn_d      = 7.2;

// ---------- rear panel layout ----------
// USB-C power input: a 9 V PD trigger board (CH224K / IP2721 type) sits behind
// the panel with its receptacle pushed through the cut-out, face flush with the
// outside. Two M2 heat-set inserts at 15 mm pitch match the USB-IF "Type-C
// Locking Connector" dual-screw cables; a plain USB-C cable works unlocked.
usbc_c        = [20, 24];      // receptacle centre
usbc_hole     = [9.4, 3.8];    // receptacle shell 8.94 × 3.26 + clearance
usbc_screw_sp = 15;            // dual-screw pitch (USB-IF locking spec)
usbc_insert_d = 3.2;           // M2 heat-set insert hole (check your insert)
usbc_boss_d   = 6.5;           // optional boss on the inside of the panel …
usbc_boss_h   = 0;             // … off: M2 x 3 inserts fit the 3 mm panel, and
                               // bosses would hit the 10.5 mm wide PD board
pd_board      = [10.5, 22];    // trigger board width × length (measure yours)
pd_rx_h       = 3.2;           // receptacle centre above board underside
term_c     = [50, 26];      // mini toggle (SPST) for 120 Ω termination
term_d     = 6.2;
pad_pos_c  = [30, 8];       // rear brass contact (+)
pad_neg_c  = [50, 8];       // rear brass contact (−)
pad_d      = 3.2;           // M3 brass screw / rivet as contact pad

// ---------- Lumen Card ----------
card_l  = 65;
card_w  = 25;
card_t  = 1.6;
card_hole_d      = 3.0;
card_hole_from_end = 2.7;   // hole centre from antenna-end edge
card_hole_span   = 19.75;   // between the two holes (across width)
card_x0 = (mod_w - card_w) / 2;   // card centred in width
card_y0 = 30;                     // header end (front) of card
standoff_h = 8;                   // card mounted INVERTED (components down)
header_pad_h = standoff_h - 2.5;  // pad under header plastic; measure yours

// ---------- lid fixing bosses (mid-depth, clear of XLR bodies) ----------
boss_y  = [40, 98];
boss_s  = 7;                // square boss
insert_d = 4.0;             // M3 heat-set insert hole (check your insert)
insert_depth = 5.5;
lid_screw_d = 3.4;

// ---------- frame latch notch in module floor underside ----------
notch_x = [34, 46];
notch_y = [5, 9];
notch_h = 1.2;

// ---------- frame ----------
slot_pitch   = 82;          // module 80 + 1.5 ridge + 2×0.25 clearance
frame_base_t = 1.6;         // 42 + 1.6 = 43.6 < 44.45 (1U)
frame_wall   = 3;
ridge_w      = 1.5;         // leaves 0.25 mm clearance each side
ridge_h      = 6;
pogo_gap     = 1.5;         // module rear face → pogo bar front face
pogo_bar_t   = 8;
pogo_bar_h   = 14;          // bar top (above frame base)
pogo_d       = 1.7;         // receptacle hole (e.g. P75/R75 or Mill-Max 0906)
channel_d    = 20;          // wiring channel behind pogo bar
rear_wall_t  = 3;
frame_usbc_c = [66, 26];    // frame USB-C power input, in slot 0's x/z
rack_ear_w   = 482.6;       // 19" overall
rack_hole_sp = 465.1;
rack_slot    = [10, 6.5];
rack_hole_z  = [6.35, 44.45 - 6.35];

// ---------- shared 2D helpers ----------
// USB-C receptacle opening + M2 lock-screw insert holes (x/z panel coordinates)
module usbc_cutout(c) {
    translate(c) offset(r = 1) offset(delta = -1) square(usbc_hole, center = true);
    for (s = [-1, 1]) translate([c[0] + s * usbc_screw_sp / 2, c[1]]) circle(d = usbc_insert_d);
}
