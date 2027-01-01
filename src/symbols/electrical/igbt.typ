// IGBT with its anti-parallel diode, the usual mark for a voltage source
// converter when the topology is out of scope.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": solid-paint

/// IGBT: gate on the left, collector on top, emitter below.
///
/// Draw it in a `block` for a converter:
///
/// ```typst
/// block("vsc", (0, 0), width: 1.4, height: 1.6, label: [VSC])
/// igbt("q", "vsc.center")
/// ```
///
/// Anchors: `gate` (= `west`), `collector` (= `north`), `emitter`
/// (= `south`), `east`, `center`.
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): centre of the symbol.
/// - size (float): height from collector to emitter.
/// - diode (bool): draw the anti-parallel diode.
/// - stroke: line stroke.
/// - fill: fill of the diode.
/// - label: standard label dict.
/// - angle (angle): rotation.
/// -> content
#let igbt(name, ..args) = symbol(
  "igbt",
  name,
  ..args,
  nodes: 1,
  label-dir: 0deg,
  draw: (ctx, positions, style) => {
    let s = style.stroke
    let p(x, y) = (x * style.size, y * style.size)
    let line = cetz.draw.line.with(stroke: s)
    // Without the diode the conducting path sits on the axis.
    let x = if style.diode { 0.1 } else { 0.14 }
    let (gate, body) = (x - 0.34, x - 0.28)

    line(p(gate - 0.16, 0), p(gate, 0))
    for bar in (gate, body) { line(p(bar, -0.28), p(bar, 0.28)) }
    line(p(body, 0.14), p(x, 0.28), p(x, 0.5))
    line(p(body, -0.14), p(x, -0.28), p(x, -0.5))
    cetz.draw.mark(
      p(x, -0.28),
      p(2 * x - body, -0.42),
      symbol: ">",
      length: 0.15 * style.size,
      width: 0.13 * style.size,
      anchor: "tip",
      fill: solid-paint(s),
      stroke: 0pt + solid-paint(s),
    )
    let east = x
    if style.diode {
      let d = x + 0.18
      east = d + 0.12
      line(p(x, 0.4), p(d, 0.4), p(d, -0.4), p(x, -0.4))
      line(
        p(d - 0.1, -0.07),
        p(d + 0.1, -0.07),
        p(d, 0.1),
        close: true,
        fill: style.fill,
      )
      line(p(d - 0.1, 0.1), p(d + 0.1, 0.1))
    }
    for (names, at) in (
      (("gate", "west"), p(gate - 0.16, 0)),
      (("collector", "north"), p(x, 0.5)),
      (("emitter", "south"), p(x, -0.5)),
      (("east",), p(east, 0)),
      (("center", "default"), (0, 0)),
    ) {
      for a in names { cetz.draw.anchor(a, at) }
    }
  },
)
