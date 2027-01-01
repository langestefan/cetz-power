#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram({
  block("ref", (0, 0), width: 1.8, height: 1.4, body: [Controller])
  for (at, name) in ((20%, $P$), (50%, $Q$), (80%, $V$)) {
    let pin = port("ref", "west", at)
    signal(shift(pin, x: -0.8), pin)
    note(shift(pin, x: -0.8), name, side: "west")
  }
  breaker("cb", (2.6, 1), (2.6, -1))
  signal("ref", port("cb", "west"), label: [trip])
})
