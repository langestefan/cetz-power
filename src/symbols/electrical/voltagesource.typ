// Voltage source — circuit-theory style. A circle drawn between the
// two connection points with an internal marking that picks the kind
// of source: DC (+/− symbols) or one of the AC waveform variants
// (sine, triangle, sawtooth, square).
//
// Two-node by default — pass `in` and `out` and the symbol centres
// itself between them, drawing leads from each endpoint to the body.
// One-node placement also works for a standalone source.
//
// (For the rotating-machine "V" / "G" / "M" / "A" notation see the
// `machine` symbol under generation/.)

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors, inline-leads, sine-points

/// Waveform polyline inside the circle: half-width `w`, amplitude `a`.
#let _wave(kind, w, a) = {
  if kind in ("sin", "ac") {
    sine-points(2 * w, a)
  } else if kind == "tri" {
    ((-w, 0), (-w / 2, a), (0, 0), (w / 2, -a), (w, 0))
  } else if kind == "saw" {
    ((-w, -a), (0, a), (0, -a), (w, a))
  } else if kind == "rect" {
    ((-w, -a), (-w, a), (0, a), (0, -a), (w, -a), (w, a))
  } else {
    assert(
      false,
      message: "voltagesource kind must be one of \"dc\", \"ac\", \"sin\", "
        + "\"tri\", \"saw\", \"rect\"; got "
        + repr(kind),
    )
  }
}

/// Voltage source. Two-node: pass `in` and `out` and the symbol sits
/// at the midpoint with the body oriented along the in→out direction.
/// One-node placement also works (no leads are drawn).
///
/// Anchors: `in`, `out` (the two endpoints when two-node placed),
/// `center`, `north`, `south`, `east`, `west`.
///
/// - name (str): CeTZ group name.
/// - radius (float): body-circle radius (style override).
/// - kind (str): one of `"dc"`, `"ac"` (= `"sin"`), `"sin"`, `"tri"`,
///   `"saw"`, `"rect"`. Default `"dc"` draws `+` and `−` markers; the
///   waveform variants draw the corresponding squiggle inside the
///   circle.
/// - stroke / fill: standard style overrides.
/// - label: standard label dict.
/// -> content
#let voltagesource(name, ..args) = symbol(
  "voltagesource",
  name,
  ..args,
  label-dir: 90deg,
  draw: (ctx, positions, style) => {
    let (r, s) = (style.radius, style.stroke)
    inline-leads(ctx, positions, r)
    cetz.draw.circle((0, 0), radius: r, stroke: s, fill: style.fill)
    if style.kind == "dc" {
      for (x, sign) in ((-0.45, "+"), (0.45, "−")) {
        cetz.draw.content((x * r, 0), text(size: r * 24pt, sign))
      }
    } else {
      cetz.draw.line(.._wave(style.kind, 0.65 * r, 0.4 * r), stroke: s)
    }
    compass-anchors(r, r)
  },
)
