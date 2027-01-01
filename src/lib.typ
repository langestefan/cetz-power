// cetz-power — a Typst package for drawing power-system single-line diagrams.
//
// A thin wrapper around CeTZ: symbols with named anchors, buses, wires that
// route themselves, and helpers for the coordinates in between.
//
//     #import "@preview/cetz-power:0.2.0": *
//     #diagram({
//       bus("b1", (0, 0), length: 2, label: [10 kV])
//       external-grid("g", shift("b1.mid", y: 1))
//       wire("g.in", "b1.mid")
//       load("ld", bus-frac("b1", 0.8), on: "b1")
//     })

// External dependency (re-exported so users can reach CeTZ if they need to).
#import "deps.typ": cetz

// Canvas wrapper — use this instead of cetz.canvas().
#import "canvas.typ": diagram

// Core building block, exposed so users can define their own symbols.
#import "core.typ": symbol

// Default style dictionary — inspect or extend with `set-style(cetz-power: ...)`.
#import "styles.typ": default as default-styles

// ── Symbols ──────────────────────────────────────────────────────────────
//
// One directory per family under `src/symbols/`, one file per symbol.

// Grid
#import "symbols/grid/bus.typ": bus
#import "symbols/grid/wire.typ": elbow, wire
#import "symbols/grid/junction.typ": junction
#import "symbols/grid/external-grid.typ": external-grid
#import "symbols/grid/autotransformer.typ": autotransformer
#import "symbols/grid/transformer.typ": transformer
#import "symbols/grid/transformer3.typ": transformer3
#import "symbols/grid/ct.typ": ct
#import "symbols/grid/vt.typ": vt

// Generation
#import "symbols/generation/block.typ": block
#import "symbols/generation/machine.typ": machine
#import "symbols/generation/plant.typ": plant
#import "symbols/generation/pv-panel.typ": pv-panel
#import "symbols/generation/energy-park.typ": energy-park

// Loads
#import "symbols/loads/load.typ": load
#import "symbols/loads/factory.typ": factory
#import "symbols/loads/ev-charger.typ": ev-charger

// Electrical components (passive + sources + ground)
#import "symbols/electrical/battery.typ": battery
#import "symbols/electrical/capacitor.typ": capacitor
#import "symbols/electrical/resistor.typ": resistor
#import "symbols/electrical/inductor.typ": inductor
#import "symbols/electrical/diode.typ": diode
#import "symbols/electrical/voltagesource.typ": voltagesource
#import "symbols/electrical/currentsource.typ": currentsource
#import "symbols/electrical/converter.typ": converter
#import "symbols/electrical/igbt.typ": igbt
#import "symbols/electrical/ground.typ": ground
#import "symbols/electrical/bolt.typ": bolt

// Protection & switching
#import "symbols/protection/arrester.typ": arrester
#import "symbols/protection/switch.typ": switch
#import "symbols/protection/breaker.typ": breaker
#import "symbols/protection/fuse.typ": fuse
#import "symbols/protection/relay.typ": relay

// Control-scheme junctions (block-diagram notation)
#import "symbols/control/adder.typ": adder
#import "symbols/control/mixer.typ": mixer

// Winding configurations (transformer vector groups)
#import "symbols/winding/delta.typ": delta
#import "symbols/winding/wye.typ": wye
#import "symbols/winding/zigzag.typ": zigzag

// ── Coordinates ─────────────────────────────────────────────────────────

#import "coords.typ": bus-at, bus-frac, bus-taps, cross, mirror, shift, spread
#import "place.typ": above, below, left-of, port, right-of

// ── Composition helpers ─────────────────────────────────────────────────

#import "helpers/area.typ": area
#import "helpers/flow-arrow.typ": flow-arrow
#import "helpers/note.typ": note
#import "helpers/phase-ticks.typ": phase-ticks
#import "helpers/multi-wire.typ": multi-wire
#import "helpers/feeder.typ": feeder
#import "helpers/bus-run.typ": bus-run
#import "helpers/dali.typ": dali
#import "helpers/link.typ": link, signal
#import "helpers/series.typ": series
#import "helpers/pixel-map.typ": pixel-map
