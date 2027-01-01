#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram(length: 1.7cm, {
  let text-at(x, y, body) = cetz.draw.content((x, y), body)
  let y-of(wind) = -0.75 - 1.1 * wind
  // Zero to three turbines and solar rows, with and without battery.
  for battery in (false, true) {
    let x0 = if battery { 5.7 } else { 1 }
    text-at(x0 + 1.65, 0.3, raw("battery: " + repr(battery)))
    for solar in range(4) {
      let x = x0 + solar * 1.1
      text-at(x, 0, raw("solar: " + str(solar)))
      for wind in range(4) {
        if wind + solar == 0 and not battery { continue }
        energy-park(
          "park" + str(wind) + str(solar) + str(int(battery)),
          (x, y-of(wind)),
          wind: wind,
          solar: solar,
          battery: battery,
        )
      }
    }
  }
  for wind in range(4) { text-at(0, y-of(wind), raw("wind: " + str(wind))) }
})
