// Shared by the vector-group windings (`delta`, `wye`, `zigzag`): three
// terminals at 120°, their labels, and the anchors.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors

// Local direction of each terminal. Clock 0: V on top.
#let _dirs = (u: 210deg, v: 90deg, w: 330deg)

/// The point at distance `r` from the centre in direction `a`.
#let polar(a, r) = (r * calc.cos(a), r * calc.sin(a))

/// Like `symbol()`, for a three-terminal winding.
///
/// - glyph (function): `(p, style) => …` draws the winding. `p` holds the
///   terminal points and directions: `(u: (at:, dir:), v: …, w: …)`.
/// - mids (function): `(p, style) => dict` of extra anchors by name.
#let winding-symbol(name, args, glyph: none, mids: none) = {
  let draw(ctx, positions, style) = {
    let r = style.size
    let p = (:)
    for (k, dir) in _dirs { p.insert(k, (at: polar(dir, r), dir: dir)) }

    if style.body {
      glyph(p, style)
      // Terminal labels, counter-rotated so they stay upright.
      for (k, txt) in _dirs.keys().zip(style.terminals) {
        let body = text(size: style.label-size, txt)
        cetz.draw.content(
          polar(p.at(k).dir, r + style.label-distance),
          if type(txt) == str { emph(body) } else { body },
          angle: -ctx.rotation,
        )
      }
    }

    for (k, txt) in _dirs.keys().zip(style.terminals) {
      cetz.draw.anchor(k, p.at(k).at)
      // A terminal also answers to its label text.
      if type(txt) == str and txt != k { cetz.draw.anchor(txt, p.at(k).at) }
    }
    for (k, at) in mids(p, style) { cetz.draw.anchor(k, at) }
    compass-anchors(r, r)
    cetz.draw.anchor("default", (0, 0))
  }

  symbol("winding", name, ..args.pos(), ..args.named(), draw: draw)
}
