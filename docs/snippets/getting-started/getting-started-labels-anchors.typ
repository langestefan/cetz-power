#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 1.2cm, {
  // Default — the automatic free side (north beside a horizontal run).
  transformer("t1", (0, 0), (2, 0), label: [default])

  // side: "south" puts the text below the symbol.
  transformer("t2", (0, -1.4), (2, -1.4), label: (
    content: [south],
    side: "south",
  ))

  // distance: widens the gap between the symbol and the text.
  transformer("t3", (4, 0), (6, 0), label: (
    content: [far north],
    distance: 0.6,
  ))

  // A named anchor of the symbol is captioned with note().
  transformer("t4", (4, -1.4), (6, -1.4))
  note("t4.primary", [primary], side: "south-west", size: 8pt)
})
