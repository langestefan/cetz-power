// Circuit breaker — drawn as a small square (or rectangle) sitting
// inline on a wire, or, with `kind: "cross"`, as the compact "×" used
// in network-overview diagrams (the Dutch distribution-planning
// convention for a switchgear/breaker position). Pass `fill:` to
// colour-code by voltage level if you like.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors, inline-leads

/// Circuit breaker. Two-node: pass `in` and `out` and the body sits
/// at the midpoint with leads to the two endpoints. One-node: pass a
/// single position (plus optional `angle:`) to drop the body as a
/// marker directly onto an existing wire — handy for the `"cross"`
/// kind, which marks breaker positions on long feeder runs.
///
/// Anchors: `in`, `out` (the two endpoints), `center`, `north`,
/// `south`, `east`, `west` (the four sides of the body).
///
/// - name (str): CeTZ group name.
/// - pos-in, pos-out (coordinates): the two endpoints (or one point).
/// - size (float): side length of the square box / span of the cross.
/// - kind (str): `"square"` (default) — the conventional SLD box;
///   `"cross"` — an × on the wire (the line runs through it).
/// - body (content | none): content centred inside the square — the
///   conventional way to mark a recloser (`[R]`) or sectionalizer
///   (`[S]`). Stays upright under rotation; ignored for `"cross"`.
/// - body-size (length): font size for `body`. Default `7pt`.
/// - stroke: standard style override.
/// - fill: box fill (default `none`; ignored for `"cross"`).
/// - label: standard label dict.
/// -> content
#let breaker(name, ..args) = symbol(
  "breaker",
  name,
  ..args,
  label-dir: 90deg,
  draw: (ctx, positions, style) => {
    let (h, s) = (style.size / 2, style.stroke)
    if style.kind == "cross" {
      // The × sits on the conductor, which runs straight through.
      inline-leads(ctx, positions, 0)
      let d = h * 0.7071
      cetz.draw.line((-d, -d), (d, d), stroke: s)
      cetz.draw.line((-d, d), (d, -d), stroke: s)
    } else {
      inline-leads(ctx, positions, h)
      cetz.draw.rect((-h, -h), (h, h), stroke: s, fill: style.fill)
      if style.body != none {
        cetz.draw.content((0, 0), text(size: style.body-size, style.body))
      }
    }
    compass-anchors(h, h)
  },
)
