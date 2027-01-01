#import "/tests/harness.typ": expect, test
#import "/src/lib.typ": *

// Plain numbers in, plain numbers out.
#assert.eq(shift((1, 2), x: 3), (4, 2))
#assert.eq(cross(1, 2), (1, 2))
#assert.eq(cross((1, 2), (3, 4)), (1, 4))
#assert.eq(mirror((1, 2), x: 3), (5, 2))
#assert.eq(mirror((1, 2), y: 0), (1, -2))
#assert.eq(spread((0, 1), 3, 2), ((0, 1), (2, 1), (4, 1)))

// Anchors in, coordinates out; nested calls work too.
#test({
  bus("h", (0, 0), (4, 0))
  bus("v", (6, -2), (6, 2))
  expect(shift("h.end", x: 1, y: -1), (5, -1))
  expect(cross("h.mid", "v.end"), (2, 2))
  expect(cross("h.mid", 1.5), (2, 1.5))
  expect(cross(3, "v.end"), (3, 2))
  expect(mirror("h.end", x: 5), (6, 0))
  expect(mirror(shift("h.end", y: 1), y: 0), (4, -1))
  expect(spread("h.start", 3, 0.5, angle: 90deg).last(), (0, 1))
  for (i, p) in spread("h.start", 5, 1).enumerate() { expect(p, (i, 0)) }
  wire("h.mid", cross("h.mid", "v.end"), "v.end")
})

// Points on a bus.
#test({
  bus("h", (0, 0), (4, 0))
  bus("v", (6, -2), (6, 2))
  expect(bus-frac("h", 0.25), (1, 0))
  expect(bus-at("h", (1.3, 2)), (1.3, 0))
  expect(bus-at("v", shift("h.end", y: 0.7)), (6, 0.7))
  for (i, p) in bus-taps("h", 3).enumerate() { expect(p, (i + 1, 0)) }
  let taps = bus-taps("h", 3, inset: 0.5)
  for (p, x) in taps.zip((0.5, 2, 3.5)) { expect(p, (x, 0)) }
  expect(bus-taps("h", 1, inset: 0.5).first(), (2, 0))
  for p in taps { wire(p, shift(p, y: -0.5)) }
})

// A slanted bar: `bus-at` projects at a right angle to it.
#test({
  bus("s", (0, 0), (2, 2))
  expect(bus-at("s", (2, 0)), (1, 1))
  wire((2, 0), bus-at("s", (2, 0)))
})
