#import "/tests/harness.typ": expect, test
#import "/src/lib.typ": *

// Every combination of wind (rows), solar and battery (columns).
#let grid(..args) = for wind in range(4) {
  for solar in range(4) {
    for battery in (false, true) {
      if wind + solar == 0 and not battery { continue }
      energy-park(
        "p" + str(wind) + str(solar) + str(int(battery)),
        ((solar + 4 * int(battery)) * 1.3, -1.3 * wind),
        wind: wind,
        solar: solar,
        battery: battery,
        ..args,
      )
    }
  }
}

#test(grid(size: 1.1))

// Two panels up the slope, without the box.
#test(grid(size: 1.1, panels: 2, box: false))

// A colour per technology, on a tinted box.
#test({
  cetz.draw.set-style(cetz-power: (
    energy-park: (
      size: 2,
      fill: rgb("#f4f1e8"),
      wind-fill: rgb("#3c434a"),
      solar-fill: rgb("#1f5fa8"),
      battery-fill: rgb("#2e8b57"),
    ),
  ))
  energy-park("a", (0, 0), wind: 2, solar: 2, battery: true)
  energy-park("b", (2.4, 0), wind: 3, solar: 3, panels: 2, battery: true)
  energy-park("c", (4.8, 0), solar: 2, battery: true)
})

// Scaled and rotated; line weights follow.
#test({
  energy-park("a", (0, 0), wind: 2, solar: 1, battery: true)
  energy-park("b", (2, 0), wind: 2, solar: 1, battery: true, scale: 2)
  energy-park("c", (4, 0), wind: 2, solar: 1, battery: true, angle: 30deg)
})

// Wired via a compass anchor, with an outside label; anchors sit on the box.
#test({
  bus("b1", (2.2, 0), length: 1.0, angle: 90deg)
  energy-park("hpp", (0, 0), wind: 2, battery: true, label: [HPP 1])
  wire("hpp.east", "b1.mid")
  expect("hpp.east", (0.45, 0))
  expect("hpp.north-west", (-0.45, 0.45))
})

// Two-node placement: body at the midpoint, leads to the endpoints.
#test({
  bus("b1", (0, 0), length: 1.0, angle: 90deg)
  bus("b2", (3, 0), length: 1.0, angle: 90deg)
  energy-park("link", "b1.mid", "b2.mid", solar: 2)
})
