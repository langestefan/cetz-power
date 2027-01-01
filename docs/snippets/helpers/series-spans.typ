#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 1.2cm, {
  bus("a", (0, 0), length: 1.2, angle: 90deg)
  bus("b", (5, 0), length: 1.2, angle: 90deg)
  series(
    "a",
    "b",
    breaker.with("cb"),
    wire.with(ticks: 3, label: (content: [4.2 km], at: 75%)),
    switch.with("q"),
    spans: (1, 2.5, 1),
  )
})
