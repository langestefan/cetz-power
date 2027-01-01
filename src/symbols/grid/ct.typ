// Current transformer (CT) — instrument transformer for current
// measurement. IEC one-line convention: a circle sitting on the
// conductor, with the primary passing straight through. The secondary
// (to the meter or relay) taps one of the circle's compass anchors.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors, inline-leads

/// Current transformer. Two-node: pass `in` and `out` and the circle
/// sits at the midpoint with the conductor drawn straight through it.
/// One-node: pass a single position (plus optional `angle:`) to drop
/// the circle onto an existing run.
///
/// Wire the secondary from a compass anchor (they sit ON the circle),
/// perpendicular to the conductor — e.g. `wire("ct1.south", ...)` down
/// to the meter.
///
/// Anchors: `in`, `out` (the two endpoints), `center`, `north`,
/// `south`, `east`, `west` (on the circle).
///
/// - name (str): CeTZ group name.
/// - pos-in, pos-out (coordinates): the two endpoints (or one point).
/// - radius (float): circle radius.
/// - stroke / fill: standard style overrides.
/// - label: standard label dict.
/// -> content
#let ct(name, ..args) = symbol(
  "ct",
  name,
  ..args,
  label-dir: 90deg,
  draw: (ctx, positions, style) => {
    let r = style.radius
    // The primary runs straight through the circle.
    inline-leads(ctx, positions, 0)
    cetz.draw.circle((0, 0), radius: r, stroke: style.stroke, fill: style.fill)
    compass-anchors(r, r)
  },
)
