#import "/tests/harness.typ": test
#import "/src/lib.typ": *

// The routes themselves: taps, corners and the side taken.
#import "/src/route.typ": route
#let expect(a, b, ..args, want) = cetz.draw.get-ctx(ctx => {
  let round(p) = p.slice(0, 2).map(v => calc.round(float(v), digits: 4))
  let got = route(ctx, a, b, ..args).map(round)
  assert.eq(got, want.map(round), message: repr((a, b)) + ": " + repr(got))
})

// Buses.
#test({
  bus("long", (0, 1.5), (6, 1.5))
  bus("short", (0.8, 0), (1.8, 0))
  bus("v", (8, -2), (8, 0))
  bus("far", (9, -3), (11, -3))
  bus("next", (2.8, 0), (4.8, 0))
  // Facing: straight, with the tap on the long bar opposite the short one.
  expect("long", "short", ((1.3, 1.5), (1.3, 0)))
  // Perpendicular: one corner.
  expect("short", "v", ((1.3, 0), (1.3, -1), (8, -1)))
  // Offset: two corners, halfway or at `jog`.
  expect("short", "far", ((1.3, 0), (1.3, -1.5), (10, -1.5), (10, -3)))
  expect("short", "far", from: 0.5, to: 0.25, jog: 0.4, (
    (1.3, 0),
    (1.3, -0.4),
    (9.5, -0.4),
    (9.5, -3),
  ))
  // On one line: around the south, or the chosen side.
  expect("short", "next", ((1.3, 0), (1.3, -0.5), (3.8, -0.5), (3.8, 0)))
  expect("short", "next", side: "north", (
    (1.3, 0),
    (1.3, 0.5),
    (3.8, 0.5),
    (3.8, 0),
  ))
})

// Blocks and circles: sides, ports and points.
#test({
  block("a", (0, 0), width: 2, height: 1, body: [a])
  block("b", (3, 0.2), width: 1, height: 1, body: [b])
  block("c", (4, -2), width: 1, height: 1, body: [c])
  adder("sum", (0, -2.05), radius: 0.2)
  // Overlapping sides: straight, from the middle of `a`.
  expect("a", "b", ((1, 0), (2.5, 0)))
  // One corner, leaving horizontally.
  expect("a", "c", ((1, 0), (4, 0), (4, -1.5)))
  // A circle is only met at its own anchors.
  expect("sum", "a", ((0, -1.85), (0, -0.5)))
  expect("c", "sum", ((3.5, -2.05), (0.2, -2.05)))
  // A port fixes the side; 25% is from the top.
  expect(port("c", "west", 25%), "a", ((3.5, -1.75), (0, -1.75), (0, -0.5)))
  expect(port("c", "north"), "b", ((4, -1.5), (4, 0.2), (3.5, 0.2)))
  expect(port("a", "north"), port("b", "north"), (
    (0, 0.5),
    (0, 1.2),
    (3, 1.2),
    (3, 0.7),
  ))
  // A point is reached from anywhere.
  expect((6, 1), "b", ((6, 1), (3, 1), (3, 0.7)))
  // Turning away first, when a port looks the wrong way.
  expect(port("a", "west"), port("c", "north"), (
    (-1, 0),
    (-1.5, 0),
    (-1.5, -1),
    (4, -1),
    (4, -1.5),
  ))
  link("a", "b")
  link("a", "c", label: [link])
  signal("sum", "a", label: $x$)
  signal("c", "sum")
  signal(port("c", "west", 25%), "a")
})

// Collinear bars: U around them (below by default), label on the run.
#test({
  bus("a", (0, 0), length: 2, label: [A])
  bus("b", (4, 0), length: 2, label: [B])
  link("a", "b", label: [NA2XS2Y 3×240])
})

// Collinear bars, U flipped above.
#test({
  bus("a", (0, 0), length: 2)
  bus("b", (4, 0), length: 2)
  link("a", "b", side: "north", clearance: 0.4)
})

