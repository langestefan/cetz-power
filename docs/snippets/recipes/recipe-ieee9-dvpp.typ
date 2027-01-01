#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 9pt)

// Häberle (ETH), Fig. 3.15, case study III: the IEEE nine-bus system with a
// dynamic virtual power plant (DVPP), an MV grid with a wind plant, a battery
// and a PV plant, connected at buses 4 and 6 through two POC transformers.
//
// The bus positions are read from the published figure in image pixels. All
// connections then follow from the buses.
#diagram(length: 1cm, {
  let s = 0.017 // cm per pixel
  let P = pixel-map(s, height: 489)

  let (blue, pink, gold) = (rgb("#9cdcf0"), rgb("#f3c9ea"), rgb("#f5b426"))
  let gray = rgb("#d9d9d9")

  cetz.draw.set-style(cetz-power: (
    bus: (label: (distance: 0.08)),
    transformer: (radius: 0.23, distance: 0.2),
    voltagesource: (radius: 0.4, fill: gray, label: (distance: 0.12)),
    load: (size: 0.2, lead: 0.16),
    block: (height: 0.5),
  ))

  area(
    "dvpp",
    P(232, 400),
    P(680, 226),
    label: (
      content: text(fill: gold.darken(8%))[DVPP\ area],
      side: "south-west",
      size: 8pt,
    ),
    fill: gray.lighten(58%),
    stroke: gray.darken(25%),
    radius: 0.12,
  )

  // ── Buses: centre in pixels, length in pixels, label side ───────
  for (n, x, y, length, side) in (
    ("2", 187, 60.5, 45, "north"),
    ("7", 281, 60.5, 45, "north"),
    ("8", 372, 60.5, 45, "north"),
    ("9", 463, 60.5, 45, "north"),
    ("3", 557, 60.5, 45, "north"),
    ("1", 281, 191, 45, "north"),
  ) {
    bus(n, P(x, y), length: length * s, angle: 90deg, label: (
      content: n,
      side: side,
    ))
  }
  for (n, x, y, length, side) in (
    ("5", 319.5, 104, 48, "west"),
    ("6", 418, 104, 48, "east"),
    ("4", 369.75, 159, 48, "east"),
    ("d1b", 387.5, 235, 48, "east"),
    ("d1a", 528, 235, 136, "east"),
    ("d7", 387.5, 289, 48, "east"),
    ("d5", 475.5, 289, 48, "east"),
    ("d2", 580.5, 289, 52, "east"),
    ("d8", 375.5, 347, 48, "west"),
    ("d6", 463.5, 347, 48, "west"),
    ("d3", 548.5, 347, 48, "west"),
    ("d4", 618.5, 347, 48, "east"),
  ) {
    bus(n, P(x, y), length: length * s, label: (content: n, side: side))
  }

  // ── Synchronous machines ────────────────────────────────────────
  for (n, x, y, edge, side) in (
    ("1", 237, 191, "east", "west"),
    ("2", 141, 60.5, "east", "south"),
    ("3", 603, 60.5, "west", "south"),
  ) {
    voltagesource("sg" + n, P(x, y), kind: "sin", label: (
      content: [SG #n],
      side: side,
    ))
    wire("sg" + n + "." + edge, n)
  }

  // ── Transmission grid ───────────────────────────────────────────
  transformer("t27", "2", "7")
  transformer("t93", "9", "3")
  link("7", "8")
  link("8", "9")
  link("7", "5", from: 0.2)
  link("9", "6", from: 0.3, to: 0.8)
  // Two mirrored funnels into bus 4: stub, diagonal, stub.
  elbow(bus-frac("5", 0.83), bus-frac("4", 0.13), corner: "v", stub: 0.2)
  elbow(bus-frac("6", 0.17), bus-frac("4", 0.87), corner: "v", stub: 0.2)
  let riser = cross(bus-frac("4", 0.13), "1")
  transformer("t14", "1", riser)
  wire(riser, bus-frac("4", 0.13))

  // ── Points of connection of the DVPP ────────────────────────────
  cetz.draw.set-style(cetz-power: (transformer: (label: (side: "east"))))
  transformer(
    "poc2",
    bus-frac("4", 0.87),
    bus-at("d1b", bus-frac("4", 0.87)),
    label: [POC 2],
  )
  let feed = cross("d1a", "4")
  elbow(bus-frac("6", 0.8), feed, corner: "v")
  transformer("poc1", feed, "d1a", label: [POC 1])

  // ── DVPP grid ───────────────────────────────────────────────────
  link("d1b", "d7")
  link("d1a", "d5")
  link("d1a", "d2")
  link("d7", "d8", to: 0.5)
  link("d5", "d6", to: 0.5)
  link("d2", "d3", from: 0.25, to: 0.5)
  link("d2", "d4", from: 0.75, to: 0.5)
  link("d6", "d3", from: 0.8, to: 0.2, side: "north", clearance: 0.29)

  // ── Plants, each through its own transformer ────────────────────
  for (name, body, x, y, fill, edge, tap) in (
    ("wind", [wind], 293, 317, blue, "east", bus-frac("d8", 0.25)),
    ("bess", [BESS], 380, 381, pink, "east", "d6"),
    ("pv", [PV], 632, 381, gold, "west", "d3"),
  ) {
    block(name, P(x, y), body: body, fill: fill)
    let corner = cross(tap, name)
    transformer(
      "t-" + name,
      name + "." + edge,
      corner,
      radius: 0.14,
      distance: 0.15,
    )
    wire(corner, tap)
  }

  // ── Constant-power loads ────────────────────────────────────────
  load("l5", "5")
  load("l8", bus-frac("8", 0.25), on: "8", elbow: 0.4)
  load("l4", "4", on: "4", side: "north")
  load("l9", bus-frac("9", 0.8), angle: 180deg, elbow: -0.2)
  load("ld3", bus-frac("d3", 0.2))
  load("ld4", bus-frac("d4", 0.75), on: "d4", side: "north")
  load("ld5", bus-frac("d5", 0.75), on: "d5", side: "north")
  load("ld6", bus-frac("d6", 0.8))
  // up, then to the right
  load("ld7", bus-frac("d7", 0.75), angle: 90deg, elbow: 0.18)
  load("ld8", bus-frac("d8", 0.75), angle: 90deg, elbow: 0.18)
})
