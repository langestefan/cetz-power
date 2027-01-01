#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 7pt)

// IEEE 13-node test feeder with distributed generation. The substation
// (node 650) feeds the trunk through a voltage regulator; XFM-1 steps
// 634 down to 480 V and the 671–692 tie is a (closed) switch. On top of
// the standard feeder, four DER units tie in, all drawn with `plant`.
//
// Node 650 is at the origin, and every other node beside or below the
// previous one. Nodes on the laterals are vertical bars; the trunk nodes
// are horizontal.
#diagram(length: 1.1cm, {
  let drop = 2.1 // trunk node → next
  let lateral = 2.4 // lateral node → next

  cetz.draw.set-style(cetz-power: (
    bus: (length: 0.8, label: (distance: 0.1)),
    load: (size: 0.2, lead: 0.12),
    transformer: (radius: 0.2, distance: 0.18),
  ))

  // ── Nodes ───────────────────────────────────────────────────────
  let trunk(n, pos, length: 1.4) = bus(n, pos, length: length, label: (
    content: n,
    side: "west",
  ))
  let node(n, pos) = bus(n, pos, angle: 90deg, label: n)
  trunk("650", (0, 0), length: 1)
  trunk("632", below("650", drop))
  trunk("671", below("632", drop))
  trunk("680", below("671", drop), length: 1)
  for (trunk, l1, l2, r1, r2) in (
    ("632", "645", "646", "633", "634"),
    ("671", "684", "611", "692", "675"),
  ) {
    node(l1, left-of(trunk, 1.7))
    node(l2, left-of(l1, lateral))
    node(r1, right-of(trunk, 1.7))
    node(r2, right-of(r1, lateral))
  }
  trunk("652", below("684", drop - 0.4, offset: -0.5), length: 1)

  // ── Lines ───────────────────────────────────────────────────────
  external-grid("grid", "650", size: 0.8)
  transformer("reg", "650", "632", oltc: true, label: [Reg.])
  for (a, b) in (
    ("632", "671"),
    ("671", "680"),
    ("646", "645"),
    ("611", "684"),
    ("692", "675"),
  ) { link(a, b) }
  link("645", "632", from: 0.75, to: 0.2)
  link("633", "632", from: 0.75, to: 0.8)
  link("684", "671", from: 0.75, to: 0.2)
  link("684", "652", from: 0.25)
  series("692", "671", switch.with("tie", closed: true), from: 0.75, to: 0.8)
  transformer("xfm1", "633", "634", label: [XFM-1])

  // ── Loads ───────────────────────────────────────────────────────
  for n in ("646", "645", "634", "611", "692", "675") {
    load("l" + n, bus-frac(n, 0.2), on: n, elbow: 0.4)
  }
  load("l671", bus-frac("671", 0.65))
  load("l652", bus-frac("652", 0.25))

  // ── Distributed generation ──────────────────────────────────────
  let (at646, at634, at675) = ("646", "634", "675").map(n => bus-frac(n, 0.75))
  plant("wind", left-of(at646, 1.2), kind: "wind3", label: [Wind park])
  plant("pvbess", right-of(at634, 0.5), kind: "pv-bess2", label: [PV + BESS])
  plant("bess", right-of(at675, 1.2), kind: "bess2", label: [BESS])
  plant("pv", below("680", 1.2), kind: "pv3", label: [PV park])
  wire(at634, port("pvbess", "west"))
  transformer("twind", at646, "wind")
  transformer("tbess", at675, "bess")
  transformer("tpv", "680", "pv")
})
