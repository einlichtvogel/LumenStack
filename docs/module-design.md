# LumenStack: modular CRMX transceiver

A modular wireless-DMX (CRMX) transceiver system. Each module holds:
- one **Radical Wireless LUMEN CARD** (LumenRadio TiMoTwo FX),
- a 3-pin XLR **DMX IN** and a 3-pin XLR **DMX OUT/THRU**,
- a **LINK** button,
- **STATUS** and **DMX** LEDs,
- a **USB-C power input** with a built-in 9 V PD trigger. A normal USB-C cable from any PD brick works; a screw-lock USB-C cable also locks.

There is **one module design** (a 1U-height "cassette") with two ways to use it:

| Use | How it gets power |
|---|---|
| **Standalone** | Its own USB-C input, straight from a USB-C PD brick |
| **Cassette frame** (19" 1U rack, 5 slots, or a 2–3 slot desk frame) | Two brass pads on the module's rear touch spring-loaded pogo pins in the frame. One brick powers the whole frame. |

The two inputs are diode-OR'd inside the module, so it is safe to connect both at once.

Related files:
- [`wiring-diagram.svg`](wiring-diagram.svg): wiring
- [`layout.svg`](layout.svg): panels, inside layout, frame
- [`bom.csv`](bom.csv): parts list
- `../cad/*.scad`: parametric enclosures (OpenSCAD)

---

## 1. Lumen Card facts used here
Source: manual v1.3, PCB rev v1.0.1.

| | |
|---|---|
| Supply | 5–36 VDC, max 300 mA |
| Size | 65 × 25 × 3 mm. Two Ø3 mm holes at the antenna end, 19.75 mm apart, 2.7 mm from the edge |
| Antenna | U.FL / IPEX socket |
| Header | 2 × 6, 2.54 mm pitch, pins on the underside |
| Digital outputs | 3.3 V, **max 5 mA** |
| LINK input | Pulled up to 3.3 V; pull it to GND to press (100 nF across the switch) |
| Onboard LED solder pad | Closed = onboard LEDs on, open = off |

| Pin | Signal | Used | Pin | Signal | Used |
|---|---|---|---|---|---|
| 1 | Radio LVL0 < 10 % | – (reserve) | 2 | LINK button | ✔ S1 |
| 3 | Radio LVL1 > 20 % | – | 4 | **VDD** | ✔ power |
| 5 | Radio LVL2 > 40 % | – | 6 | **GND** | ✔ star point |
| 7 | Radio LVL3 > 60 % | – | 8 | **DMX −** | ✔ XLR pin 2 |
| 9 | Radio LVL4 > 80 % | – | 10 | **DMX +** | ✔ XLR pin 3 |
| 11 | DMX LED | ✔ LED1 | 12 | STATUS LED | ✔ LED2 |

The radio-level pins are left free for a later LED-bar add-on.

## 2. Wiring plan (per module)

See [`wiring-diagram.svg`](wiring-diagram.svg) for the schematic. A 2×6 Dupont housing sits on the card header, so the card can be removed.

| # | From | Via | To |
|---|---|---|---|
| 0 | J1 USB-C receptacle | U2 PD trigger board, set to **9 V** (it sits on the same small board) | U2 VOUT+ / VOUT− |
| 1 | U2 **VOUT+** | D1 SS14 (anode → cathode) | node VIN-raw |
| 2 | Rear pad **P1 (+)** | D2 SS14 (anode → cathode) | node VIN-raw |
| 3 | VIN-raw | F1 PTC 500 mA | **VIN** → card **pin 4** |
| 4 | VIN | D3 SMAJ24A (cathode at VIN) and C2 10 µF/50 V | GND |
| 5 | U2 **VOUT−**, rear pad **P2 (−)** | – | GND star = card **pin 6** |
| 6 | Card **pin 10 DMX+** | twisted pair | XLR IN **pin 3** and XLR OUT **pin 3** |
| 7 | Card **pin 8 DMX−** | twisted pair | XLR IN **pin 2** and XLR OUT **pin 2** |
| 8 | Card **pin 6 GND** | – | XLR IN **pin 1** and XLR OUT **pin 1** |
| 9 | Card **pin 2 LINK** | S1 (N.O.), with C1 100 nF in parallel | GND |
| 10 | Card **pin 11 DMX** | R1 330 Ω → LED1 **green** | GND |
| 11 | Card **pin 12 STATUS** | R2 330 Ω → LED2 **amber** | GND |
| 12 | XLR OUT pin 2 | R3 120 Ω + S2 TERM (optional) | XLR OUT pin 3 |
| 13 | Card U.FL | U.FL → RP-SMA pigtail (ANT1) | RP-SMA bulkhead on the front panel → 2.4 GHz swivel antenna (ANT2) |

### Why these choices
- **USB-C with a PD trigger inside.** Anyone can power a module from a phone or laptop brick and an ordinary cable; there's no special cable to lose.
  - The trigger board (CH224K or IP2721 type, ~10 × 22 mm) asks the brick for **9 V**. Every PD brick of 18 W or more offers 9 V, which leaves ≈ 8.6 V at the card after the Schottky diode.
  - A non-PD 5 V source would leave only ≈ 4.7 V, below the card's 5 V minimum. **Always use a PD brick.**
- **Locking.** The USB-IF "Type-C Locking Connector" spec puts 2 × M2 screws 15 mm apart, one on each side of the receptacle. The rear panel has two M2 heat-set inserts at exactly that spacing, so a dual-screw locking USB-C cable screws in. A normal cable works too, just without the lock.
- **LED resistors.** (3.3 V − 2.0 V) / 330 Ω ≈ 3.9 mA, which is under the 5 mA limit. Blue or white LEDs (Vf ≈ 3 V) would barely light; if you want them, drive them with a small N-MOSFET (2N7002) from VIN.
  - If the external LEDs are dim, **open the onboard-LED solder pad**. The onboard and external LEDs may share the same 5 mA output.
- **Ground.** One star point at card pin 6. XLR pin 1 is DMX common. Do not tie it to anything else: the housing is plastic, so the module floats.
- **IN and OUT are in parallel.**
  - In **TX** mode, the console plugs into IN and OUT is a thru to local fixtures.
  - In **RX** mode, the card *drives* the bus, so both XLRs are outputs. **Never connect a console to a module in RX mode.**
  - There is no built-in termination. Use S2 TERM (or a terminator plug) only at the last device of a line.
- **TVS SMAJ24A.** It protects against hot-plug spikes but limits the input to 24 V. That is fine for a 9 V supply. If you want to run on up to 36 V, use an SMAJ33A.

## 3. Physical layout

Full drawing: [`layout.svg`](layout.svg). All values are parameters in `cad/lumenstack_params.scad`.

**Module:** 80 × 42 × 110 mm (W × H × D), PETG, 2.5 mm walls.

| Front panel item | Position x, z (mm, from front-bottom-left) | Cut-out |
|---|---|---|
| XLR IN male NC3MD-L-1 | 16, 21 | Ø24 + 2× M3 on the diagonal, 19 × 24 |
| XLR OUT female NC3FD-L-1 | 45, 21 | same |
| Antenna RP-SMA | 69, 34 | Ø6.6 |
| STA LED (amber) | 64, 24 | Ø4 clip |
| DMX LED (green) | 74, 24 | Ø4 clip |
| LINK button | 69, 10 | Ø7.2 |

| Rear panel item | Position x, z (as seen from the front) | Cut-out |
|---|---|---|
| USB-C receptacle (PD board behind) | 20, 24 | 9.4 × 3.8 rounded slot |
| M2 lock-screw inserts | 12.5, 24 / 27.5, 24 | Ø3.2 for M2 × 3 heat-set inserts |
| TERM toggle | 50, 26 | Ø6.2 |
| Contact pad + / − | 30, 8 / 50, 8 | Ø3.2, M3 brass screw |

**Inside (top view):**
- The XLR bodies take the first ~25 mm behind the front panel.
- The Lumen Card lies **inverted** (components down) from y = 30 to 95 mm, centred in the width.
  - At the antenna end it sits on 2 × M2.5 standoffs 8 mm high.
  - At the header end it rests on a printed pad.
  - The header pins therefore point **up**, and the Dupont housing plus the wire bend clear the lid.
  - The U.FL also faces down: plug in the pigtail before screwing the card down.
- A 30 × 20 mm perfboard with D1, D2, F1, D3 and C2 sits beside the card on printed rails.
- At the rear: the PD trigger board on a printed pedestal, with its receptacle pushed into the panel slot and its face flush with the outside. Next to it are the TERM switch and contact pads. Fix the board with hot glue once the panel is in place.
- The lid is held by 4 × M3 heat-set inserts in bosses at y = 40 and y = 98 mm, clear of the XLR bodies.

**Underside:**
- A 12 × 4 × 1.2 mm latch notch near the front, for the frame's snap tongue.
- 4 recesses for stick-on rubber feet.

### Printed parts (`cad/lumenstack_module.scad`)
| Part | Notes |
|---|---|
| `tray` | Floor, side walls, panel grooves, standoffs, bosses, perfboard rails, latch notch |
| `lid` | Countersunk screws, vent slots above the card |
| `front` | Panel with debossed labels IN / OUT / STA / DMX / LINK |
| `rear` | Panel with labels 9–24 V DC / TERM / + / − |

The panels slide into the grooves. That makes it cheap to try a different panel layout, or to reprint a panel for a different connector, without reprinting the tray.

### Antenna
The card has only a U.FL socket, and a plastic box is no reason to leave the antenna inside. Each module gets:
- **ANT1:** a U.FL → RP-SMA bulkhead pigtail (~100 mm, 1.13 mm coax) to the front panel at (69, 34).
- **ANT2:** a **2.4 GHz omni dipole with a swivel joint**, RP-SMA male, about 2 dBi and about 108 mm long.

How to use it:
- **Stand it vertical.** Dipoles are weakest straight along their axis, so vertical gives the best all-round coverage. In the manual's field test, line of sight reached about 400 m.
- **In a 1U rack** a vertical antenna stands about 10 cm above the frame. Leave the unit above free (a blank or vent panel), or mount the frame at the top of the rack. Swivelling the antenna forward works, but then it is weakest exactly towards the front.
- **TX and RX modules use the same antenna.** If a module is used inside a metal fixture or case, use a short RP-SMA extension cable or a panel antenna instead.

## 4. Cassette frame (`cad/lumenstack_frame.scad`)
- **19" 1U, 5 slots at 82 mm pitch.** The module is 80 mm wide, with 1.5 mm guide ridges between slots. The frame is 43.6 mm high, under the 44.45 mm of 1U.
  - Rack ears are 482.6 mm overall, with slots 465.1 mm apart.
  - Depth is ≈ 143 mm.
- **Printing:** three segments (2 + 1 + 2 slots, each ≤ ~200 mm) with dovetail keys in the base, the pogo bar and the rear wall. Glue the joints.
  - `part="seg1" | "seg2" | "seg3"`.
  - `part="desk"` gives a one-piece desk frame with feet (`desk_n` = 2 fits a 220 mm bed).
- **Power path:**
  1. One USB-C input in the rear wall: the same cut-out, M2 lock inserts and 9 V PD trigger board as a module, on a pedestal in the wiring channel.
  2. A bus wire in the channel behind the pogo bar.
  3. Per slot, a 500 mA PTC.
  4. Two pogo pins per slot, sticking out ~2.5 mm from the pogo bar.
  5. The pins press on the module's brass pads, with about 1.5 mm of travel.
- **Budget:** about 5 × 1.5 W = 7.5 W, so any 18 W+ PD brick is enough.
- **Retention:** a printed tongue in the base snaps into the module's floor notch. Press the tab at the front edge down to pull the module out.
- **Rear-wall windows:** each slot has a window, so the module's own USB-C input and TERM switch stay reachable while it sits in the frame.

## 5. Assembly (module)
1. Print the tray, lid, front and rear panels. Press the M3 heat-set inserts into the bosses, and the two M2 inserts into the rear panel from the outside.
2. Fit the XLRs, RP-SMA bulkhead, LED clips and LINK button to the front panel. Fit the TERM switch and brass pad screws (with ring lugs inside) to the rear panel.
3. Set the PD trigger board to 9 V (solder bridge or resistor, see its datasheet) and solder short leads to its VOUT+/−. Build the perfboard: D1, D2, F1, D3, C2. Leave fly-leads for VIN/GND to the header and leads to U2 and the pads.
4. Crimp the Dupont contacts for header pins 2, 4, 6, 8, 10, 11 and 12. Twist the DMX+ and DMX− wires together. GND (pin 6) is a short pigtail to the star point: XLR pin 1s, perfboard GND, LED cathodes, S1, C1.
5. Solder R1/R2 inline at the LEDs (heat-shrink). Solder C1 across S1, and R3 on S2's lug.
6. **Test before the card goes in** (see §7).
7. Plug the U.FL pigtail into the card. Mount the card inverted on its standoffs, and plug in the Dupont housing.
8. Slide in the panels, close the lid, and stick on the feet if the module will be standalone.

## 6. Operation (from the manual)
- **TX/RX mode:** set it in the LumenRadio **Toolbox** app over Bluetooth, or with the button sequence:
  1. Press LINK 5 times, then hold it.
  2. STATUS flashes fast for RX, slow for TX.
  3. Each short press toggles the mode.
  4. A long press saves it.
  - If nothing is pressed for 15 s, the change is cancelled.
- **Link:** short-press LINK on the **TX**. Unlinked receivers flash for 10 s, then STATUS stays on.
- **Unlink:** hold LINK for more than 3 s. On the TX this unlinks all receivers; on an RX it unlinks only that receiver.
- **Bluetooth on/off:** 1 short press, then 1 long press.
- **STATUS LED:**

| Mode | STATUS LED | Meaning |
|---|---|---|
| TX | Short blinks | Standby, no valid DMX |
| TX | Steady | Valid DMX |
| TX | Fast flash | Searching for or unlinking receivers |
| RX | Off | Not linked |
| RX | Fast flash | Linked, transmitter out of reach |
| RX | Short blinks | Connected, no DMX |
| RX | Steady | Receiving DMX |

- **DMX LED:** on when the card has valid DMX.
- **RDM:** works only in RX mode.

## 7. Test checklist
**Bench, before the card is fitted:**
- [ ] Every row of the wiring table has continuity, and there is no short VIN↔GND or DMX+↔DMX−.
- [ ] Before connecting it, plug the PD board into a brick and measure 9 V at VOUT.
- [ ] With the brick on J1, header pin 4 reads ≈ 8.6 V.
- [ ] Reverse polarity on the rear pads gives 0 V at pin 4.
- [ ] 9 V on the rear pads gives ≈ 8.6 V at pin 4.
- [ ] With 3.3 V through R1/R2 on pin 11 and pin 12, each LED lights.
- [ ] Pin 2 ↔ 6 is short only while LINK is pressed.

**With the card fitted:**
- [ ] The card's PWR LED is on and the external STATUS LED shows a pattern.

**Function:**
- [ ] Set module A to TX and module B to RX, then link them.
- [ ] DMX from a console into A's IN lights the DMX LED on both modules, and a fixture on B's OUT responds.
- [ ] A second fixture on A's OUT also responds (thru).

**Frame:**
- [ ] All 5 modules power up from one brick.
- [ ] Hot-pulling a module does not reset the others.
- [ ] Brick current is under 1 A at 9 V.

## 8. Check before you order or print
- **Panel cut-outs:** the toggle, button and LED-clip holes are typical values. Measure your parts, set them in `lumenstack_params.scad`, and print one front and one rear panel as a fit test first.
- **Card mounting:** the exact height of the header plastic and TiMo module sets `standoff_h` and `header_pad_h`. Measure your card.
- **PD trigger board:** measure your board and set `pd_board` and `pd_rx_h`, the height of the receptacle centre above the board's underside. The pedestal height comes from these.
- **Lock screws:** check your locking cable's screw pitch. The USB-IF dual-screw spec is 15 mm (`usbc_screw_sp`), but some industrial cables use other pitches, for example 18.5 mm.
- **Antenna position:** if the modules sit in a metal rack, the front-mounted antenna is what gives you range. Do not move it to the rear.
- **Antenna type:** buy an antenna type that LumenRadio lists as approved for the TiMoTwo (see docs.lumenrad.io/timotwo). Otherwise the module's radio certification no longer covers your build. Also check that the plug really is **RP-SMA**: plain SMA looks the same but does not mate.
