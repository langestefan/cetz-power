// Autotransformer — single-line IEC form: one circle (the common
// winding) with the through-conductor detouring around one side of it
// in an open loop (the series winding). Distinguishes an
// autotransformer from the two-circle two-winding symbol.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": inline-leads, oltc-arrow

/// Autotransformer. Place with two positions (in and out) or one
/// position plus `angle:`. The conductor runs in → loop → out; the
/// loop bulges toward local "north" and rejoins the axis on the
/// circle's out-side edge.
///
/// Anchors: `in`, `out` (the two endpoints), `center`, `north` (top
/// of the loop), `south`, `east`, `west`.
///
/// - name (str): CeTZ group name.
/// - radius (float): circle radius (the loop scales with it).
/// - oltc (bool): `true` draws the on-load tap-changer arrow through
///   the body (autotransformers usually carry one).
/// - oltc-stroke: stroke for the OLTC arrow.
/// - stroke / fill: standard style overrides.
/// - label: standard label dict.
/// -> content
#let autotransformer(name, ..args) = symbol(
  "autotransformer",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let (r, s) = (style.radius, style.stroke)
    // Loop proportions from the IEC glyph: the conductor leaves the axis
    // 1.4 r before the centre, bulges to 1.44 r and rejoins at the far edge.
    let start = 1.4 * r
    let bulge = 1.44 * r
    inline-leads(ctx, positions, start, after: r, stroke: s)
    cetz.draw.circle((0, 0), radius: r, stroke: s, fill: style.fill)
    cetz.draw.bezier(
      (-start, 0),
      (r, 0),
      (-start, bulge),
      (r, bulge),
      stroke: s,
    )
    if style.oltc { oltc-arrow(1.2 * r, 1.45 * r, style.oltc-stroke) }

    if positions.len() == 1 {
      cetz.draw.anchor("in", (-start, 0))
      cetz.draw.anchor("out", (r, 0))
    }
    cetz.draw.anchor("north", (0, 1.08 * r + 0.05))
    cetz.draw.anchor("south", (0, -r - 0.05))
    cetz.draw.anchor("east", (r, 0))
    cetz.draw.anchor("west", (-r, 0))
    for a in ("center", "default") { cetz.draw.anchor(a, (0, 0)) }
  },
)
