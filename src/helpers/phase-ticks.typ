// The slanted slashes across a conductor that state its number of phases.

#import "/src/deps.typ": cetz
#import "/src/utils.typ": resolve-style

/// Draw `count` tick marks across a conductor.
///
/// - `phase-ticks(a, b)` marks the conductor from `a` to `b`, halfway or at
///   `at:`, and takes its direction from the two points.
/// - `phase-ticks(pos, angle: 90deg)` marks a point on a conductor running in
///   the direction `angle`.
///
/// For a mark on a `wire()`, pass `ticks: 3` to the wire instead.
///
/// - at (ratio): position along `a`→`b`. Default `50%`.
/// - angle (angle): conductor direction in the one-point form.
/// - count (int): number of ticks.
/// - spacing (float): distance between ticks.
/// - length (float): length of a tick.
/// - slant (angle): angle between tick and conductor.
/// - stroke (stroke): folds over the wire stroke.
/// -> content
#let phase-ticks(
  ..pts,
  at: 50%,
  angle: 0deg,
  count: 3,
  spacing: 0.07,
  length: 0.21,
  slant: 55deg,
  stroke: 0.7pt,
) = {
  assert(
    pts.pos().len() in (1, 2) and pts.named() == (:),
    message: "phase-ticks() takes one position or the two ends of a conductor",
  )
  assert(
    type(count) == int and count >= 1,
    message: "phase-ticks count must be an integer >= 1, got " + repr(count),
  )
  cetz.draw.get-ctx(ctx => {
    let s = resolve-style(ctx, "wire", (stroke: stroke)).stroke
    let (_, ..pts) = cetz.coordinate.resolve(ctx, ..pts.pos())
    let (pos, angle) = if pts.len() == 1 {
      (pts.first(), angle)
    } else {
      (cetz.vector.lerp(..pts, float(at)), cetz.vector.angle2(..pts))
    }
    let (dx, dy) = (length / 2 * calc.cos(slant), length / 2 * calc.sin(slant))
    cetz.draw.group({
      cetz.draw.set-origin(pos)
      cetz.draw.rotate(angle)
      for i in range(count) {
        let x = (i - (count - 1) / 2) * spacing
        cetz.draw.line((x - dx, -dy), (x + dx, dy), stroke: s)
      }
    })
  })
}
