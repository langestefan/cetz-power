#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 2.6cm, {
  // One colour per technology, for every energy park in the diagram.
  cetz.draw.set-style(cetz-power: (
    energy-park: (
      wind-fill: rgb("#3c434a"),
      solar-fill: rgb("#1f5fa8"),
      battery-fill: rgb("#2e8b57"),
    ),
  ))
  energy-park("a", (0, 0), wind: 3, solar: 1)
  energy-park("b", (1.2, 0), solar: 2, battery: true)
  energy-park("c", (2.4, 0), wind: 2, solar: 3, battery: true)
})
