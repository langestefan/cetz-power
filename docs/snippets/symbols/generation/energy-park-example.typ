#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 2cm, {
  // Three parks on the same MV bus.
  bus("mv", (0, 1.3), (5.2, 1.3))
  energy-park("wf", (0.8, 0), wind: 3, label: [Wind farm])
  energy-park("pv", (2.6, 0), solar: 2, battery: true, label: [Solar + storage])
  energy-park(
    "hpp",
    (4.4, 0),
    wind: 2,
    solar: 2,
    battery: true,
    label: [Hybrid park],
  )
  wire("wf.north", (0.8, 1.3))
  wire("pv.north", (2.6, 1.3))
  wire("hpp.north", (4.4, 1.3))
})
