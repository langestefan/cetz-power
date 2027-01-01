// Annotation arrow: power or current direction, control signals, legends.

#import "/src/deps.typ": cetz
#import "/src/label.typ": put-segment-label, resolve-label
#import "/src/utils.typ": check-keys, resolve-style, solid-paint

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
      let (_, ..pts) = cetz.coordinate.resolve(ctx, ..pts)
      put-segment-label(pts, l)
    }
  })
}
