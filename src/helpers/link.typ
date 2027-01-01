// Bus connections with automatic taps and perpendicular routing, so that a
// conductor can never land on a bar's tip or meet it at an angle.

#import "/src/deps.typ": cetz
#import "/src/symbols/grid/wire.typ": wire
#import "/src/utils.typ": or-auto

#let (add, sub, scale, dot, lerp) = (
  cetz.vector.add,
  cetz.vector.sub,
  cetz.vector.scale,
  cetz.vector.dot,
  cetz.vector.lerp,
)

#let _compass = (
  north: (0, 1, 0),
  south: (0, -1, 0),
  east: (1, 0, 0),
  west: (-1, 0, 0),
)

/// A bar as its start point, length, unit vector and unit normal.
#let _bar(start, end) = {
  let v = sub(end, start)
  let u = cetz.vector.norm(v)
  (at: start, len: cetz.vector.len(v), u: u, n: (-u.at(1), u.at(0), 0))
}

/// The point at fraction `t` of a bar.
#let _tap(bar, t) = add(bar.at, scale(bar.u, t * bar.len))

/// Where `p` projects onto the bar, as a fraction of its length.
#let _opposite(bar, p) = dot(sub(p, bar.at), bar.u) / bar.len

/// Is a tap at fraction `t` comfortably inside the bar?
#let _interior(t) = t > 0.1 and t < 0.9

/// Unit normal of `bar` on the requested side; `auto` prefers south, then east.
#let _side-normal(bar, side) = {
  let flip(d) = {
    let along = dot(bar.n, d)
    assert(
      calc.abs(along) > 1e-6,
      message: "link(): side " + repr(side) + " is parallel to the bars",
    )
    if along > 0 { bar.n } else { scale(bar.n, -1) }
  }
  if side != auto {
    flip(_compass.at(side))
  } else if (
    calc.abs(bar.n.at(1)) > 1e-6
  ) {
    flip(_compass.south)
  } else {
    flip(_compass.east)
  }
}

/// Route between two bars.
#let _bar-to-bar(a, b, from, to, side, clearance, jog) = {
  let p = _tap(a, or-auto(from, 0.5))
  let q = _tap(b, or-auto(to, 0.5))

  let sin = a.u.at(0) * b.u.at(1) - a.u.at(1) * b.u.at(0)
  if calc.abs(sin) > 0.02 {
    // L: the corner is where the two perpendiculars meet.
    assert(
      jog == auto,
      message: "link(): `jog:` needs parallel bars or a point; the corner "
        + "between two perpendicular bars follows from `from:` and `to:`",
    )
    return (p, add(p, scale(a.n, dot(sub(q, p), b.u) / dot(a.n, b.u))), q)
  }

  let gap = dot(sub(b.at, p), a.n)
  if side != auto or calc.abs(gap) < 1e-6 {
    // U around both bars, `clearance` past the outer one.
    let n = _side-normal(a, side)
    let out = calc.max(0, dot(sub(q, p), n)) + clearance
    return (
      p,
      add(p, scale(n, out)),
      add(q, scale(n, out - dot(sub(q, p), n))),
      q,
    )
  }

  // Facing bars: straight across, moving whichever tap is free.
  let t = _opposite(b, p)
  if to == auto and _interior(t) { return (p, _tap(b, t)) }
  let t = _opposite(a, q)
  if from == auto and _interior(t) { return (_tap(a, t), q) }

  // Offset bars: Z.
  let d = if jog == auto { gap / 2 } else if gap < 0 { -jog } else { jog }
  (p, add(p, scale(a.n, d)), add(q, scale(a.n, d - gap)), q)
}

/// Route from a bar to a free point.
#let _bar-to-point(a, q, from, jog) = {
  let t = _opposite(a, q)
  if from == auto and _interior(t) { return (_tap(a, t), q) }
  // Out of range: leave near the closer end of the bar.
  let from = or-auto(from, if t < 0.5 { 0.15 } else { 0.85 })
  let p = _tap(a, from)
  let gap = dot(sub(q, p), a.n)
  if jog == auto { return (p, add(p, scale(a.n, gap)), q) }
  let d = if gap < 0 { -jog } else { jog }
  (p, add(p, scale(a.n, d)), add(q, scale(a.n, d - gap)), q)
}

/// Connect two buses, or a bus and a point, the way the design rules demand:
/// every conductor taps the bar's interior and leaves it perpendicularly.
///
/// ```typst
/// link("b1", "b2")                                // route follows geometry
/// link("b1", "t1.in", from: 0.2, label: [cable])  // bus to an anchor
/// link("b1", "b2", from: 0.8, jog: 0.3)           // turn close to b1
/// ```
///
/// A name without a dot (`"b1"`) is a bus; anything else is a point. At least
/// one end must be a bus. The route between two buses:
///
/// - facing each other: straight;
/// - perpendicular to each other: an L;
/// - parallel but offset: a Z, turning halfway or `jog` away from `a`;
/// - on one line, or whenever `side:` is given: a U around them on that side.
///
/// From a bus to a point: straight when the point is opposite the bar's
/// interior, otherwise an L, or a Z that also arrives perpendicularly with
/// `jog:`.
///
/// - a, b (str | coordinate): the ends. Buses must already be drawn.
/// - from, to (float | auto): tap on `a` and `b` as a fraction of the bar.
///   `auto` picks the point opposite the other end, or the centre.
/// - jog (float | auto): distance from the first bus at which a Z turns. Give
///   neighbouring links different values to keep their runs apart.
/// - side (str | auto): side of the U; by default south of horizontal and east
///   of vertical bars.
/// - clearance (float): distance of the U from the outer bar.
/// - ..style: `kind`, `stroke`, `label`, `ticks`, as on `wire()`.
/// -> content
#let link(
  a,
  b,
  from: auto,
  to: auto,
  jog: auto,
  side: auto,
  clearance: 0.5,
  ..style,
) = {
  let is-bus(x) = type(x) == str and "." not in x
  assert(
    is-bus(a) or is-bus(b),
    message: "link() needs a bus at one end at least; between two points use "
      + "wire() or elbow()",
  )
  let fail-tap(arg, x) = assert(
    false,
    message: "link(): `"
      + arg
      + ":` is a fraction of a bus, but "
      + repr(x)
      + " is a point",
  )
  if not is-bus(a) and from != auto { fail-tap("from", a) }
  if not is-bus(b) and to != auto { fail-tap("to", b) }

  cetz.draw.get-ctx(ctx => {
    let resolve(..c) = cetz.coordinate.resolve(ctx, ..c).slice(1)
    let end(x) = if is-bus(x) {
      _bar(..resolve(x + ".start", x + ".end"))
    } else {
      resolve(x).first()
    }
    let (ea, eb) = (end(a), end(b))
    wire(
      ..if is-bus(a) and is-bus(b) {
        _bar-to-bar(ea, eb, from, to, side, clearance, jog)
      } else if is-bus(a) {
        _bar-to-point(ea, eb, from, jog)
      } else {
        _bar-to-point(eb, ea, to, jog).rev()
      },
      ..style,
    )
  })
}
