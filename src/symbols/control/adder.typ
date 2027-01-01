// Summing point — the control-block-diagram circle with an inscribed
// "+" (the cross spans the full circle, IEC/textbook form). Inputs sum
// into the output; mark an input's sign with a small +/− `note()`
// beside its arrow.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": circle-anchors

/// Summing point (circle with an inscribed plus).
///
/// Anchors: `center`, cardinal edges on the circle (`north`, `south`,
/// `east`, `west`) plus the 45° points (`north-east`, …) — all safe as
/// wire endpoints.
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): where to place the symbol.
/// - radius (float): circle radius.
/// - stroke: stroke override.
/// - fill: fill override (default none; set to `white` to mask a
///   conductor passing beneath).
/// - label: external label (standard label dict).
/// - angle (angle): rotation.
/// -> content
#let adder(name, ..args) = symbol(
  "adder",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let (r, s) = (style.radius, style.stroke)
    cetz.draw.circle((0, 0), radius: r, stroke: s, fill: style.fill)
    cetz.draw.line((-r, 0), (r, 0), stroke: s)
    cetz.draw.line((0, -r), (0, r), stroke: s)
    circle-anchors(r)
  },
)
