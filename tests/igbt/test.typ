#import "/tests/harness.typ": test
#import "/src/lib.typ": *

// With and without the anti-parallel diode.
#test({
  igbt("a", (0, 0), label: [Q1])
  igbt("b", (2, 0), diode: false, stroke: blue)
})

// Anchors: a phase leg between two rails.
#test({
  bus("p", (0, 2.4), length: 1.5)
  bus("n", (0, 0), length: 1.5)
  igbt("hi", (0, 1.75))
  igbt("lo", (0, 0.65))
  wire("hi.collector", cross("hi.collector", "p"))
  wire("hi.emitter", "lo.collector")
  wire("lo.emitter", cross("lo.emitter", "n"))
  wire("hi.gate", shift("hi.gate", x: -0.4))
})

// In a block, as a converter; turned.
#test({
  block("vsc", (0, 0), width: 1.4, height: 1.6, label: [VSC])
  igbt("q", "vsc.center", size: 1.2)
  igbt("r", (2, 0), angle: 90deg, size: 0.8)
})
