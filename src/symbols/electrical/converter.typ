// Power-electronic converter — the IEC box-with-diagonal symbol: a
// square split by a diagonal, with a waveform glyph in each triangle
// naming the port kind. `kind: "ac-dc"` (rectifier), `"dc-ac"`
// (inverter), `"ac-ac"` and `"dc-dc"` cover the four conversion modes;
// the first token is the `in`-side glyph (upper-left triangle), the
// second the `out`-side glyph (lower-right triangle).

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors, inline-leads, sine-points

/// The ≈ (ac) or ⎓ (dc) mark of one port, centred at `c`.
#let _port-glyph(port, c, size, stroke) = {
  let (x, y) = c
  if port == "ac" {
    cetz.draw.line(
      ..sine-points(size * 0.38, size * 0.075, at: c, samples: 24),
      stroke: stroke,
    )
  } else {
    // Solid line over a three-dash line.
    let (w, gap) = (size * 0.32, size * 0.10)
    let dash(x0, len, y) = cetz.draw.line(
      (x0, y),
      (x0 + len, y),
      stroke: stroke,
    )
    dash(x - w / 2, w, y + gap / 2)
    for i in (0, 2, 4) { dash(x - w / 2 + i * w / 5, w / 5, y - gap / 2) }
  }
}

/// Power-electronic converter (rectifier / inverter / AC or DC
/// coupler). Two-node: pass `in` and `out` and the body sits at the
/// midpoint with leads to the two endpoints, oriented along in→out.
/// One-node: pass a single position (plus optional `angle:`) to place
/// the box on its centre — wire it up via the compass anchors.
///
/// Anchors: `in`, `out` (the two endpoints), `center`, `north`,
/// `south`, `east`, `west` (edge midpoints of the box).
///
/// - name (str): CeTZ group name.
/// - pos-in, pos-out (coordinates): the two endpoints (or one point).
/// - kind (str): `"<in>-<out>"` with each token `"ac"` or `"dc"` —
///   `"ac-dc"` (default), `"dc-ac"`, `"ac-ac"`, `"dc-dc"`. The first
///   token is drawn in the upper-left triangle (the `in` side).
/// - size (float): side length of the square box.
/// - stroke: box, diagonal and glyph stroke.
/// - fill: box fill (default `none`).
/// - label: standard label dict (default anchor `"south"`).
/// -> content
#let converter(name, ..args) = symbol(
  "converter",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let (sz, s) = (style.size, style.stroke)
    let h = sz / 2
    let ports = style.kind.split("-")
    assert(
      ports.len() == 2 and ports.all(p => p in ("ac", "dc")),
      message: "converter kind must be \"<in>-<out>\" with tokens "
        + "\"ac\" or \"dc\" (e.g. \"ac-dc\", \"dc-ac\"), got "
        + repr(style.kind),
    )
    inline-leads(ctx, positions, h)
    cetz.draw.rect((-h, -h), (h, h), stroke: s, fill: style.fill)
    cetz.draw.line((-h, -h), (h, h), stroke: s)
    _port-glyph(ports.at(0), (-sz * 0.22, sz * 0.22), sz, s)
    _port-glyph(ports.at(1), (sz * 0.22, -sz * 0.22), sz, s)
    compass-anchors(h, h)
  },
)
