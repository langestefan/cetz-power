#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 7pt)

// Figuur 10.15: MS-net met een equivalente verbinding voor 200 km kabel.
// MV network with a 200 km cable modelled as an equivalent loop: the upper
// path from K2 to the floating bus Koo and the lower "Kabel" path to K3
// together model the cable. K3 carries the load downstream.
#diagram(length: 1.2cm, {
  let red = rgb("#cc1122") // the source side, up to the transformer

  cetz.draw.set-style(cetz-power: (
    bus: (
      label: (
        side: "north",
        distance: 0.2,
      ),
    ),
  ))
  let vbus = bus.with(angle: 90deg)

  // ── Source, buses ───────────────────────────────────────────────
  machine("V", (0, 0), "V", stroke: 1pt + red, label: (
    content: [Netvoeding],
    side: "south",
  ))
  vbus("K1", right-of("V", 1), length: 0.7, stroke: 1.8pt + red, label: [K1])
  vbus("K2", right-of("K1", 2.2), length: 1.5, label: [K2])
  vbus("K3", right-of("K2", 2.2), length: 1.5, label: [K3])
  vbus("Koo", above("K3", 0.9), length: 0.5, label: [Koo])

  // ── Connections ─────────────────────────────────────────────────
  link("V", "K1", stroke: 1pt + red)
  transformer(
    "T1",
    "K1",
    "K2",
    radius: 0.22,
    distance: 0.35,
    primary-stroke: 1pt + red,
    label: (content: [Transformator], side: "south"),
  )
  link("K2", "Koo", from: 0.5, label: (
    content: [Equivalent van 200 km],
    side: "west",
    upright: false,
    at: 85%,
  ))
  link("K2", "K3", from: 0.25, to: 0.25, label: (
    content: [Kabel],
    side: "south",
    distance: 0.2,
  ))

  // ── Branches of K3 ──────────────────────────────────────────────
  let (generator, demand, motor) = bus-taps("K3", 3, inset: 0.25)
  machine("M", right-of(motor, 2), "M")
  load("L", right-of(demand, 2), angle: 90deg)
  machine("G", right-of(generator, 2), "G")
  wire(motor, port("M", "west"), label: [Motor])
  wire(demand, "L.in", label: [Belasting])
  wire(generator, port("G", "west"), label: [Generator])
})
