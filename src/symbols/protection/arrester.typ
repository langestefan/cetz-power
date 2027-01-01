// Surge arrester — overvoltage protection. The IEC convention: a
// rectangle on the conductor with a filled arrow inside pointing
// toward the earthed side. Ubiquitous in substation one-lines, where
// it hangs as a shunt between a phase conductor and earth.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors, inline-leads, solid-paint

/// Surge arrester. Two-node: pass `in` (the protected conductor side)
/// and `out` (the earthed side); the body sits at the midpoint with
/// leads to the two endpoints, and the internal arrow points from
/// `in` toward `out`. Terminate `out` on a `ground()` for the usual
/// shunt form.
///
/// Anchors: `in`, `out` (the two endpoints), `center`, `north`,
/// `south`, `east`, `west` (box sides).
///
/// - name (str): CeTZ group name.
/// - pos-in, pos-out (coordinates): the two endpoints.
/// - length (float): length of the body along the lead axis.
/// - width (float): width of the body perpendicular to the leads.
/// - head-length (float): length of the arrowhead inside the body.
/// - head-width (float): width of the arrowhead.
/// - head-fill (color | auto): arrowhead fill; `auto` uses the stroke
///   paint (the conventional solid head).
/// - stroke: standard style override.
/// - fill: body fill (default `none`).
/// - label: standard label dict.
/// -> content
#let arrester(name, ..args) = symbol(
  "arrester",
  name,
  ..args,
  nodes: 2,
  label-dir: 90deg,
  draw: (ctx, positions, style) => {
    let (hl, hw, s) = (style.length / 2, style.width / 2, style.stroke)
    inline-leads(ctx, positions, hl)
    cetz.draw.rect((-hl, -hw), (hl, hw), stroke: s, fill: style.fill)

    // Filled arrow toward the earthed side; the small gap before the box
    // edge keeps the tip's miter inside.
    let tip = hl - 0.04
    let base = tip - style.head-length
    let hh = style.head-width / 2
    cetz.draw.line((-hl, 0), (base, 0), stroke: s)
    cetz.draw.line(
      (base, hh),
      (tip, 0),
      (base, -hh),
      close: true,
      stroke: s,
      fill: if style.head-fill == auto {
        solid-paint(s)
      } else {
        style.head-fill
      },
    )
    compass-anchors(hl, hw)
  },
)
