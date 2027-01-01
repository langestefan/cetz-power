#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 1.2cm, {
  bus("a", (0, 0), length: 1.2, angle: 90deg)
  bus("b", (3, 0), length: 1.2, angle: 90deg)
  wire("a", "b", ticks: 3, label: (content: [2.8 km], at: 70%))
})
