#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 7pt)

// Figuur 10.16: Fase-aardsluiting in een zwevend MS-net.
// Phase-to-earth fault on an isolated (floating) MV network. Three phases
// leave a delta-connected source on the left. Each has a capacitance to
// the green earth rail. A lightning bolt on phase c marks the fault
// current, which returns through the ground.
#diagram(length: 1.2cm, {
  // Colours of the source figure: currents, capacitor leads, earth.
  let (r, b, g) = (rgb("#cc1122"), rgb("#2244aa"), rgb("#33aa33"))
  let (width, pitch) = (6.8, 0.8) // length of a phase, distance between them

  cetz.draw.set-style(cetz-power: (
    inductor: (
      bumps: 4,
      bump-radius: 0.1,
      lead-in: 0.15,
      lead-out: 0.15,
      stroke: 1pt + r,
    ),
    capacitor: (plate-width: 0.4, plate-gap: 0.1),
  ))
  let current = flow-arrow.with(stroke: 1pt + r)

  // ── Earth rail, and the phases above it ─────────────────────────
  bus("earth", (-0.4, 0), (width + 0.4, 0), stroke: 2pt + g)
  ground("gnd", bus-frac("earth", 0.57), kind: "earth", lead: 0.18)
  for (i, phase) in ("c", "b", "a").enumerate() {
    let y = 1.4 + i * pitch
    inductor("L" + phase, (0, y), angle: -90deg)
    bus(phase, "L" + phase + ".out", (width, y), stroke: 0.8pt)
    note((width, y), strong(phase), side: "east")

    // Current: towards the source in a and b, towards the fault in c.
    let (near, far) = (bus-frac(phase, 0.15), bus-frac(phase, 0.32))
    let ends = if phase == "c" { (near, far) } else { (far, near) }
    current(..ends, label: (
      content: text(fill: r, $I_(k 1 phase)$),
      side: "north",
      size: 6pt,
      distance: 0.12,
    ))
  }

  // ── Delta: the end of each coil to the start of the next ────────
  for (from, to) in (("La", "Lb"), ("Lb", "Lc")) {
    let (from, to) = (from + ".in", to + ".out")
    wire(from, shift(from, y: -0.2), shift(to, y: 0.2), to)
  }
  let top = shift("La.out", y: 0.2)
  link(port("Lc", "west"), top, clearance: 0.2)
  wire(top, "La.out")

  // ── Capacitance of each phase to earth ──────────────────────────
  for (i, phase) in ("a", "b", "c").enumerate() {
    let top = shift(bus-frac(phase, 0.55), x: 0.6 * i)
    let foot = cross(top, "earth")
    let plates = shift(foot, y: 0.45)
    capacitor("C" + phase, plates, angle: 180deg, lead: 0.05)
    wire(top, plates, stroke: 1pt + b)
    wire("C" + phase + ".out", foot, stroke: 1pt + b)
    if phase != "c" {
      current(shift(plates, x: 0.12, y: 0.15), shift(top, x: 0.12, y: -0.1))
    }
  }

  // ── The fault ───────────────────────────────────────────────────
  let hit = bus-frac("c", 0.87)
  bolt(
    "fault",
    hit,
    shift(cross(hit, "earth"), x: 0.1),
    stroke: 1.5pt + r,
    arrow-color: r,
    label: (
      content: text(size: 7pt, fill: r, $I_(k t)$),
      side: "south-east",
      distance: 0.15,
    ),
  )
})
