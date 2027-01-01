// External grid (infinite bus) — single-terminal connection to "the grid".
//
// Drawn as a cross-hatched square — visual shorthand for "we don't
// model anything beyond this point — assume an infinite source".

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors

/// External grid / infinite-bus connection.
///
/// Drawn as a square with diagonal hatching inside. The two main
/// diagonals (corner-to-corner) are always drawn; `line-count`
/// controls how many additional chord pairs are added on top of
/// them, giving a denser cross-hatch:
///
/// - `line-count: 0` — bare square, no hatching at all.
/// - `line-count: 1` — just the two main diagonals (a bare X
///   inside the square).
/// - `line-count: 2` — default: 1 chord in each of 4 directions
///   added to the diagonals (the conventional "rotated inner square
///   surrounded by 4 triangles" hatching).
/// - `line-count: 3`, `4`, … — progressively denser hatching.
///
/// Pass it as a per-call override or globally via `set-style`.
///
/// The symbol is a square by default. Pass `width` and/or `height` to
/// draw it as a rectangle — the cross-hatching stretches to the new
/// aspect ratio. Either one defaults to `size` when omitted, so setting
/// just `width` gives a wide box of height `size`, and so on.
///
/// - name (str): CeTZ group name
/// - size (float): square side length (default for both width and height)
/// - width (float): box width; defaults to `size`
/// - height (float): box height; defaults to `size`
/// - lead (float): length of stub from origin to the bottom of the box
/// - line-count (int): hatching density. Default `2`.
/// - background (color | none): fill colour for the inside of the
///   square, drawn under the cross-hatching so the chord lines
///   remain visible on top. Default `none`. Read `background` as
///   "the colour behind the hatching" — it's the same shape as
///   `fill` but the name reads more naturally for that intent.
/// -> content
#let external-grid(name, ..args) = symbol(
  "external-grid",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let (n, s, lead) = (style.line-count, style.stroke, style.lead)
    assert(
      type(n) == int and n >= 0,
      message: "external-grid line-count must be an integer >= 0, got "
        + repr(n),
    )
    let w = if style.width == none { style.size } else { style.width }
    let h = if style.height == none { style.size } else { style.height }
    let (left, right, bottom, top) = (-w / 2, w / 2, lead, lead + h)

    if lead > 0 { cetz.draw.line((0, 0), (0, lead), stroke: s) }
    if style.background != none {
      cetz.draw.rect(
        (left, bottom),
        (right, top),
        fill: style.background,
        stroke: none,
      )
    }
    cetz.draw.rect((left, bottom), (right, top), stroke: s, fill: style.fill)

    // Hatching: evenly pitched ±45° lines clipped to the box, so they stay at
    // 45° whatever the aspect ratio. The pitch is (shorter side)/n: on a
    // square n = 1 is the bare X and n = 2 adds the inner diamond.
    if n >= 1 {
      let pitch = calc.min(w, h) / n
      let eps = 1e-9
      // Offsets across the diagonal span, without the two corner grazes.
      for i in range(1, int(calc.floor((w + h) / pitch + 1e-6))) {
        // "\" lines: x + y = c.
        let c = left + bottom + i * pitch
        let (a, b) = (calc.max(left, c - top), calc.min(right, c - bottom))
        if b - a > eps { cetz.draw.line((a, c - a), (b, c - b), stroke: s) }
        // "/" lines: y - x = g.
        let g = bottom - right + i * pitch
        let (a, b) = (calc.max(left, bottom - g), calc.min(right, top - g))
        if b - a > eps { cetz.draw.line((a, g + a), (b, g + b), stroke: s) }
      }
    }

    compass-anchors(w / 2, h / 2, at: (0, lead + h / 2))
    // The connection point is the symbol's south.
    for a in ("default", "in", "south") { cetz.draw.anchor(a, (0, 0)) }
  },
)
