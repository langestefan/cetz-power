#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)
#diagram({
  let parts = (capacitor, resistor, inductor, diode, battery)
  for (part, x) in parts.zip(range(5)) {
    part("p" + str(x), (1.2 * x, 0), (1.2 * x, -1.6))
  }
  wire((0, 0), (4.8, 0))
  wire((0, -1.6), (4.8, -1.6))
})
