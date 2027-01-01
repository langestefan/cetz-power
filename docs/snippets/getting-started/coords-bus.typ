#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 1.2cm, {
  bus("hv", (0, 0), length: 5, label: (content: [hv], side: "east"))
  bus("m1", (-1.4, -1.6), length: 1.6, label: (content: [m1], side: "west"))
  bus("m2", (1.6, -1.6), length: 1.6, label: (content: [m2], side: "east"))

  // Opposite the centre of each lower bar.
  transformer("t1", bus-at("hv", "m1"), "m1", radius: 0.2, distance: 0.2)
  transformer("t2", bus-at("hv", "m2"), "m2", radius: 0.2, distance: 0.2)

  // Three evenly spaced loads.
  for (i, p) in bus-taps("m2", 3).enumerate() { load("l" + str(i), p) }
})
