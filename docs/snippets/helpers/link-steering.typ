#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 1.2cm, {
  bus("a", (0, 0), length: 2.4, label: (content: [a], side: "west"))
  bus("b", (3, -1.8), length: 1.2, label: (content: [b], side: "east"))
  bus("c", (3, 0), length: 1.2, label: (content: [c], side: "east"))

  link("a", "b", from: 0.85, jog: 0.5)
  link("a", "b", from: 0.6, to: 0.2, jog: 0.9, kind: "cable")
  link("a", "c", from: 0.5, side: "north", clearance: 0.9, label: [tie])
})
