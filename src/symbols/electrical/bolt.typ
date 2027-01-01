// Lightning bolt — a stylised zigzag drawn between two endpoints.
// Used in single-line diagrams to mark a phase-to-ground fault, a
// surge event, or any other "discharge" indicator. By default the
// bolt carries an arrowhead at the `out` end so it doubles as a
// fault-current direction indicator.
//
// Two-node only — pass `in` and `out` and the bolt zigzags between
// them; the symbol orients itself along the in→out line.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/utils.typ": or-auto, solid-paint

/// Lightning bolt symbol — zigzag between `in` and `out`.
///
/// Anchors: `in`, `out` (the two endpoints), `center` (midpoint on
/// the in→out line).
///
/// - name (str): CeTZ group name.
/// - pos-in, pos-out (coordinates): the two endpoints.
/// - segments (int): number of zigzag segments. `4` (default) gives
///   the classic lightning-bolt look (three intermediate kinks);
///   `2` collapses to a single Z; higher values give a noisier zig.
/// - amplitude (float): how far each kink deviates from the centerline.
/// - arrow (bool): whether to draw an arrowhead at the `out` end.
///   Default `true` — useful for indicating fault-current direction.
/// - arrow-color: fill colour for the arrowhead. Defaults to the stroke colour;
///   pass the same colour as `stroke` for a colour-matched arrow.
/// - stroke: stroke for the bolt path (style override).
/// - label: standard label dict.
/// -> content
#let bolt(name, ..args) = symbol(
  "bolt",
  name,
  ..args,
  nodes: 2,
  draw: (ctx, positions, style) => {
    let (n, span) = (style.segments, cetz.vector.dist(..positions))
    // The endpoints stay on the centreline, the kinks alternate around it.
    let pts = range(n + 1).map(i => {
      let y = if i in (0, n) { 0 } else if calc.odd(i) { 1 } else { -1 }
      (span * (i / n - 0.5), y * style.amplitude)
    })
    cetz.draw.line(
      ..pts,
      stroke: style.stroke,
      mark: if style.arrow {
        (end: ">", fill: or-auto(style.arrow-color, solid-paint(style.stroke)))
      },
    )
    cetz.draw.anchor("center", (0, 0))
  },
)
