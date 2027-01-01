#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 7pt)

// Figuur 8.30: Model van een vast toerental windturbine (fixed-speed
// wind turbine: external grid, transformer, tower cables, generator).
// Every element is placed to the right of the previous one.
#diagram(length: 1.2cm, {
  cetz.draw.set-style(cetz-power: (
    bus: (length: 1.2, label: (align: center)),
    note: (label: (align: center, distance: 0.1)),
  ))
  let vbus = bus.with(angle: 90deg)
  // Power flowing into a bus on its left and out on its right.
  let flows(name, left, right) = {
    note(name, left, side: "south-west")
    note(name, right, side: "south-east")
  }

  machine("V", (0, 0), "V")
  vbus("net", right-of("V", 1.2), label: [Externe net \ 22,000 kV])
  vbus("net2", right-of("net", 2.5), label: [Externe net \ 22,040 kV])
  // The lower bus is the long one: the cables leave it at the bottom.
  vbus("foot", right-of("net2", 3.5, offset: 0.4), length: 2, label: [
    Mastvoet \ 0,928 kV
  ])
  vbus("nacelle", right-of(bus-frac("foot", 0.15), 3), length: 0.6, label: [
    Gondel \ 0,934 kV
  ])
  machine("A", right-of("nacelle", 1.7), "A", label: (
    content: [Asynchrone generator \ 2,760 MW \ -1,163 MVAr],
    side: "north",
    align: center,
  ))

  link("V", "net")
  link("net", "net2")
  transformer(
    "t",
    "net2",
    bus-at("foot", "net2"),
    radius: 0.3,
    label: [23 / 0,96 kV],
  )
  multi-wire("foot", "nacelle", count: 3, from: (0, 0.3))
  link("nacelle", "A")

  let tap = bus-frac("foot", 5 / 6)
  capacitor("c", right-of(tap, 1.25), angle: -90deg, lead-out: 0, label: (
    content: [Q-compensatie \ 0,000 MW \ 1,402 MVAr],
    side: "north",
    align: center,
  ))
  wire(tap, "c")
  note(port("c", "south"), [Qnom = 1,5 MVAr], side: "south", distance: 0.15)

  flows("net", [2,707 MW \ -0,069 MVAr], [-2,707 MW \ -0,069 MVAr])
  flows("net2", [2,712 MW \ 0,039 MVAr], [-2,712 MW \ -0,039 MVAr])
  note(bus-at("foot", "net2"), side: "south-west")[2,735 MW \ 0,226 MVAr]
})
