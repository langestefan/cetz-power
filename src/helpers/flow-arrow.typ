// Annotation arrow: power or current direction, control signals, legends.

#import "/src/deps.typ": cetz
#import "/src/label.typ": put-segment-label, resolve-label
#import "/src/utils.typ": check-keys, resolve-style, solid-paint

/// The straight run an arrow needs after a corner, in canvas units: twice the
/// length of its head. Less, and the line seems to enter the head sideways.
#let head-run(ctx, scale) = {
  2 * scale * cetz.util.resolve-number(ctx, cetz.styles.default.mark.length)
}

/// Draw an arrow through two or more points, with the head at the last.
///
/// For annotations only: power-flow directions, dashed control signals, trip
/// commands. Conductors are `wire()`.
///
/// ```typst
/// flow-arrow((0, 0), (1, 0), label: [$P$])
/// flow-arrow("relay.south", "cb.north", dashed: true)
/// flow-arrow((0, 0), (2, 0), (2, -1), stroke: blue)   // routed
/// ```
///
/// After a corner, the last leg must be at least twice as long as the head.
///
/// - label (content | dictionary): caption on the longest leg.
/// - stroke (stroke): folds over the wire stroke. The head is always solid.
/// - dashed (bool): dashed line, the usual form of a signal.
/// - scale (float): size of the head.
/// -> content
#let flow-arrow(
  ..args,
  label: none,
  stroke: auto,
  dashed: false,
  scale: 1,
) = {
  let pts = args.pos()
  check-keys("flow-arrow()", args.named(), (
    "label",
    "stroke",
    "dashed",
    "scale",
  ))
  assert(
    pts.len() >= 2,
    message: "flow-arrow() needs at least two positions, got " + str(pts.len()),
  )
  cetz.draw.get-ctx(ctx => {
    let (_, ..at) = cetz.coordinate.resolve(ctx, ..pts)
    let (last, need) = (cetz.vector.dist(..at.slice(-2)), head-run(ctx, scale))
    assert(
      pts.len() == 2 or last > need - 1e-4,
      message: "flow-arrow(): the last corner is "
        + str(calc.round(last, digits: 2))
        + " from the arrow head, which needs "
        + str(calc.round(need, digits: 2))
        + ". Turn or branch off earlier, or move the elements apart",
    )
    let style = resolve-style(ctx, "wire", (stroke: stroke))
    let s = style.stroke
    // A head inheriting the dash pattern would come out broken.
    let head = s + (dash: none)
    if dashed { s.dash = "dashed" }
    cetz.draw.line(
      ..pts,
      stroke: s,
      mark: (end: ">", fill: solid-paint(s), stroke: head, scale: scale),
    )
    let l = resolve-label(label, style.label + (upright: false))
    if l != none {
      put-segment-label(at, l)
    }
  })
}
