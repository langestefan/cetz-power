// Text beside a point or along a segment, for anything a symbol's or wire's
// own `label:` does not cover.

#import "/src/deps.typ": cetz
#import "/src/label.typ": put-label, put-segment-label, resolve-label
#import "/src/utils.typ": resolve-style

/// Put text beside a coordinate, or along the segment between two.
///
/// - `note(pos, body)` places it beside a point, north by default.
/// - `note(a, b, body)` captions the segment: halfway (or at `at:`), on its
///   perpendicular side, turned to read along a vertical segment.
///
/// Named arguments are the label keys (see the Labels page): `side`,
/// `distance`, `size`, `align`, `upright`, `at`.
///
/// ```typst
/// note("M1.west", [Motor], side: "west")
/// note("b1.mid", "b2.mid", [500 m])
/// note("a.in", "b.in", [cable], at: 30%)
/// ```
/// -> content
#let note(..args) = {
  let pos = args.pos()
  assert(
    pos.len() in (2, 3),
    message: "note() takes (pos, body) or (a, b, body), got "
      + str(pos.len())
      + " positional arguments",
  )
  let (..pts, body) = pos
  cetz.draw.get-ctx(ctx => {
    let l = resolve-label(
      args.named() + (content: body),
      resolve-style(ctx, "wire", (:)).label,
    )
    if l == none { return }
    if pts.len() == 2 {
      let (_, ..pts) = cetz.coordinate.resolve(ctx, ..pts)
      put-segment-label(pts, l)
    } else {
      // Nothing to read along: turn the text only when asked to.
      let l = l + (upright: l.upright == true)
      put-label(pts.first(), if l.side == auto { "north" } else { l.side }, l)
    }
  })
}
