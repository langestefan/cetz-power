#import "/tests/harness.typ": expect, test
#import "/src/lib.typ": *

#let grid(..args) = for turbines in (1, 2, 3) {
  for solar in (0, 1, 2, 3) {
    for battery in (false, true) {
      wind-farm(
        "w" + str(turbines) + str(solar) + str(int(battery)),
        ((solar + 4 * int(battery)) * 1.3, -1.3 * turbines),
        turbines: turbines,
        solar: solar,
        battery: battery,
        ..args,
      )
    }
  }
}

// Every combination of turbines, solar rows and battery.
#test(grid(size: 1.1))

// Two panels up the slope, without the box.
#test(grid(size: 1.1, panels: 2, box: false))

// A colour per technology, on a tinted box.
#test({
  cetz.draw.set-style(cetz-power: (
    wind-farm: (
      size: 2,
      fill: rgb("#f4f1e8"),
      wind-fill: rgb("#3c434a"),
      solar-fill: rgb("#1f5fa8"),
      battery-fill: rgb("#2e8b57"),
    ),
  ))
  wind-farm("a", (0, 0), turbines: 2, solar: 2, battery: true)
  wind-farm("b", (2.4, 0), turbines: 3, solar: 3, panels: 2, battery: true)
})

// Scaled and rotated; line weights follow.
#test({
  wind-farm("a", (0, 0), turbines: 2, solar: 1, battery: true)
  wind-farm("b", (2, 0), turbines: 2, solar: 1, battery: true, scale: 2)
  wind-farm("c", (4, 0), turbines: 2, solar: 1, battery: true, angle: 30deg)
})

// Wired via a compass anchor, with an outside label; anchors sit on the box.
#test({
  bus("b1", (2.2, 0), length: 1.0, angle: 90deg)
  wind-farm("hpp", (0, 0), turbines: 2, battery: true, label: [HPP 1])
  wire("hpp.east", "b1.mid")
  expect("hpp.east", (0.45, 0))
  expect("hpp.north-west", (-0.45, 0.45))
})

// Two-node placement: body at the midpoint, leads to the endpoints.
#test({
  bus("b1", (0, 0), length: 1.0, angle: 90deg)
  bus("b2", (3, 0), length: 1.0, angle: 90deg)
  wind-farm("link", "b1.mid", "b2.mid", solar: 2)
})
