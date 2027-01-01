// Boundary box around part of a network: a station, a feeder, a plant.

#import "/src/deps.typ": cetz
#import "/src/label.typ": put-label, resolve-label
#import "/src/layout.typ": compass-opposites
#import "/src/place.typ": extent, is-name
#import "/src/utils.typ": resolve-style

/// The corners of the box around `items`, with room `pad`.
#let _around(ctx, items, pad) = {
  let boxes = items.map(x => if is-name(x) {
    extent(ctx, x)
  } else {
    let p = cetz.coordinate.resolve(ctx, x, update: false).at(1)
    (low: p, high: p)
  })
  let pad = cetz.util.as-padding-dict(pad)
  let low(k) = calc.min(..boxes.map(b => b.low.at(k)))
  let high(k) = calc.max(..boxes.map(b => b.high.at(k)))
  (
    (low(0) - pad.left, low(1) - pad.bottom),
    (high(0) + pad.right, high(1) + pad.top),
  )
}

/// Draw a boundary rectangle, between two opposite corners or around elements.
///
/// Leads may cross the border, symbols may not (design rule 11). Draw an area
/// with corners first, as it is a backdrop. One with `fit:` comes after the
/// elements it surrounds, and is placed behind them.
///
/// ```typst
/// area("st", (0, 0), (4, 3), label: [Substation])
/// area("pv", (0, 0), (6, 3), label: (content: [PV plant], side: "south"),
///      fill: luma(245), radius: 0.12)
/// area("bay", fit: ("cb1", "t1"), pad: 0.3, label: [Bay 1])
/// ```
///
/// - name (str): element name; `"<name>.west"` etc. are usable for routing.
/// - ..corners (coordinate): two opposite corners, unless `fit` is given.
/// - fit (array): names of elements, or points, to surround. Their labels are
///   not measured.
/// - pad (float | dictionary): room around them, with `fit`. A dictionary sets
///   `x`, `y`, `left`, `right`, `top`, `bottom`, or `rest`.
/// - label (content | dictionary): title. `side` is the edge or corner of the
///   box it sits at, by default `"north-west"`.
/// - inside (bool): title inside the border, or outside it.
/// - stroke (stroke): border; folds over a thin dashed line.
/// - fill (color | none): backdrop.
/// - radius (float): corner radius.
/// -> content
#let area(
  name,
  ..corners,
  fit: none,
  pad: 0.3,
  label: none,
  inside: true,
  stroke: auto,
  fill: none,
  radius: 0,
) = cetz.draw.get-ctx(ctx => {
  let style = resolve-style(ctx, "area", (stroke: stroke))
  assert(
    corners.named() == (:)
      and corners.pos().len() == if fit == none { 2 } else { 0 },
    message: "area() takes two corners, or `fit:` with the elements to surround",
  )
  let (a, b) = if fit == none {
    corners.pos()
  } else {
    _around(ctx, fit, pad)
  }
  cetz.draw.on-layer(
    if fit == none { 0 } else { -1 },
    cetz.draw.rect(
      a,
      b,
      name: name,
      stroke: style.stroke,
      fill: fill,
      radius: radius,
    ),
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
