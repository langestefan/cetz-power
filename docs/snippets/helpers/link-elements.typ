#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram({
  machine("g", (0, 0), "G")
  converter("c", (2, 0.1))
  block("box", (4, -1.5), width: 1.2, height: 0.8, body: [Load])
  link("g", "c")
  link("c", "box")
  link(port("g", "south"), port("box", "west"), stroke: blue)
})
