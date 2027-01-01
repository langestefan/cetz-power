#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram({
  bus("b", (0, 0), length: 5)
  for (i, tap) in bus-taps("b", 3).enumerate() {
    let n = str(i + 1)
    machine("m" + n, below(tap, 0.5 + 0.3 * i), "M")
    link("b", "m" + n)
  }
  external-grid("g", above("b", 0, offset: -1.5))
})
