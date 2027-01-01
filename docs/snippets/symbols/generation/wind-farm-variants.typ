#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram(length: 1.7cm, {
  let text-at(x, y, body) = cetz.draw.content((x, y), body)
  text-at(0, 0, raw("turbines:"))
  // One to three turbines, zero to three solar rows, with and without battery.
  for solar in (0, 1, 2, 3) {
    for battery in (false, true) {
      let x = 1 + solar * 1.1 + if battery { 4.7 } else { 0 }
      text-at(x, 0, raw("solar: " + str(solar)))
      for turbines in (1, 2, 3) {
        wind-farm(
          "wf" + str(turbines) + str(solar) + str(int(battery)),
          (x, 0.35 - 1.1 * turbines),
          turbines: turbines,
          solar: solar,
          battery: battery,
        )
      }
    }
  }
  for turbines in (1, 2, 3) {
    text-at(0, 0.35 - 1.1 * turbines, raw(str(turbines)))
  }
  text-at(2.65, 0.3, raw("battery: false"))
  text-at(7.35, 0.3, raw("battery: true"))
})
