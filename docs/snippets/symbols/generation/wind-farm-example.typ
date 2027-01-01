#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 2cm, {
  // A wind farm and a hybrid park feeding the same MV bus.
  bus("mv", (0, 1.3), (3.4, 1.3))
  wind-farm("wf", (0.8, 0), turbines: 3, label: [Wind farm])
  wind-farm(
    "hpp",
    (2.6, 0),
    turbines: 2,
    solar: 2,
    battery: true,
    label: [Hybrid park],
  )
  wire("wf.north", (0.8, 1.3))
  wire("hpp.north", (2.6, 1.3))
})
