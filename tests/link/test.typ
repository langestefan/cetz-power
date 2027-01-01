#import "/tests/harness.typ": test
#import "/src/lib.typ": *

// The routes themselves: taps, corners and the side taken.
#import "/src/helpers/link.typ": _bar, _bar-to-bar
#let route(a, b, from: auto, to: auto, side: auto, jog: auto) = {
  _bar-to-bar(_bar(..a), _bar(..b), from, to, side, 0.5, jog).map(p => (
    p.slice(0, 2).map(v => calc.round(v, digits: 6))
  ))
}
#let h(x0, x1, y) = ((x0, y, 0), (x1, y, 0))
#let v(x, y0, y1) = ((x, y0, 0), (x, y1, 0))
#let same(got, want) = assert.eq(got.map(p => p.map(float)), want.map(
  p => p.map(float),
))
// Facing: straight, with the tap on the long bar moved opposite the short one.
#same(route(h(0, 6, 1.5), h(0.8, 1.8, 0)), ((1.3, 1.5), (1.3, 0)))
// Perpendicular: one corner.
#same(route(h(0, 2, 0), v(4, -2, 0)), ((1, 0), (1, -1), (4, -1)))
// Offset: two corners, halfway or at `jog`.
#same(route(h(0, 2, 2), h(4, 6, 0)), ((1, 2), (1, 1), (5, 1), (5, 0)))
#same(
  route(h(0, 2, 2), h(4, 6, 0), from: 0.5, to: 0.25, jog: 0.4),
  ((1, 2), (1, 1.6), (4.5, 1.6), (4.5, 0)),
)
// On one line: around the chosen side.
#same(
  route(h(0, 2, 0), h(4, 6, 0), side: "north"),
  ((1, 0), (1, 0.5), (5, 0.5), (5, 0)),
)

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
