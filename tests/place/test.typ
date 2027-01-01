#import "/tests/harness.typ": test
#import "/src/lib.typ": *

// Relative placement keeps the gap between edges, whatever the size.
#let expect(c, want) = cetz.draw.get-ctx(ctx => {
  let (_, got) = cetz.coordinate.resolve(ctx, c)
  assert(
    cetz.vector.dist(got, want + (0,)) < 1e-4,
    message: repr(c) + " is at " + repr(got) + ", expected " + repr(want),
  )
})

// Each side, for symbols of different sizes.
#test({
  block("a", (0, 0), width: 2, height: 1, body: [a])
  block("e", right-of("a", 0.5), width: 1, height: 2, body: [e])
  block("w", left-of("a"), width: 0.6, body: [w])
  converter("n", above("a", 0.3), size: 0.8)
  block("s", below("a", 0.4, offset: 0.7), width: 1, height: 0.5, body: [s])
  expect("e.center", (2, 0))
  expect("w.east", (-1.5, 0))
  expect("n.south", (0, 0.8))
  expect("s.center", (0.7, -1.15))
  for x in ("e", "w", "n") { link("a", x) }
})

// Beside a point; symbols that hang, or are turned.
#test({
  bus("b", (0, 0), length: 4)
  external-grid("g", above("b", 0))
  expect("g.in", (0, 0))
  let (l, r) = bus-taps("b", 2, inset: 0.5)
  load("l", below(l, 0))
  expect("l.in", (-1.5, 0))
  machine("m", below(r, 0.5), "M", radius: 0.3)
  expect("m.center", (1.5, -0.8))
  link("b", "m")
  // A vertical bus beside something, and something beside a vertical bus.
  bus("v", right-of("b", 1), length: 2, angle: 90deg)
  expect("v.mid", (3, 0))
  external-grid("h", right-of("v", 0), angle: -90deg)
  expect("h.in", (3, 0))
})

// Ports are in page directions, also on turned symbols.
#test({
  breaker("cb", (0, 2), (0, 0))
  expect(port("cb", "north"), (0, 2))
  expect(port("cb", "south"), (0, 0))
  expect("cb.north", (0.15, 1))
  expect(port("cb", "east"), (0.15, 1))
  block("box", (2, 1), width: 1, height: 2, body: [box])
  expect(port("box", "west", 25%), (1.5, 1.5))
  expect(port("box", "north", 10%), (1.6, 2))
  signal(port("box", "west"), "cb")
})

// Symbols between two elements span from side to side.
#test({
  block("a", (0, 0), width: 1, height: 1, body: [a])
  block("b", (0.2, -3), width: 1, height: 1, body: [b])
  transformer("t", "a", "b")
  expect("t.in", (0, -0.5))
  expect("t.out", (0, -2.5))
  inductor("l", right-of("a", 0.2), angle: -90deg)
  // Passives fill the distance, body in the middle.
  block("box", (3, -2), width: 1.4, height: 1)
  inductor("l2", port("box", "west"), port("box", "east"))
  expect("l2.center", (3, -2))
  expect("l2.in", (2.3, -2))
  expect("l2.out", (3.7, -2))
  battery("bat", (5, 0), (5, -2), label: [bat])
  converter("park", (3, 0), size: 0.9, kind: ([dq0], [abc]))
})

// An area around elements, behind them although it is drawn later.
#test({
  block("a", (0, 0), width: 1, height: 1, body: [a], fill: white)
  bus("b", (3, 0), length: 2, angle: 90deg)
  area("z", fit: ("a", "b"), pad: (x: 0.2, y: 0.5), fill: luma(230), label: [z])
  expect("z.north-west", (-0.7, 1.5))
  expect("z.south-east", (3.2, -1.5))
})
