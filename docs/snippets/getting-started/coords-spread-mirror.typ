#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#diagram(length: 1.2cm, {
  bus("b0", (0, 0), length: 5)
  // One half, drawn twice: as it is, and mirrored in the line x = 0.
  for (side, half) in ((p => p, "r"), (mirror.with(x: 0), "l")) {
    for (i, p) in spread((0.9, -1.2), 2, 1.2).enumerate() {
      let name = half + str(i)
      bus(name, side(p), length: 0.8)
      series(bus-at("b0", name), name, switch.with("q" + name))
      load("ld" + name, name)
    }
  }
})
