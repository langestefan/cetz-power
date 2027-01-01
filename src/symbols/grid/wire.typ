// Wires: the conductors between symbols and buses.

#import "/src/deps.typ": cetz
#import "/src/helpers/phase-ticks.typ": phase-ticks
#import "/src/label.typ": put-segment-label, resolve-label
#import "/src/utils.typ": check-keys, resolve-style

/// Draw a conductor through two or more points.
///
/// Every point is a CeTZ coordinate: an anchor (`"b1.tap2"`), a tuple, a
/// coordinate function (`shift`, `cross`, `bus-at`, …), or `(rel: (dx, dy))`
/// for a step from the previous point.
///
/// ```typst
/// wire("b1.tap2", "t1.in")
/// wire("b1.mid", (rel: (0.5, 0)), (rel: (0, -1)), "l1.in")
/// wire("a.mid", "b.mid", label: [2.8 km], ticks: 3, kind: "cable")
/// ```
///
/// To connect two buses use `link()`, which taps and routes by itself.
///
/// - kind (str): `"line"`, or `"cable"` for the dashed cable style
///   (pattern: `cetz-power.wire.cable-dash`).
/// - stroke (stroke): folds over `cetz-power.wire.stroke`.
/// - label (content | dictionary): caption on the longest leg, on its
///   perpendicular side by default.
/// - ticks (int | dictionary): phase marks on the longest leg: a count, or
///   arguments for `phase-ticks()` such as `(count: 3, at: 30%)`.
/// -> content
#let wire(..args, kind: "line", stroke: auto, label: none, ticks: none) = {
  let pts = args.pos()
  check-keys("wire()", args.named(), ("kind", "stroke", "label", "ticks"))
  assert(
    pts.len() >= 2,
    message: "wire() needs at least two positions, got " + str(pts.len()),
  )
  assert(
    kind in ("line", "cable"),
    message: "wire kind must be \"line\" or \"cable\", got " + repr(kind),
  )
  cetz.draw.get-ctx(ctx => {
    let style = resolve-style(ctx, "wire", (stroke: stroke))
    if kind == "cable" { style.stroke.dash = style.cable-dash }
    cetz.draw.line(..pts, stroke: style.stroke)

    let l = resolve-label(label, style.label)
    if l == none and ticks == none { return }
    let (_, ..pts) = cetz.coordinate.resolve(ctx, ..pts)
    if l != none { put-segment-label(pts, l) }
    if ticks != none {
      let leg = pts
        .windows(2)
        .sorted(key: ((a, b)) => -cetz.vector.dist(a, b))
        .first()
      phase-ticks(..leg, ..if type(ticks) == int {
        (count: ticks)
      } else {
        ticks
      })
    }
  })
}

/// Draw a conductor with one right-angle corner.
///
/// With `stub:` it draws the join of design rule 4 instead: a stub out of
/// `a`, a diagonal, and an equal stub into `b`, so both ends still meet their
/// bars at 90°.
///
/// - a, b (coordinate): the ends.
/// - corner (str): direction in which the conductor leaves `a`: `"h"`
///   (horizontal) or `"v"` (vertical).
/// - stub (float): stub length; `0` draws the square corner.
/// - ..style: `kind`, `stroke`, `label`, `ticks`, as on `wire()`.
/// -> content
#let elbow(a, b, corner: "h", stub: 0, ..style) = {
  assert(corner in ("h", "v"), message: "corner must be \"h\" or \"v\"")
  if stub == 0 {
    return wire(a, (a, if corner == "h" { "-|" } else { "|-" }, b), b, ..style)
  }
  cetz.draw.get-ctx(ctx => {
    let (_, a, b) = cetz.coordinate.resolve(ctx, a, b)
    let axis = if corner == "h" { 0 } else { 1 }
    let d = if b.at(axis) >= a.at(axis) { stub } else { -stub }
    let step(p, d) = {
      p.at(axis) += d
      p
    }
    wire(a, step(a, d), step(b, -d), b, ..style)
  })
}
