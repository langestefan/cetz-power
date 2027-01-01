#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 2.6cm, {
  // One colour per technology, for every wind farm in the diagram.
  cetz.draw.set-style(cetz-power: (
    wind-farm: (
      wind-fill: rgb("#3c434a"),
      solar-fill: rgb("#1f5fa8"),
      battery-fill: rgb("#2e8b57"),
    ),
  ))
  wind-farm("a", (0, 0), turbines: 3, solar: 1)
  wind-farm("b", (1.2, 0), turbines: 1, battery: true)
  wind-farm("c", (2.4, 0), turbines: 2, solar: 3, battery: true)
})
