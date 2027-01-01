#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram(length: 2.6cm, {
  for (i, panels) in (1, 2).enumerate() {
    energy-park(
      "park" + str(panels),
      (1.3 * i, 0),
      solar: 2,
      panels: panels,
      label: raw("panels: " + str(panels)),
    )
  }
})
