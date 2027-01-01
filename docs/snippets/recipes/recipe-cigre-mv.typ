#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 7pt)

// Figure E.1: the modified CIGRE MV network. Bus 0 (110 kV) feeds two 20 kV
// feeders, each through a switch and a 110/20 kV transformer. Feeder 1 is a
// ring closed by S2 and S3; S1 ties the two feeders. Flexible devices (loads,
// rooftop PV, LV feeders) are blue, the firm loads at buses 5 and 9 black.
//
// All buses come first, from one table. Everything else refers to them by
// name, so moving a bus moves its connections.
#diagram(length: 1cm, {
  let flex = rgb("#2b7bba")
  cetz.draw.set-style(cetz-power: (
    bus: (label: (side: "east", size: 6pt, distance: 0)),
    wire: (label: (size: 5pt, distance: 0.11)),
    switch: (label: (size: 5pt, distance: 0.06)),
    load: (stroke: flex, size: 0.14, lead: 0.14),
    pv-panel: (stroke: flex, size: 0.16, aspect: 1.3, lead: 0.12),
  ))

  // ── Feeder boundaries (backdrops) ───────────────────────────────
  area("f1", (-3.3, 0.9), (3.3, 7.6), label: [Feeder 1], stroke: 0.5pt)
  area("f2", (3.5, 0.9), (6.6, 7.6), label: [Feeder 2], stroke: 0.5pt)

  // ── Buses: centre and length ────────────────────────────────────
  for (n, x, y, length, ..side) in (
    ("0", 2.75, 9.6, 7.1, "west"),
    // feeder 1
    ("1", 0, 8.2, 1),
    ("2", 0, 7.2, 1),
    ("3", 0, 6.4, 4.4),
    ("4", -1.6, 5.7, 1.8, "west"),
    ("5", -2.0, 4.8, 1, "west"),
    ("6", 2.3, 2.5, 1.3),
    ("7", 1.6, 4.35, 2),
    ("8", 2.0, 3.45, 1),
    ("10", -0.9, 4.1, 0.9),
    ("11", -0.9, 4.8, 0.9),
    // feeder 2
    ("12", 5.5, 8.2, 1),
    ("13", 5.5, 6.3, 1),
    ("14", 5.5, 4.6, 1),
  ) {
    let side = side.at(0, default: "east")
    bus("b" + n, (x, y), length: length, label: (content: n, side: side))
  }
  bus("b9", (0.1, 3.25), length: 0.7, angle: 90deg, label: (
    content: [9],
    side: "north",
  ))

  // ── 110 kV infeed ───────────────────────────────────────────────
  external-grid("grid", "b0.mid")
  for b in ("b1", "b12") {
    series(
      bus-at("b0", b),
      b,
      switch.with("sw-" + b),
      transformer.with("tx-" + b, radius: 0.15, distance: 0.18, label: (
        content: [110/20 kV],
        side: "west",
        size: 7pt,
      )),
    )
  }

  // ── Lines ───────────────────────────────────────────────────────
  // A line with phase marks and its length, on the side `text`.
  let line(a, b, km, text: auto, ticks: 35%, ..route) = link(
    "b" + a,
    "b" + b,
    label: (content: [#km km], side: text),
    ticks: (at: ticks),
    ..route,
  )
  line("1", "2", 2.8)
  line("2", "3", 4.4)
  line("3", "7", 1.3)
  line("7", "8", 1.7, to: 0.5)
  line("7", "9", 0.3, from: 0.1)
  line("10", "9", 0.8, from: 0.83, text: "west")
  line("11", "10", 0.3, text: "west")
  line("5", "6", 1.5, side: "south", clearance: 1.3)
  line("12", "13", 4.9, ticks: 70%)
  line("13", "14", "3.0")
  // One trunk through buses 3, 4 and 5, lined up on bus 5.
  for (a, b) in (("3", "4"), ("4", "5")) {
    wire(
      bus-at("b" + a, "b5"),
      bus-at("b" + b, "b5"),
      label: (content: [0.6 km], side: "west"),
      ticks: (at: 35%),
    )
  }

  // ── Ring and tie switches ───────────────────────────────────────
  series("b11", bus-at("b4", "b11"), switch.with("s3", label: (
    content: [S3 \ 0.5 km],
    side: "east",
  )))
  series("b6", bus-at("b8", "b6"), switch.with("s2", label: (
    content: [S2 \ 0.2 km],
    side: "east",
  )))
  let tap = bus-frac("b7", 0.9)
  let (from, to) = (shift(tap, y: -0.4), cross("b14", shift(tap, y: -0.4)))
  wire(tap, from)
  series(
    from,
    to,
    wire,
    switch.with("s1", label: [S1]),
    wire.with(ticks: 3, label: (content: [2.0 km], side: "south")),
    spans: (1.2, 0.5, 1.4),
  )
  wire(to, "b14")

  // ── Loads and PV, at fractions of their bus ─────────────────────
  for (n, loads, pvs) in (
    ("1", (0.14,), (0.86,)),
    ("2", (), (0.86,)),
    ("3", (0.5,), ()),
    ("4", (0.5,), ()),
    ("6", (0.82,), ()),
    ("7", (0.5,), ()),
    ("8", (0.15,), ()),
    ("10", (0.14,), ()),
    ("11", (0.14,), (0.86,)),
    ("12", (0.14,), (0.86,)),
    ("13", (0.14,), (0.86,)),
    ("14", (0.14,), ()),
  ) {
    for f in loads { load("l" + n, bus-frac("b" + n, f)) }
    for f in pvs { pv-panel("pv" + n, bus-frac("b" + n, f)) }
  }
  load("l5", bus-frac("b5", 0.2), stroke: black)
  load("l9", bus-frac("b9", 0.15), on: "b9", stroke: black)
  // LV feeders: a transformer with a load.
  for (b, f) in (("b6", 0.18), ("b14", 0.82)) {
    let tap = bus-frac(b, f)
    let foot = shift(tap, y: -0.58)
    transformer(
      "lv-" + b,
      tap,
      foot,
      radius: 0.13,
      distance: 0.16,
      stroke: flex,
    )
    load("lvl-" + b, foot, lead: 0.12)
  }
})
