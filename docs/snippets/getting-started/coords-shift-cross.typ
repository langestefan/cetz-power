#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 1.2cm, {
  bus("b1", (0, 0), length: 2, label: [b1])
  bus("b2", (3.5, -1.4), length: 1.4, angle: 90deg, label: [b2])

  // Down from b1 to the height of b2, then across.
  wire("b1", cross("b1", "b2"), "b2")

  // A load on a short line of its own, 0.8 to the left of the corner.
  let p = shift(cross("b1", "b2"), x: -0.8)
  wire(cross("b1", "b2"), p)
  load("l1", p, label: [load])
})
