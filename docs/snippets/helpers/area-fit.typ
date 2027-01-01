#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram({
  bus("hv", (0, 0), length: 2)
  bus("mv", (0, -2.2), length: 2)
  transformer("t", "hv", "mv", label: [T1])
  external-grid("g", "hv")
  area(
    "st",
    fit: ("hv", "mv"),
    pad: (x: 0.4, top: 0.55, bottom: 0.3),
    fill: luma(240),
    label: [Station],
  )
})
