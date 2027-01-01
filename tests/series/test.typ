#import "/tests/harness.typ": expect, test
#import "/src/lib.typ": *

// Equal spans, between coordinates and between anchors.
#test({
  series(
    (0, 0),
    (6, 0),
    switch.with("q"),
    transformer.with("t", radius: 0.25),
    breaker.with("cb"),
  )
  expect("q.out", (2, 0))
  expect("t.center", (3, 0))
  expect("cb.out", (6, 0))
})

// Weighted spans, a plain wire as a device, vertical run off a bus.
#test({
  bus("b", (0, 0), length: 2)
  series(
    "b.mid",
    shift("b.mid", y: -3),
    wire,
    transformer.with("t", radius: 0.25),
    fuse.with("f"),
    spans: (1, 3, 2),
  )
  expect("t.center", (0, -1.25))
  expect("f.in", (0, -2))
  load("l", "f.out")
})
