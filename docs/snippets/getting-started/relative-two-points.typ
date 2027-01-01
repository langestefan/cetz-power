#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram({
  block("a", (0, 0), width: 1, height: 0.8, body: [110 kV])
  block("b", right-of("a", 2), width: 1, height: 0.8, body: [20 kV])
  transformer("t", "a", "b")

  // A component drawn across a box.
  block("choke", right-of("b", 1), width: 1.4, height: 0.8)
  inductor("l", port("choke", "west"), port("choke", "east"), bumps: 3)
  link("b", "choke")
})
