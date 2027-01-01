#import "/tests/harness.typ": test
#import "/src/lib.typ": *

// The same label dictionary on every kind of element.
#let l = (content: [label], side: "south", distance: 0.25, size: 6pt)
#test({
  bus("a", (0, 0), (0, 2), label: l)
  bus("b", (4, 0), (4, 2), label: l)
  link("a", "b", label: l)
  wire((0, -1), (4, -1), label: l)
  note((2, -2), [label], side: "south", distance: 0.25, size: 6pt)
  flow-arrow((0, -3), (4, -3), label: l)
  area("box", (-0.6, -4), (4.6, 2.4), label: l)
})

// All eight sides of a rotated symbol: sides are world directions.
#test({
  let sides = (
    "north",
    "north-east",
    "east",
    "south-east",
    "south",
    "south-west",
    "west",
    "north-west",
  )
  for (i, s) in sides.enumerate() {
    machine("m" + str(i), (i * 1.8, 0), "G", angle: 90deg, label: (
      content: text(size: 5pt, s),
      side: s,
      distance: 0.05,
    ))
  }
})

// `upright`, `align` and `at`.
#test({
  transformer("t", (0, 2), (0, 0), label: (content: [T1], upright: true))
  wire((2, 2), (2, 0), label: [along])
  wire((3, 2), (3, 0), label: (content: [flat], upright: false))
  wire((5, 1), (9, 1), label: (content: [20%], at: 20%))
  wire((5, 0), (9, 0), label: (content: [two \ lines], align: center))
})

// A routed wire is captioned on its longest leg.
#test({
  wire((0, 0), (0.5, 0), (0.5, -2), (1, -2), label: [longest])
})

// Global and family defaults cascade per key.
#test({
  cetz.draw.set-style(cetz-power: (
    label: (size: 5pt),
    load: (label: (side: "west")),
  ))
  load("a", (0, 0), label: [west])
  load("b", (2, 0), label: (content: [north], side: "north"))
  ground("c", (4, 0), label: [5pt])
})
