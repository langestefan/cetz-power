#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 8pt)

// TU/e thesis fig. 4.9, the urban LV benchmark grid: a 10/0.4 kV OLTC
// transformer feeds three radial 400 V feeders with 34 buses. Five normally
// open switches S1–S5 tie the feeder ends together along the right edge. Firm
// loads are black, flexible loads blue.
//
// Each feeder is one `bus-run` over a table of segment lengths [m] and
// devices, so the bus positions follow from the cable data. Branches and ties
// refer to the buses by name.
#diagram(length: 1cm, {
  // ── Layout constants ────────────────────────────────────────────
  // y of each feeder and sub-feeder
  let row = (t: 12, a: 10, b: 8.05, m: 6.4, s: 4.65, c: 3, d: 1.35)
  let x2 = 4.6 // bus 2
  let turn = 0.45 // branches run this far sideways before they turn
  let off = 0.29 // and join a bus this far off its centre
  let tail = 1.0 // end of a feeder → its tie switch

  cetz.draw.set-style(cetz-power: (
    bus: (label: (distance: 0.03)),
    wire: (label: (size: 5.5pt, distance: 0.05)),
    note: (label: (size: 8pt, align: center)),
    transformer: (radius: 0.18, distance: 0.2),
    switch: (label: (side: "east", distance: 0.02)),
    pv-panel: (size: 0.2, lead: 0.1),
  ))

  // ── Devices: an L-bend off the lower body of a bus ──────────────
  let tap(info) = shift(info.at, y: -0.38)
  let firm(info) = load(info.name, tap(info), elbow: 0.26)
  let flex(info) = load(
    info.name,
    tap(info),
    elbow: 0.26,
    stroke: rgb("#29abe2"),
  )
  let pv(info) = pv-panel(info.name, tap(info), elbow: 0.38)

  // ── Building blocks ─────────────────────────────────────────────
  // A row of buses, each `(number, device)` with the cable length into it.
  let run(name, start, ..stations) = bus-run(name, start, pitch: 0.048, {
    for (n, device, ..length) in stations.pos() {
      let st = (name: str(n), device: device)
      if length != () { st.length = length.first() }
      (st,)
    }
  })
  // A cable from `bus` that turns once and starts the sub-feeder on `y`.
  let branch(bus, y, length, at: off) = {
    let corner = shift(bus, x: turn, y: at)
    wire(shift(bus, y: at), corner, cross(corner, y), label: (
      content: [#length m],
      side: "west",
    ))
  }
  // A normally open tie: out of `from`, down the column `x` through the
  // switch, and into `to`.
  let tie(name, from, x, to, length) = {
    let corner = cross(x, from)
    let pin = shift(corner, y: -0.55)
    let pin2 = shift(pin, y: -0.54)
    wire(from, corner, pin)
    switch(name, pin, pin2, label: name)
    wire(pin2, cross(x, to))
    wire(cross(x, to), to, label: [#length m])
  }

  // ── Substation ──────────────────────────────────────────────────
  external-grid("grid", (2.56, row.m), angle: 90deg, size: 0.62)
  note("grid.east", [150 MVA,\ 10 kV], distance: 0.25)
  note("grid.west", [External\ Grid], side: "south", distance: 0.25)
  bus("1", (3.38, row.m), length: 1, angle: 90deg, label: [1])
  bus("2", (x2, 4.96), (x2, 8.09), label: [2])
  wire("grid", "1")
  transformer("t12", "1", bus-at("2", "1"), oltc: true, label: (
    content: [10/0.4 kV],
    side: "south",
  ))
  note((2.4, 4.4), side: "south")[
    R = 0.641 Ω/km \ X = 0.085 Ω/km \ Cable capacity = 105 kVA
  ]

  // ── Feeders A, M and C ──────────────────────────────────────────
  let (start-a, start-c) = ((x2 + turn, row.a), (x2 + turn, row.c))
  for (start, tap) in ((start-a, 0.94), (start-c, 0.06)) {
    link("2", start, from: tap, label: (content: [50 m], side: "west"))
  }
  run("a", start-a, ..(
    (3, firm),
    (4, flex, 20),
    (5, pv, 30),
    (10, flex, 25),
    (11, firm, 30),
    (12, pv, 25),
  ))
  run("m", bus-at("2", "1"), ..(
    (13, pv, 40),
    (14, firm, 30),
    (15, flex, 25),
    (16, firm, 20),
    (20, pv, 25),
    (21, flex, 25),
    (22, firm, 20),
  ))
  run("c", start-c, ..(
    (23, firm),
    (24, flex, 25),
    (25, pv, 20),
    (26, flex, 30),
    (27, firm, 20),
    (30, firm, 25),
    (31, firm, 30),
  ))

  // ── Sub-feeders ─────────────────────────────────────────────────
  for (name, bus, y, length, at, stations) in (
    (
      "t",
      "a-5",
      row.t,
      35,
      off,
      (
        (6, firm),
        (7, flex, 20),
        (8, pv, 30),
        (9, firm, 25),
      ),
    ),
    ("b", "m-16", row.b, 30, off, ((17, pv), (18, firm, 25), (19, flex, 30))),
    ("s", "c-27", row.s, 30, off, ((28, flex), (29, firm, 20))),
    // leaves bus 30 above its load
    ("d", "c-30", row.d, 25, -0.15, ((32, pv), (33, firm, 30), (34, flex, 20))),
  ) {
    branch(bus, y, length, at: at)
    run(name, cross(shift(bus, x: turn), y), ..stations)
  }

  // ── Ties S1–S5 ──────────────────────────────────────────────────
  let column = shift("m-22", x: tail) // shared by S2, S3 and S4
  tie("S1", "t-9", shift("t-9", x: tail), shift("a-12", y: off), 30)
  tie("S2", "a-12", column, shift("b-19", y: off), 20)
  tie("S3", "b-19", column, shift("m-22", y: off), 10)
  tie("S4", "m-22", column, shift("s-29", y: off), 5)
  tie("S5", "s-29", shift("c-31", x: tail), "c-31", 5)
})
