// Mixer / multiplier — the control-block-diagram circle with an
// inscribed "×" (the diagonals span the full circle). Used for
// multiplication, modulation and mixing points in control schemes.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": circle-anchors

/// Mixer (circle with an inscribed ×).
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
#let mixer(name, ..args) = symbol(
  "mixer",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let (r, s) = (style.radius, style.stroke)
    cetz.draw.circle((0, 0), radius: r, stroke: s, fill: style.fill)
    let d = r / calc.sqrt(2)
    cetz.draw.line((-d, -d), (d, d), stroke: s)
    cetz.draw.line((-d, d), (d, -d), stroke: s)
    circle-anchors(r)
  },
)
