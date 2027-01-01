// Busbar — the primary organising element of a single-line diagram.
//
// A bus is a thick line. It has a configurable `length` and `orientation`,
// and exposes connection anchors:
//
//   * `start`, `mid`, `end` — the three named positions along the bar.
//   * `tap1`, `tap2`, ..., `tapN` — N evenly-spaced taps (if `taps: N` given).
//   * `at-0.25`, `at-0.5`, ... — fractional taps you can request anywhere,
//     but these are computed by the user at call-site, not pre-named.
//
// Two ways to place a bus:
//
//   1. Give one coordinate → bus extends along its local x-axis.
//      Rotate with `angle: 90deg` for a vertical bus.
//
//      ```
//      bus("b1", (0, 0), length: 4, taps: 5)
//      ```
//
//   2. Give two coordinates → bus spans from `a` to `b`; length and
//      orientation are inferred.
//
//      ```
//      bus("b1", (0, 0), (4, 0), taps: 5)
//      ```

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/utils.typ": take

/// End points of a bar that spans the resolved points `pts` plus `over` at
/// both ends. It passes through their mean perpendicular offset.
#let _fit-ends(pts, over, angle) = {
  let spread(k) = {
    let v = pts.map(p => p.at(k))
    calc.max(..v) - calc.min(..v)
  }
  // Axis of the larger spread; a single point defaults to vertical (the
  // common "bar carrying stacked cables" case).
  let angle = if angle != auto {
    angle
  } else if spread(1) >= spread(0) {
    90deg
  } else {
    0deg
  }
  let u = (calc.cos(angle), calc.sin(angle), 0)
  let v = (-calc.sin(angle), calc.cos(angle), 0)
  let along = pts.map(p => cetz.vector.dot(p, u))
  let offset = pts.map(p => cetz.vector.dot(p, v)).sum() / pts.len()
  let over = if type(over) == dictionary {
    (over.ref - over.at("gap", default: 0)) / 2
  } else {
    over
  }

  let ends = (calc.min(..along) - over, calc.max(..along) + over)
  // start→end follows the order of the points, so `bus-frac` fractions keep
  // the orientation the caller wrote down.
  if along.last() < along.first() { ends = ends.rev() }
  ends.map(t => cetz.vector.add(
    cetz.vector.scale(u, t),
    cetz.vector.scale(v, offset),
  ))
}

/// Draw a busbar.
///
/// A third placement form sizes the bar from the connections it must
/// carry: `bus("b", fit: (c1, c2, ...), over: 0.2)` spans the given
/// coordinates plus a symmetric overshoot at both ends — the
/// clean-busbar look of design rules 2 and 14 without hand-deriving
/// the endpoints. The axis is inferred from the points' spread
/// (vertical when they spread more in y) or forced with `angle:`; the
/// bar passes through the points' mean perpendicular offset.
/// `over: (ref: h, gap: g)` computes the overshoot `h/2 − g/2` that
/// lines the bar's ends up with a reference bar of length `h` a gap
/// `g` away (rule 14). The fit coordinates must already be drawn if
/// they are anchors.
///
/// - name (str): CeTZ group name; used to address anchors (e.g. `"b1.mid"`).
/// - length (float): bar length in CeTZ units, used only when one position is given.
/// - taps (int): number of evenly-spaced tap anchors to create; default `1`.
///   With `taps: 1` a single `tap1` anchor coincides with `mid`.
/// - fit (array | none): coordinates the bar must span (alternative to
///   positions).
/// - over (float | dictionary): overshoot past the outermost fit
///   coordinates, or `(ref:, gap:)` for the rule-14 alignment form.
///   Default `0.2`.
/// - stroke: stroke override.
/// - label: content (or dict) placed at the `north` of the bar by default.
/// - angle: rotation of the bar (only when a single position is given;
///   with `fit:` it forces the bar's axis).
/// -> content
#let bus(name, ..args) = {
  let (own, named) = take(args.named(), (fit: none, over: 0.2, angle: 0deg))
  let (fit, over, angle) = own
  if fit != none {
    assert(
      args.pos() == (),
      message: "bus(): `fit:` replaces the positional coordinates",
    )
    assert(
      type(fit) == array and fit.len() >= 1,
      message: "bus() fit must be an array of coordinates",
    )
    return cetz.draw.get-ctx(ctx => {
      let (a, b) = _fit-ends(
        cetz.coordinate.resolve(ctx, ..fit).slice(1),
        over,
        if "angle" in args.named() { angle } else { auto },
      )
      bus(name, a, b, ..named)
    })
  }

  let draw(ctx, positions, style) = {
    let n = style.taps
    assert(
      type(n) == int and n >= 1,
      message: "bus taps must be a positive integer, got " + repr(n),
    )
    // Two positions span the bar; otherwise its length does.
    let half = if positions.len() == 2 and "length" not in named {
      cetz.vector.dist(..positions) / 2
    } else {
      style.length / 2
    }
    cetz.draw.line((-half, 0), (half, 0), stroke: style.stroke)

    cetz.draw.anchor("start", (-half, 0))
    cetz.draw.anchor("end", (half, 0))
    for a in ("mid", "default") { cetz.draw.anchor(a, (0, 0)) }
    for i in range(n) {
      let t = if n == 1 { 0.5 } else { i / (n - 1) }
      cetz.draw.anchor("tap" + str(i + 1), ((2 * t - 1) * half, 0))
    }
    // Label attachment points, just clear of the bar.
    cetz.draw.anchor("north", (0, 0.15))
    cetz.draw.anchor("south", (0, -0.15))
    cetz.draw.anchor("east", (half + 0.05, 0))
    cetz.draw.anchor("west", (-half - 0.05, 0))
  }

  symbol("bus", name, ..args.pos(), ..named, angle: angle, draw: draw)
}

/// Convenience: `bus-frac(name, fraction)` returns a coordinate a given
/// `fraction` (0..1) of the way from the bus's `start` to its `end`.
/// Because CeTZ evaluates anchor strings late, we build a lerp coordinate
/// rather than a named anchor.
///
/// The fraction is passed as a *ratio* (`fraction * 100%`): CeTZ's lerp
/// coordinate treats a plain float offset as an absolute distance along
/// the segment, but a ratio as a true percentage — so `bus-frac("b1", 0.5)`
/// lands at the midpoint regardless of the bus's length.
///
/// Usage:
///
///     #let p = bus-frac("b1", 0.25)
///     wire(p, (3, 1))
///
/// -> coordinate
#let bus-frac(bus-name, fraction) = {
  (bus-name + ".start", fraction * 100%, bus-name + ".end")
}
