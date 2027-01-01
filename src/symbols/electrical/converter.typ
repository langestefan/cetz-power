// Power-electronic converter — the IEC box-with-diagonal symbol: a
// square split by a diagonal, with a waveform glyph in each triangle
// naming the port kind. `kind: "ac-dc"` (rectifier), `"dc-ac"`
// (inverter), `"ac-ac"` and `"dc-dc"` cover the four conversion modes;
// the first token is the `in`-side glyph (upper-left triangle), the
// second the `out`-side glyph (lower-right triangle).

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors, inline-leads, sine-points

/// The ≈ (ac) or ⎓ (dc) mark of one port, centred at `c` and turned by `turn`.
#let _port-glyph(port, c, size, stroke, turn) = cetz.draw.group({
  cetz.draw.set-origin(c)
  cetz.draw.rotate(turn)
  if port == "ac" {
    cetz.draw.line(
      ..sine-points(size * 0.38, size * 0.075, samples: 24),
      stroke: stroke,
    )
  } else {
    // Solid line over a three-dash line.
    let (w, y) = (size * 0.32, size * 0.05)
    cetz.draw.line((-w / 2, y), (w / 2, y), stroke: stroke)
    for i in (0, 2, 4) {
      let x = -w / 2 + i * w / 5
      cetz.draw.line((x, -y), (x + w / 5, -y), stroke: stroke)
    }
  }
})

/// Power-electronic converter (rectifier / inverter / AC or DC
/// coupler). Two-node: pass `in` and `out` and the body sits at the
/// midpoint with leads to the two endpoints, oriented along in→out.
/// One-node: pass a single position (plus optional `angle:`) to place
/// the box on its centre — wire it up via the compass anchors.
///
/// Anchors: `in`, `out` (the two endpoints), `center`, `north`,
/// `south`, `east`, `west` (edge midpoints of the box), and the corners.
///
/// - name (str): CeTZ group name.
/// - pos-in, pos-out (coordinates): the two endpoints (or one point).
/// - kind (str | array): `"<in>-<out>"` with each token `"ac"` or `"dc"` —
///   `"ac-dc"` (default), `"dc-ac"`, `"ac-ac"`, `"dc-dc"`. The first
///   token is drawn in the upper-left triangle (the `in` side). Or two
///   contents for another transformation: `([dq0], [abc])`.
/// - size (float): side length of the square box.
/// - width, height (float): for a box that is not square.
/// - stroke: box, diagonal and glyph stroke.
/// - fill: box fill (default `none`).
/// - label: standard label dict (default side `"south"`).
/// -> content
#let converter(name, ..args) = symbol(
  "converter",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let (sz, s) = (style.size, style.stroke)
    let hw = (if style.width == none { sz } else { style.width }) / 2
    let hh = (if style.height == none { sz } else { style.height }) / 2
    let sz = 2 * calc.min(hw, hh) // for the marks
    let ports = if type(style.kind) == str {
      style.kind.split("-")
    } else {
      style.kind
    }
    assert(
      type(ports) == array
        and ports.len() == 2
        and ports.all(p => p in ("ac", "dc") or type(p) == content),
      message: "converter kind must be \"<in>-<out>\" with tokens "
        + "\"ac\" or \"dc\" (e.g. \"ac-dc\"), or two contents such as "
        + "([dq0], [abc]), got "
        + repr(style.kind),
    )
    inline-leads(ctx, positions, hw)
    cetz.draw.rect((-hw, -hh), (hw, hh), stroke: s, fill: style.fill)
    cetz.draw.line((-hw, -hh), (hw, hh), stroke: s)
    // The marks stay upright when the symbol is turned.
    let mark(port, c) = if type(port) == content {
      cetz.draw.content(c, text(size: 8pt, port))
    } else {
      _port-glyph(port, c, sz, s, -ctx.rotation)
    }
    mark(ports.at(0), (-hw * 0.44, hh * 0.44))
    mark(ports.at(1), (hw * 0.44, -hh * 0.44))
    compass-anchors(hw, hh, corners: true)
  },
)
