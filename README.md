# LumenStack

A modular, hand-wired **wireless DMX (CRMX) transceiver** system built around the Radical Wireless **LUMEN CARD** (LumenRadio TiMoTwo FX).

Every module is a small 1U-height cassette, 80 × 42 × 110 mm, with:

- one Lumen Card. Each module can be set to **TX or RX** in the LumenRadio Toolbox app or with the LINK button.
- **DMX IN** (3-pin XLR male) and **DMX OUT/THRU** (3-pin XLR female), wired in parallel.
- a **LINK** button, a **STATUS** LED (amber) and a **DMX** LED (green) on the front panel.
- an external **2.4 GHz swivel antenna** (RP-SMA, ~2 dBi), fed from the card's U.FL socket through a pigtail to the front panel.
- **USB-C power** with a built-in 9 V USB-PD trigger. It runs from any USB-C PD brick of 18 W or more, with an ordinary cable or a **screw-lock USB-C cable** (2 × M2, 15 mm).
- **no built-in termination**: terminate the last device of each DMX line with a 120 Ω terminator plug in OUT.

Use the modules **standalone**, or slide up to five into a **19" 1U cassette frame** (or a 2–3 slot desk frame). In the frame, spring-loaded pogo pins power every module from a single USB-C input.

![Front, rear and inside layout, and the 1U frame](docs/layout.svg)

## Repository layout

| Path | What it is |
|---|---|
| [`docs/module-design.md`](docs/module-design.md) | Full design: card pinout, wiring table, layout, frame, assembly, operation, test checklist |
| [`docs/wiring-diagram.svg`](docs/wiring-diagram.svg) | Wiring diagram of one module |
| [`docs/layout.svg`](docs/layout.svg) | Front/rear panels, top view inside, 19" frame (dimensioned) |
| [`docs/bom.csv`](docs/bom.csv) | Bill of materials, per module and for a 5-slot frame |
| [`cad/lumenstack_params.scad`](cad/lumenstack_params.scad) | **All dimensions and positions**: edit here |
| [`cad/lumenstack_module.scad`](cad/lumenstack_module.scad) | Module: tray, lid, front panel, rear panel |
| [`cad/lumenstack_frame.scad`](cad/lumenstack_frame.scad) | 19" 1U frame (3 printable segments) and desk frame |
| `documents/` | Lumen Card manual (v1.3) |

## Wiring at a glance

![Wiring diagram](docs/wiring-diagram.svg)

| Lumen Card pin | Goes to |
|---|---|
| 4 VDD | VIN: USB-C PD board **or** rear pads → diode-OR (2 × SS14) → PTC 500 mA. TVS + 10 µF at the card |
| 6 GND | Star point: XLR pin 1 (IN and OUT), power −, LEDs, button |
| 8 DMX − | XLR pin 2, IN **and** OUT |
| 10 DMX + | XLR pin 3, IN **and** OUT |
| 2 LINK | Push button to GND, 100 nF across it |
| 11 DMX LED | 330 Ω → green LED → GND |
| 12 STATUS LED | 330 Ω → amber LED → GND |
| 1/3/5/7/9 | Radio level outputs, unused (reserved for an LED-bar add-on) |

> ⚠️ IN and OUT are simply in parallel. In **RX** mode the card drives both XLRs, so **never connect a console to a module in RX mode**.

## Getting started

1. **Order parts** from [`docs/bom.csv`](docs/bom.csv).
2. **Measure your parts** and adjust [`cad/lumenstack_params.scad`](cad/lumenstack_params.scad). The panel holes, the PD board size, the Lumen Card mounting height and the lock-screw pitch are all typical values.
3. **Render the STLs** with [OpenSCAD](https://openscad.org):
   ```sh
   cd cad
   for p in tray lid front rear; do openscad -D "part=\"$p\"" -o "module_$p.stl" lumenstack_module.scad; done
   for p in seg1 seg2 seg3 desk;  do openscad -D "part=\"$p\"" -o "frame_$p.stl"  lumenstack_frame.scad;  done
   ```
   Open either `.scad` file without `-D` to see the assembly preview.
4. **Print a test panel first** (front and rear) to check connector fits. Then print everything in PETG: 0.2 mm layers, 4 perimeters, panels face down.
5. **Wire and test** following [`docs/module-design.md`](docs/module-design.md) §5 (assembly) and §7 (test checklist). Test the power section **before** the Lumen Card goes in.

## Using it

| Action | How |
|---|---|
| Set TX/RX | Toolbox app (Bluetooth). Or: LINK ×5, then hold; short presses toggle (STATUS flashes fast = RX, slow = TX); a long press saves |
| Link receivers | Short-press LINK on the **transmitter** |
| Unlink | Hold LINK > 3 s (on TX: all receivers; on RX: only that one) |
| Bluetooth on/off | LINK ×1, then a long press |
| STATUS steady | TX: sending DMX · RX: receiving DMX |
| DMX LED on | Valid DMX present |

The full LED table is in [`docs/module-design.md`](docs/module-design.md) §6.

## Antenna notes

- Stand the antenna vertical for the best all-round range.
- In a rack, the antennas stand about 10 cm above the frame. Leave the unit above free, or mount the frame at the top.
- Use an antenna type that LumenRadio approves for the TiMoTwo, and check the plug is **RP-SMA** (not plain SMA).

## Power notes

- Use a **USB-C PD** brick of 18 W or more. The module asks for 9 V, which leaves ≈ 8.6 V at the card (the card accepts 5–36 V).
  - A plain 5 V source without PD is **not** enough: after the protection diode only ≈ 4.7 V would reach the card.
- One module draws about 1–1.5 W. A full 5-slot frame stays under 1 A at 9 V.
- The input is protected against reverse polarity (Schottky), overcurrent (PTC) and spikes (SMAJ24A TVS). The highest input it accepts is 24 V.

## Status

Design and CAD are a first draft. Nothing has been printed or rendered yet; OpenSCAD was not available when the files were written. Expect to tune the clearances after the first test prints. Open points are listed in [`docs/module-design.md`](docs/module-design.md) §8.
