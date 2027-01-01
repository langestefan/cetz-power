// Boundary box around part of a network: a station, a feeder, a plant.

#import "/src/deps.typ": cetz
#import "/src/label.typ": put-label, resolve-label
#import "/src/layout.typ": compass-opposites
#import "/src/utils.typ": resolve-style

/// Draw a boundary rectangle between two opposite corners.
///
/// Draw areas first: they are backdrops. Leads may cross the border, symbols
/// may not (design rule 11).
///
/// ```typst
/// area("st", (0, 0), (4, 3), label: [Substation])
/// area("pv", (0, 0), (6, 3), label: (content: [PV plant], side: "south"),
///      fill: luma(245), radius: 0.12)
/// ```
///
/// - name (str): element name; `"<name>.west"` etc. are usable for routing.
/// - a, b (coordinate): opposite corners.
/// - label (content | dictionary): title. `side` is the edge or corner of the
///   box it sits at, by default `"north-west"`.
/// - inside (bool): title inside the border, or outside it.
/// - stroke (stroke): border; folds over a thin dashed line.
/// - fill (color | none): backdrop.
/// - radius (float): corner radius.
/// -> content
#let area(
  name,
  a,
  b,
  label: none,
  inside: true,
  stroke: auto,
  fill: none,
  radius: 0,
) = cetz.draw.get-ctx(ctx => {
  let style = resolve-style(ctx, "area", (stroke: stroke))
  cetz.draw.rect(
    a,
    b,
    name: name,
    stroke: style.stroke,
    fill: fill,
    radius: radius,
  )
  let l = resolve-label(label, style.label)
  if l != none {
    // `put-label` grows the text away from its anchor toward `side`; inside
    // the box it has to grow the other way.
    let pos = name + "." + l.side
    put-label(
      pos,
      if inside { compass-opposites.at(l.side) } else { l.side },
      l,
    )
  }
})
