// Coordinate functions: the small calculations every diagram needs, by name.
//
// Each returns an ordinary CeTZ coordinate (or an array of them), so the
// result works wherever a coordinate does, and the inputs may be anchors,
// tuples or the result of another of these functions. Anchors must belong to
// something already drawn. Given plain `(x, y)` numbers, they return plain
// numbers.

#import "deps.typ": cetz

#let _is-num(x) = type(x) in (int, float)
#let _is-xy(p) = type(p) == array and p.len() == 2 and p.all(_is-num)

/// `p` moved by `x` and `y`.
///
/// ```typst
/// wire("b1.mid", shift("b1.mid", y: -0.5))
/// ```
/// -> coordinate
#let shift(p, x: 0, y: 0) = if _is-xy(p) {
  (p.at(0) + x, p.at(1) + y)
} else {
  (rel: (x, y), to: p)
}

/// The point with the x of `x-of` and the y of `y-of`: where a vertical
/// through the first crosses a horizontal through the second. Either may be a
/// coordinate or a plain number.
///
/// ```typst
/// wire("t1.out", cross("t1.out", "b2.mid"), "b2.mid")  // a square corner
/// wire("b1.tap2", cross("b1.tap2", 4.2))               // straight to y = 4.2
/// ```
/// -> coordinate
#let cross(x-of, y-of) = {
  let (nx, ny) = (_is-num(x-of), _is-num(y-of))
  if nx and ny {
    (x-of, y-of)
  } else if nx {
    (p => (x-of, p.at(1)), y-of)
  } else if ny {
    (p => (p.at(0), y-of), x-of)
  } else if (
    _is-xy(x-of) and _is-xy(y-of)
  ) {
    (x-of.at(0), y-of.at(1))
  } else {
    (x-of, "|-", y-of)
  }
}

/// `n` points from `start`, `step` apart in the direction `angle`.
///
/// ```typst
/// for (i, p) in spread((0, 0), 4, 1.5).enumerate() {
///   bus("b" + str(i), p, length: 1, angle: 90deg)
/// }
/// ```
/// -> array
#let spread(start, n, step, angle: 0deg) = range(n).map(i => shift(
  start,
  x: i * step * calc.cos(angle),
  y: i * step * calc.sin(angle),
))

/// `p` mirrored in the vertical line at `x`, or the horizontal line at `y`.
/// Design rule 7: draw one half, mirror the other.
///
/// ```typst
/// for side in (p => p, mirror.with(x: 3)) {
///   wire(side((1, 0)), side((1, 2)))
/// }
/// ```
/// -> coordinate
#let mirror(p, x: none, y: none) = {
  assert(
    (x == none) != (y == none),
    message: "mirror(): give the axis as either `x:` or `y:`",
  )
  let flip(p) = if x != none {
    (2 * x - p.at(0), p.at(1))
  } else {
    (p.at(0), 2 * y - p.at(1))
  }
  if _is-xy(p) { flip(p) } else { (flip, p) }
}

/// The point at fraction `frac` of a bus, 0 at its start and 1 at its end.
/// -> coordinate
#let bus-frac(bus, frac) = (bus + ".start", frac * 100%, bus + ".end")

/// The point of a bus exactly opposite `near`, so that a straight conductor
/// between the two meets the bar at a right angle. Fails when `near` lies
/// beyond either end of the bar.
///
/// ```typst
/// wire("t1.out", bus-at("b2", "t1.out"))
/// ```
/// -> coordinate
#let bus-at(bus, near) = (
  (a, b, p) => {
    let axis = cetz.vector.sub(b, a)
    let t = (
      cetz.vector.dot(cetz.vector.sub(p, a), axis) / cetz.vector.dot(axis, axis)
    )
    assert(
      t > -1e-6 and t < 1 + 1e-6,
      message: "bus-at(): the point opposite "
        + repr(near)
        + " misses bus "
        + repr(bus)
        + " (at "
        + str(calc.round(t * 100))
        + "% of its length). Lengthen or move the bus, or route with link()",
    )
    cetz.vector.lerp(a, b, t)
  },
  bus + ".start",
  bus + ".end",
  near,
)

/// `n` evenly spaced points on a bus, clear of its ends (design rule 6).
///
/// - inset (float | auto): distance of the outer taps from the ends. `auto`
///   makes the end margins equal to the gaps between the taps.
///
/// ```typst
/// for (i, p) in bus-taps("b1", 3).enumerate() { load("l" + str(i), p) }
/// ```
/// -> array
#let bus-taps(bus, n, inset: auto) = range(n).map(i => {
  if inset == auto { return bus-frac(bus, (i + 1) / (n + 1)) }
  if n == 1 { return bus-frac(bus, 0.5) }
  (
    (a, b) => {
      let len = cetz.vector.dist(a, b)
      assert(
        2 * inset < len,
        message: "bus-taps(): inset "
          + str(inset)
          + " leaves no room on bus "
          + repr(bus),
      )
      cetz.vector.lerp(a, b, (inset + i / (n - 1) * (len - 2 * inset)) / len)
    },
    bus + ".start",
    bus + ".end",
  )
})
