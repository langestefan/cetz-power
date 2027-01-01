// Routes between two elements: which side to leave, which to enter, and the
// corners in between. Pure geometry on `extent`s; `link` and `signal` draw it.

#import "deps.typ": cetz
#import "place.typ": extent, is-name, side-dirs, side-point
#import "utils.typ": or-auto

#let _dot(a, b) = a.at(0) * b.at(0) + a.at(1) * b.at(1)
#let _move(p, u, d) = (p.at(0) + d * u.at(0), p.at(1) + d * u.at(1))

/// Describe one end: an element name, a `port`, or any other coordinate.
/// `tap` is the fraction at which a bus is tapped.
#let _end(ctx, x, tap) = {
  if is-name(x) {
    let e = extent(ctx, x)
    let flat = (0, 1).find(k => calc.abs(e.high.at(k) - e.low.at(k)) < 1e-6)
    if e.bar {
      assert(
        flat != none,
        message: "bus "
          + repr(x)
          + " is slanted: connect it to a point with bus-at() or bus-frac()",
      )
      if tap != auto {
        let (mid, start, end) = e.points
        e.tap = cetz.vector.lerp(start, end, tap)
      }
    }
    return e + (flat: flat)
  }
  let p = cetz.coordinate.resolve(ctx, x, update: false).at(1).slice(0, 2)
  let side = if type(x) == dictionary and "port" in x { x.side }
  (points: (p,), low: p, high: p, bar: false, corners: false, side: side)
}

/// Ways to connect to end `e` when the other end is `o`, as
/// `(point, outward direction, cost)`.
#let _options(e, o) = {
  let sides = if e.at("side", default: none) != none {
    (e.side,)
  } else if e.bar {
    if e.flat == 0 { ("east", "west") } else { ("north", "south") }
  } else {
    side-dirs.keys()
  }
  for side in sides {
    let u = side-dirs.at(side)
    let l = if u.at(0) != 0 { 1 } else { 0 } // axis along the side
    if "tap" in e {
      ((e.tap, u, 0),)
      continue
    }
    let (lo, hi) = (e.low.at(l), e.high.at(l))
    let at(c, cost) = {
      let p = side-point(e, side)
      p.at(l) = c
      ((p, u, cost),)
    }
    // Clear of the corners; a bus is not tapped near its tips.
    let margin = 0.1 * (hi - lo)
    if not e.bar { margin = calc.min(margin, 0.1) }
    let inside(c) = c > lo + margin and c < hi - margin
    let (olo, ohi) = (o.low.at(l), o.high.at(l))
    let target = o.at("tap", default: none)
    let target = if target != none { target.at(l) } else { (olo + ohi) / 2 }

    // A bus that does not reach the other end is tapped near the closer end.
    if e.bar and not o.bar and not inside(target) {
      at(
        if target < (lo + hi) / 2 {
          lo + 0.15 * (hi - lo)
        } else {
          hi - 0.15 * (hi - lo)
        },
        0,
      )
    }
    ((side-point(e, side), u, if e.bar { 0.1 } else { 0 }),)
    if e.bar or e.corners {
      if inside(target) { at(target, 2) }
      let (a, b) = (calc.max(lo, olo), calc.min(hi, ohi))
      if a < b and inside((a + b) / 2) { at((a + b) / 2, 3) }
    }
  }
}

/// Connect `p`, left in direction `u`, to `q`, whose outward direction is `v`.
/// After a corner, the last leg is at least `run` long if there is room.
#let _join(p, u, q, v, clearance, jog, run) = {
  let clearance = calc.max(clearance, run)
  let d = (q.at(0) - p.at(0), q.at(1) - p.at(1))
  let (ahead, back) = (_dot(d, u), -_dot(d, v))
  let facing = _dot(u, v)
  if facing < -0.5 and ahead > 1e-6 {
    let off = calc.abs(d.at(0) * u.at(1) - d.at(1) * u.at(0))
    if off < 1e-4 { return (p, q) }
    let jog = or-auto(jog, calc.max(ahead / 4, calc.min(
      ahead / 2,
      ahead - run,
    )))
    return (p, _move(p, u, jog), _move(q, v, ahead - jog), q)
  }
  if calc.abs(facing) < 0.5 {
    if ahead > 1e-6 and back > 1e-6 { return (p, _move(p, u, ahead), q) }
    let (a, b) = (_move(p, u, clearance), _move(q, v, clearance))
    let ab = (b.at(0) - a.at(0), b.at(1) - a.at(1))
    return (p, a, _move(a, v, _dot(ab, v)), b, q)
  }
  if facing > 0.5 {
    let out = calc.max(0, ahead) + clearance
    return (p, _move(p, u, out), _move(q, v, out - ahead), q)
  }
  // Back to back: out, across halfway, and in again.
  let (a, b) = (_move(p, u, clearance), _move(q, v, clearance))
  let ab = (b.at(0) - a.at(0), b.at(1) - a.at(1))
  let w = (-u.at(1), u.at(0))
  let half = _dot(ab, w) / 2
  (p, a, _move(a, w, half), _move(b, w, -half), b, q)
}

/// The simplest route from `a` to `b`: the fewest corners, tapping the middle
/// of a side if that is possible, and leaving `a` horizontally when there is
/// a choice.
///
/// - from, to (float | auto): tap of a bus, as a fraction.
/// - side (str | auto): leave and enter on this side, around both.
/// - run (float): length to keep between the last corner and `b`, for an
///   arrow head.
/// -> array of points
#let route(
  ctx,
  a,
  b,
  from: auto,
  to: auto,
  side: auto,
  clearance: 0.5,
  jog: auto,
  run: 0,
) = {
  let (ea, eb) = (_end(ctx, a, from), _end(ctx, b, to))
  let best = none
  for (p, u, cp) in _options(ea, eb) {
    for (q, v, cq) in _options(eb, ea) {
      if side != auto and (u != side-dirs.at(side) or v != u) { continue }
      let pts = _join(p, u, q, v, clearance, jog, run)
      if jog != auto and not (pts.len() == 4 and _dot(u, v) < 0) { continue }
      // Ties: leave horizontally; go around on the south or east side.
      let cost = 10 * pts.len() + cp + cq
      if u == v { cost += if u in ((0, -1), (1, 0)) { 4 } else { 4.5 } }
      if u.at(0) == 0 { cost += 1 }
      // No room for an arrow head: prefer another route with as many corners.
      if pts.len() > 2 and cetz.vector.dist(..pts.slice(-2)) < run - 1e-6 {
        cost += 8
      }
      if best == none or cost < best.cost { best = (cost: cost, pts: pts) }
    }
  }
  assert(
    best != none,
    message: "no route from "
      + repr(a)
      + " to "
      + repr(b)
      + " with this "
      + if jog != auto { "jog" } else { "side" },
  )
  best.pts
}

/// The two ends of a symbol placed between `a` and `b`. A name stands for the
/// side of that element facing the other, if that gives a straight line.
/// -> array of two points
#let straight-ends(ctx, a, b) = {
  if is-name(a) or is-name(b) {
    let bare(x) = not is-name(x) or x in ctx.nodes
    let slanted(x) = {
      if not is-name(x) { return false }
      let e = extent(ctx, x)
      e.bar and (0, 1).all(k => calc.abs(e.high.at(k) - e.low.at(k)) > 1e-6)
    }
    if bare(a) and bare(b) and not slanted(a) and not slanted(b) {
      let pts = route(ctx, a, b)
      if pts.len() == 2 { return pts.map(p => p + (0,)) }
    }
  }
  cetz.coordinate.resolve(ctx, a, b).slice(1)
}