// Facing parallel bars: a single straight perpendicular conductor,
// landing opposite the `from:` tap.
#test({
  bus("a", (0, 0), length: 3)
  bus("b", (0.4, -2), length: 3)
  link("a", "b", from: 0.3, label: [500 m])
})

// Offset parallel bars: Z-route halfway between them.
#test({
  bus("a", (0, 0), length: 2)
  bus("b", (3.5, -2.5), length: 2)
  link("a", "b", label: [Z])
})

// Perpendicular bars: L with both joins perpendicular.
#test({
  bus("a", (0, 0), length: 2)
  bus("b", (4, -1), length: 2, angle: 90deg)
  link("a", "b", from: 0.7, to: 0.6, label: [L])
})

// Vertical collinear bars: the U defaults to the east side.
#test({
  bus("a", (0, 0), length: 1.6, angle: 90deg)
  bus("b", (0, 3), length: 1.6, angle: 90deg)
  link("a", "b", label: [tie])
})

// Cable kind and stroke pass through to the wire.
#test({
  bus("a", (0, 0), length: 2)
  bus("b", (4, 0), length: 2)
  link("a", "b", kind: "cable", stroke: 1pt + blue)
})

// A bus and a point: straight when opposite the bar, else an L, and a Z
// that arrives perpendicularly with `jog:`.
#test({
  bus("a", (0, 0), (3, 0))
  ground("g", (1, -1.5))
  link("a", "g.in")
  load("l", (4.5, -1))
  link("a", "l.in", label: [L])
  load("m", (-1.5, -1.6))
  link("m.in", "a", to: 0.1, jog: 0.4)
})

// `jog:` keeps neighbouring Z routes apart; ticks and kind pass through.
#test({
  bus("a", (0, 2), (2, 2))
  bus("b", (4, 0), (6, 0))
  link("a", "b", from: 0.2, to: 0.2, jog: 1.4, ticks: 3)
  link("a", "b", from: 0.8, to: 0.8, jog: 0.6, kind: "cable")
})

// A short bar facing the end of a long one: the tap on the long bar moves.
#test({
  bus("long", (0, 1.5), (6, 1.5))
  bus("short", (0.8, 0), (1.8, 0))
  link("long", "short")
})

// A signal keeps a straight run before its head, in both orientations. The
// assertion is on the last leg as `signal` draws it.
#let last-leg(a, b, ..args, want) = cetz.draw.get-ctx(ctx => {
  let pts = route(ctx, a, b, ..args, run: 0.4)
  let got = cetz.vector.dist(..pts.slice(-2).map(p => p.slice(0, 2)))
  assert(calc.abs(got - want) < 1e-4, message: repr((a, b)) + ": " + repr(pts))
})
#test({
  block("a", (0, 0), width: 1, height: 1, body: [a])
  // Horizontal heads: the line turns early to leave 0.4, not halfway.
  block("b", (1.6, 1.5), width: 1, height: 1, body: [b])
  last-leg(port("a", "east"), port("b", "west"), 0.4)
  signal(port("a", "east"), port("b", "west"))
  // Vertical heads.
  block("c", (-1.5, -1.6), width: 1, height: 1, body: [c])
  last-leg(port("a", "south"), port("c", "north"), 0.4)
  signal(port("a", "south"), port("c", "north"))
  // Leaving horizontally would turn 0.1 before the block: the other corner.
  block("d", (4, 0), width: 1, height: 1, body: [d])
  last-leg((2.6, 0.6), "d", 0.9)
  signal((2.6, 0.6), "d")
  last-leg((3, -0.6), "d", 0.5)
  signal((3, -0.6), "d")
  // A detour too: `clearance` is at least the run.
  last-leg("a", "d", side: "south", clearance: 0.1, 0.4)
  signal("a", "d", side: "south", clearance: 0.1)
})
