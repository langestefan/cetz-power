// In-circle winding marks: the small delta / wye / zigzag glyphs drawn inside
// a transformer's circles to show its vector group.

#import "/src/deps.typ": cetz

/// One glyph centred at `c`, reaching `g` from its centre, turned by `rot`.
#let winding-mark(c, kind, g, stroke, rot) = {
  let pt(a, r) = (
    c.at(0) + r * calc.cos(a + rot),
    c.at(1) + r * calc.sin(a + rot),
  )
  let arms = (90deg, 210deg, 330deg)
  if kind == "delta" {
    cetz.draw.line(..arms.map(a => pt(a, g)), close: true, stroke: stroke)
  } else if kind == "wye" {
    for a in arms { cetz.draw.line(c, pt(a, g), stroke: stroke) }
  } else if kind == "zigzag" {
    for a in arms {
      cetz.draw.line(c, pt(a + 20deg, 0.52 * g), pt(a, g), stroke: stroke)
    }
  } else {
    assert(
      false,
      message: "unknown winding mark "
        + repr(kind)
        + " (expected \"delta\", \"wye\" or \"zigzag\")",
    )
  }
}

/// Centre-to-centre spacing of the winding circles. Marks need room: with the
/// tight default overlap a neighbouring circle would cut through them, so
/// `vector:` widens the spacing until they clear. A larger `distance` wins.
#let winding-spacing(style) = if style.vector == none {
  style.distance
} else {
  calc.max(style.distance, style.radius * (1 + 1.15 * style.vector-size))
}

/// Draw the `vector:` marks of a transformer, upright at any rotation.
///
/// - windings (array): `(centre, stroke, ..)` per circle, in `vector:` order.
#let vector-marks(ctx, style, windings) = if style.vector != none {
  assert(
    type(style.vector) == array and style.vector.len() == windings.len(),
    message: "vector: expects one entry per winding ("
      + str(windings.len())
      + "), got "
      + repr(style.vector),
  )
  for (kind, (c, stroke, ..)) in style.vector.zip(windings) {
    if kind != none {
      winding-mark(
        c,
        kind,
        style.radius * style.vector-size,
        if style.vector-stroke == auto { stroke } else { style.vector-stroke },
        -ctx.rotation,
      )
    }
  }
}
