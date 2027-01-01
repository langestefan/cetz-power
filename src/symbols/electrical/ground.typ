// Ground — reference point. Drawn with a short lead going down from
// the connection point at `in`, then one of three terminal symbols:
//
//   * "earth"   (default) — three horizontal lines decreasing in width.
//                            Protective-earth / earth-electrode notation.
//   * "chassis"            — single horizontal bar with diagonal hatching.
//                            Chassis / frame ground.
//   * "signal"             — filled downward triangle. Common / signal
//                            ground used in low-voltage circuits.
//
// One-node symbol — the `in` anchor lands at the placement point and
// the rest of the symbol extends downward in the local frame.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/utils.typ": solid-paint
#import "/src/shapes.typ": compass-anchors

/// Ground reference. Default form is the IEC/IEEE earth-electrode
/// symbol (three horizontal lines decreasing in width).
///
/// Anchors: `in` (= `default`, = `north`) at the connection point;
/// `south` at the bottom of the symbol.
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): connection point — the `in` anchor lands here.
/// - kind (str): `"earth"` (default), `"chassis"`, or `"signal"`.
/// - lead (float): length of the lead from `in` down to the symbol.
/// - width (float): width of the widest horizontal line (or the bar).
/// - stroke / fill: standard style overrides.
/// - label: standard label dict.
/// - angle (angle): rotation around the connection point.
/// -> content
#let ground(name, ..args) = symbol(
  "ground",
  name,
  ..args,
  label-dir: -90deg,
  draw: (ctx, positions, style) => {
    let (w, s, y) = (style.width, style.stroke, -style.lead)
    // Glyph height below the lead, per kind.
    let heights = (earth: w * 0.36, chassis: w * 0.25, signal: w * 0.6)
    assert(
      style.kind in heights,
      message: "ground kind must be one of \"earth\", \"chassis\", "
        + "\"signal\"; got "
        + repr(style.kind),
    )
    let h = heights.at(style.kind)
    let bar(w, y) = cetz.draw.line((-w / 2, y), (w / 2, y), stroke: s)

    if style.lead > 0 { cetz.draw.line((0, 0), (0, y), stroke: s) }
    if style.kind == "earth" {
      // Three bars, each shorter than the one above.
      for (i, f) in (1, 0.66, 0.33).enumerate() { bar(w * f, y - i * h / 2) }
    } else if style.kind == "chassis" {
      bar(w, y)
      for x in (-0.35 * w, 0, 0.35 * w) {
        cetz.draw.line((x, y), (x - h * 0.6, y - h), stroke: s)
      }
    } else {
      cetz.draw.line(
        (-w / 2, y),
        (w / 2, y),
        (0, y - h),
        close: true,
        stroke: s,
        fill: solid-paint(s),
      )
    }

    for a in ("default", "in", "north") { cetz.draw.anchor(a, (0, 0)) }
    cetz.draw.anchor("south", (0, y - h))
    cetz.draw.anchor("center", (0, (y - h) / 2))
    cetz.draw.anchor("east", (w / 2, y))
    cetz.draw.anchor("west", (-w / 2, y))
  },
)
