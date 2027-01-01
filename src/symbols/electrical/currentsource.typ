// Current source — circle with an internal arrow showing the
// reference direction (in → out). Two-node placement: the arrow
// always points along the local +x axis, which after the symbol()
// rotation lands along the in→out direction in world space.
//
// `kind: "ac"` overlays a small sine squiggle on top of the arrow,
// matching the IEC notation for an AC current source.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/utils.typ": solid-paint
#import "/src/shapes.typ": inline-leads, sine-points

/// Current source. Two-node: pass `in` and `out` and the arrow
/// inside the circle points along the in→out direction.
///
/// Anchors: `in`, `out`, `center`, `north`, `south`, `east`, `west`.
///
/// - name (str): CeTZ group name.
/// - radius (float): body-circle radius.
/// - kind (str): `"dc"` (default) or `"ac"`. AC adds a small sine
///   wave above the arrow.
/// - stroke / fill: standard style overrides.
/// - label: standard label dict.
/// -> content
#let currentsource(name, ..args) = symbol(
  "currentsource",
  name,
  ..args,
  label-dir: 90deg,
  draw: (ctx, positions, style) => {
    let (r, s) = (style.radius, style.stroke)
    let ac = style.kind == "ac"
    inline-leads(ctx, positions, r)
    cetz.draw.circle((0, 0), radius: r, stroke: s, fill: style.fill)
    // in→out arrow, shifted down to make room for the sine.
    let y = if ac { -r * 0.2 } else { 0 }
    cetz.draw.line(
      (-r * 0.5, y),
      (r * 0.5, y),
      stroke: s,
      mark: (end: ">", fill: solid-paint(s), scale: 0.7),
    )
    if ac {
      cetz.draw.line(
        ..sine-points(r * 0.9, r * 0.18, at: (0, r * 0.25), samples: 20),
        stroke: s,
      )
    }

    cetz.draw.anchor("north", (0, r + 0.05))
    cetz.draw.anchor("south", (0, -r - 0.05))
    cetz.draw.anchor("east", (r, 0))
    cetz.draw.anchor("west", (-r, 0))
    for a in ("center", "default") { cetz.draw.anchor(a, (0, 0)) }
  },
)
