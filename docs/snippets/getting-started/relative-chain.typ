#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram({
  machine("g", (0, 0), "G")
  converter("conv", right-of("g", 0.6), size: 0.8)
  block(
    "filter",
    right-of("conv", 0.6),
    width: 1.2,
    height: 0.7,
    body: [Filter],
  )
  bus("pcc", right-of("filter", 0.8), length: 1.6, angle: 90deg, label: [PCC])
  block("ctrl", below("conv", 0.7), width: 1.6, height: 0.6, body: [Control])

  link("g", "conv")
  link("conv", "filter")
  link("filter", "pcc")
  signal("ctrl", "conv")
  signal("pcc", port("ctrl", "east"), from: 0.2)
})
