#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram({
  block("ref", (0, 0), width: 1.4, height: 0.9, body: [Reference])
  adder("sum", right-of("ref", 0.8))
  block("pi", right-of("sum", 0.8), width: 0.8, body: [PI])
  block("meas", below("pi", 0.6), width: 1.2, body: [Filter])
  signal("ref", "sum", label: $i^*$)
  signal("sum", "pi")
  signal(port("pi", "east"), port("meas", "east"), label: $v$)
  signal("meas", "sum", label: $i$)
})
