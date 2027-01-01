#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 8pt)

// Phase to Phase, "Netten voor distributie van elektriciteit", fig. 2.8 —
// a distribution network with hoofdring (main ring), subring and uitloper
// (spur). A 150 kV rail feeds two transformers onto a double 10 kV rail. The
// ring leaves the rails at the top, returns at the bottom, and is operated
// open at the two "netopeningen". Points are `junction`s: filled = closed,
// hollow = open. The × marks are switchgear (`breaker(kind: "cross")`).
#diagram(length: 1cm, {
  let hv = red
  // Rows, from the top: two bays, with the ring between them.
  let row = (t1: 0, ring: -0.9, t2: -1.4, tie: -2.05, back: -2.75)
  let (top, bottom) = (0.45, -3.15) // ends of the rails
  let sub = -0.7 // subring and spur, below the row they leave

  cetz.draw.set-style(cetz-power: (
    breaker: (kind: "cross", size: 0.22),
    transformer: (radius: 0.23, distance: 0.28),
  ))

  // Stations along a line: closed points at fractions between its ends.
  let stations(line, a, b, ..at) = for (i, t) in at.pos().enumerate() {
    junction(line + str(i), (a, t, b))
  }
  let caption(at, body, side: "north") = note(at, body, side: side, size: 8pt)

  // ── Rails and transformer bays ──────────────────────────────────
  bus("hv", (0, row.t2 - 0.45), (0, top), stroke: hv)
  bus("a", (2.05, bottom), (2.05, top))
  bus("b", (2.95, bottom), (2.95, top))
  for bay in ("t1", "t2") {
    let y = row.at(bay)
    series(
      cross("hv", y),
      cross("a", y),
      breaker.with("h" + bay, stroke: hv),
      transformer.with(bay, primary-stroke: hv),
      breaker.with("m" + bay),
      spans: (0.35, 1.2, 0.5),
    )
    wire(cross("a", y), cross("b", y))
  }
  series(cross("a", row.tie), cross("b", row.tie), breaker.with("tie"))

  // ── Main ring, with its two open points at the top right ────────
  let (out, back) = (cross("a", row.ring), cross("a", row.back))
  let node = shift(out, x: 8.45) // the node with the open points
  let corner = shift(node, x: 0.7)
  wire(out, node)
  switch(
    "no1",
    node,
    shift(node, x: 0.35),
    switch-length: 0.35,
    pivot-radius: 0,
    open-angle: -30deg,
  )
  wire(shift(node, x: 0.35), corner, cross(corner, back), back)
  stations("out", out, node, 30.5%, 47.5%, 61%, 69.5%, 86%, 100%)
  stations("back", back, cross(corner, back), 36%, 51%, 59%, 72%, 87%, 100%)

  // ── Subring and spur ────────────────────────────────────────────
  let tap = (out, 47.5%, node)
  let (from, to) = (shift(tap, y: sub), shift(node, y: sub))
  series(tap, from, breaker.with("sub"))
  caption((from, 50%, to), [Subring], side: "south")
  let pin = shift(node, y: -0.42)
  wire(from, to, pin)
  switch(
    "no2",
    pin,
    shift(pin, y: 0.3),
    switch-length: 0.3,
    pivot-radius: 0,
  )
  stations("sub", from, to, 0%, 21%, 47%, 79%)

  let tap = (back, 51%, cross(corner, back))
  let (from, to) = (shift(tap, y: sub), shift(tap, x: 3, y: sub))
  series(tap, from, breaker.with("spur"))
  wire(from, to)
  caption((from, 50%, to), [Uitloper], side: "south")
  stations("spur", from, to, 15%, 61%, 100%)

  // ── Points on the rails, feeder heads ───────────────────────────
  for (rail, y, open) in (
    ("a", "t1", false),
    ("b", "t1", true),
    ("a", "ring", false),
    ("b", "ring", true),
    ("a", "t2", true),
    ("b", "t2", true),
    ("a", "tie", false),
    ("b", "tie", false),
    ("a", "back", true),
    ("b", "back", false),
  ) { junction(rail + y, cross(rail, row.at(y)), open: open) }
  for y in ("ring", "back") {
    breaker("head-" + y, right-of(cross("b", row.at(y)), 0.15))
  }

  // ── Captions ────────────────────────────────────────────────────
  caption("hv.end", [150 kV])
  caption("a.end", [10 kV])
  caption("b.end", [10 kV])
  caption(shift(("hv.end", 50%, "b.end"), y: 0.3), [Onderstation])
  caption(node, [Netopeningen])
  caption((corner, 50%, cross(corner, back)), [Hoofdring], side: "east")
})
