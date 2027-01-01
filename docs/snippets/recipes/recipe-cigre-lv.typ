#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 7pt)

// Figure 3.6: the modified CIGRE LV network. An 11/0.4 kV transformer feeds
// three radial 400 V feeders: residential (R1–R13), industrial (I1) and
// commercial (C1–C14).
//
// Every node is a named junction, so a branch starts at `"R3"` and a load
// hangs off `"C6"`.
#diagram(length: 1cm, {
  // ── Layout constants ────────────────────────────────────────────
  let (rx, cx) = (-4.6, 2.7) // residential / commercial feeder
  let xm = (rx + cx) / 2 // industrial feeder and infeed
  let by = 6 // LV bus
  let height = 4.2 // LV bus → end of the feeders
  let (rs, cs) = (height / 8, height / 7) // node pitch along the feeders
  let branch = 0.72 // node pitch along the branches
  let (up, down, left, right) = (90deg, -90deg, 180deg, 0deg)

  cetz.draw.set-style(cetz-power: (
    wire: (label: (size: 5pt, distance: 0.04)),
    junction: (radius: 0.05, label: (size: 6pt, distance: 0.11)),
    load: (size: 0.16, lead: 0.4),
    pv-panel: (size: 0.2, aspect: 1.7, lead: 0.16),
  ))

  // ── Helpers ─────────────────────────────────────────────────────
  // Nodes `step` apart from `start`, joined by segments of `length`. `nodes`
  // maps each node's name to the side of its label.
  let chain(start, step, dir, length, nodes, side: auto) = {
    let points = spread(start, nodes.len() + 1, step, angle: dir)
    for (i, (name, label-side)) in nodes.pairs().enumerate() {
      let (a, b) = points.slice(i, 2 + i)
      wire(a, b, label: (content: length, side: side))
      junction(name, b, label: (content: name, side: label-side))
    }
  }
  // A node 30 m below `parent`, with a load.
  let drop(name, parent, side) = {
    chain(parent, 0.6, down, [30m], ((name): side))
    load("l" + name, name)
  }

  // ── Infeed ──────────────────────────────────────────────────────
  external-grid("grid", (xm, 8.3), label: (
    content: [External grid],
    size: 7pt,
  ))
  bus("mv", (xm, 7.3), length: 1.7)
  note("mv.start", [MV Bus], side: "west", size: 6pt)
  note("mv.end", [11kV], side: "east", size: 6pt)
  bus("lv", (xm, by), length: cx - rx + 0.4)
  note(shift("lv.start", x: 2.1), [LV Bus], size: 9pt)
  note(shift("lv.end", x: -1.3), [400V])
  series("grid", "mv", switch.with("s2", label: (
    content: [S2],
    side: "east",
    size: 6pt,
  )))
  transformer("tr", "mv", "lv", radius: 0.22, distance: 0.24, label: (
    content: [11/0.4 kV \ 250 kVA],
    side: "east",
    size: 7pt,
  ))

  // ── Residential feeder ──────────────────────────────────────────
  chain((rx, by), rs, down, [35m], (
    R1: "west",
    R2: "east",
    R3: "west",
    R4: "west",
    R5: "east",
    R6: "west",
    R7: "west",
  ))
  chain("R2", branch, left, [30m], (R8: "north"))
  chain("R5", branch, left, [30m], (R13: "north"))
  chain("R3", branch, right, [35m], (R9: "north", R10: "north", R11: "north"))
  drop("R12", "R11", "east")
  load("lR1", "R1", angle: 90deg)
  load("lR8", "R8", angle: -90deg)
  load("lR13", "R13", angle: -90deg)
  load("lR7", "R7", lead: rs)
  note("R7", shift("R7", y: -rs), [35m], size: 5pt, distance: 0.04)

  // ── Industrial feeder ───────────────────────────────────────────
  chain((xm, by), height - 0.4, down, [100 m], (I1: "west"), side: "west")
  load("lI1", "I1")

  // ── Commercial feeder ───────────────────────────────────────────
  chain((cx, by), cs, down, [30m], (
    C1: "west",
    C2: "east",
    C3: "east",
    C4: "west",
    C5: "west",
    C6: "east",
  ))
  chain("C2", branch, left, [30m], (C7: "north", C8: "north"))
  chain("C4", branch, right, [30m], (C11: "north", C12: "north"))
  drop("C10", "C7", "east")
  drop("C9", "C8", "west")
  drop("C13", "C11", "west")
  drop("C14", "C12", "west")
  load("lC6", "C6", lead: cs)
  note("C6", shift("C6", y: -cs), [30m], size: 5pt, distance: 0.04)

  // ── Rooftop PV ──────────────────────────────────────────────────
  pv-panel("pvR8", "R8")
  pv-panel("pvR9", "R9")
  pv-panel("pvC6", "C6", angle: -90deg)

  for (x, name) in (
    (rx + 0.7, [residential]),
    (xm, [industrial]),
    (cx, [commercial]),
  ) {
    note(
      (x, by - height - 0.6),
      [400V line to line \ #name network],
      side: "south",
      align: center,
    )
  }
})
