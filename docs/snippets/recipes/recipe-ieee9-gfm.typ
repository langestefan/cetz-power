#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 9pt)

// The IEEE nine-bus system with grid-forming converters (after Fig. 16 of
// IEEE 11511791): GFM 1–3 replace the machines at buses 1–3, two
// grid-following loads sit at buses 5 and 8, and a synchronous generator
// shares bus 8. The drawing is symmetric about the axis through buses 8 and 4,
// so the right half is the left half mirrored. Converters turn their AC (≈)
// triangle toward the grid.
#diagram(length: 1cm, {
  let (blue, red) = (rgb("#2f5496"), rgb("#c00000"))
  let (gfm, gfl) = (rgb("#dbe5f1"), rgb("#d9d9d9")) // converter fills

  cetz.draw.set-style(cetz-power: (
    bus: (length: 0.9, label: (distance: 0.02)),
    transformer: (radius: 0.23, distance: 0.2),
    converter: (stroke: 0.9pt, label: (distance: 0.12)),
  ))

  let y8 = -1.15 // row of the two devices at bus 8
  let left(p) = p
  let right(p) = mirror(p, x: 0)

  // ── Buses ───────────────────────────────────────────────────────
  for (n, x) in (
    ("2", -5.65),
    ("7", -4.15),
    ("8", 0),
    ("9", 4.15),
    ("3", 5.65),
  ) {
    bus(n, (x, 0), angle: 90deg, label: n)
  }
  bus("5", left((-3.7, -1.6)), length: 1.2, label: (content: [5], side: "west"))
  bus("6", right((-3.7, -1.6)), length: 1.2, label: (
    content: [6],
    side: "east",
  ))
  bus("4", (0, -3.0), length: 1.6, label: (content: [4], side: "east"))
  bus("1", (0, -4.2), length: 0.8, label: (content: [1], side: "east"))

  // ── Network ─────────────────────────────────────────────────────
  transformer("t27", "2", "7")
  transformer("t93", "9", "3")
  transformer("t41", "4", "1")
  link("7", "8")
  link("8", "9")
  link("7", "5", from: 0.22, to: 0.33)
  link("9", "6", from: 0.22, to: 0.67)
  // Funnels from buses 5 and 6 into bus 4: equal stubs, mirrored diagonals.
  for side in (left, right) {
    elbow(side((-3.5, -1.6)), side((-0.4, -3.0)), corner: "v", stub: 0.35)
  }
  // Bus 8 feeds a device on either side, each through its own transformer.
  for (side, name) in ((left, "tl2"), (right, "tsg")) {
    let corner = side((-0.4, y8))
    link("8", corner, from: 0.22)
    transformer(name, corner, side((-2.1, y8)))
  }

  // ── Converters and machine ──────────────────────────────────────
  let conv(name, pos, body, fill, paint, kind: "ac-dc") = converter(
    name,
    pos,
    kind: kind,
    fill: fill,
    label: text(fill: paint, body),
  )
  conv("gfm2", (-6.55, 0), [GFM 2], gfm, blue, kind: "dc-ac")
  conv("gfm3", (6.55, 0), [GFM 3], gfm, blue)
  conv("gfm1", (0, -4.85), [GFM 1], gfm, blue)
  wire("gfm2.east", "2")
  wire("gfm3.west", "3")
  wire("gfm1.north", "1")
  conv("gfl2", (-2.45, y8), [GFL load 2], gfl, red, kind: "dc-ac")
  voltagesource("sg", (2.42, y8), kind: "sin", radius: 0.32, label: (
    content: text(fill: red)[SG],
    side: "south",
    distance: 0.06,
  ))

  let tap = bus-frac("5", 0.33)
  transformer("tl1", tap, shift(tap, y: -1))
  conv("gfl1", shift(tap, y: -1.35), [GFL load 1], gfl, red)
  load("l6", bus-frac("6", 0.67))
})
