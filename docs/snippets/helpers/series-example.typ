#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 1.2cm, {
  bus("hv", (0, 0), length: 2, label: [110 kV])
  bus("mv", (0, -3.6), length: 2, label: (content: [20 kV], side: "south"))
  series(
    "hv",
    "mv",
    switch.with("q1", label: [Q1]),
    transformer.with("t1", radius: 0.3, label: [T1]),
    breaker.with("cb1", label: [CB1]),
  )
})
