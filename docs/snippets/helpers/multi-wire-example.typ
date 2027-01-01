#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 1.2cm, {
  bus("a", (0, 0), length: 2.2, angle: 90deg, label: [substation])
  bus("b", (3, 0), length: 2.2, angle: 90deg, label: [switching station])
  multi-wire("a", "b", count: 4, inset: 0.3)
  multi-wire("b", (1.4, 0), count: 4, inset: 0.3)
})
