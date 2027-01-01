#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram({
  cetz.draw.set-style(cetz-power: (transformer: (radius: 0.2, distance: 0.2)))
  block("a", (0, 0), width: 1, height: 0.8, body: [110 kV])
  block("b", (2.5, -2.6), width: 1, height: 0.8, body: [20 kV])
  block("c", (-3, -2.6), width: 1, height: 0.8, body: [10 kV])
  // On the last leg, and on the first.
  series("a", "b", breaker.with("cb"), transformer.with("t"), leg: -1)
  series("a", "c", transformer.with("t2"), leg: 0)
})
