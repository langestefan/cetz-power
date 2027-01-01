// Switch / disconnector — a two-terminal switching element drawn as
// a hinge-pin at each end with a movable bar between them. By default
// the bar is shown OPEN (tilted up from the left pin), which is the
// conventional SLD pose used to label a circuit element as a
// disconnector / switch in the diagram. Pass `closed: true` for the
// closed pose.
//
// Two-node placement only — the switch always spans between two
// connection points.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/utils.typ": solid-paint
#import "/src/shapes.typ": inline-leads

/// Switch / disconnector. Two-node: pass `in` and `out` and the
/// switch sits between them.
///
/// Anchors: `in`, `out` (the two endpoints), `center`, `north`,
/// `south`.
///
/// - name (str): CeTZ group name.
/// - pos-in, pos-out (coordinates): the two endpoints.
/// - closed (bool): `false` (default) shows the bar tilted up; `true`
///   shows it horizontal between the two pins.
/// - switch-length (float): length of the switch bar (and the gap it
///   spans on the wire).
/// - open-angle (angle): angle the bar tilts up from horizontal when
///   open. Default `30deg`.
/// - pivot-radius (float): radius of the small filled circles drawn
///   at each pin. Pass `0` to omit the pin dots and draw just the
///   bare blade.
/// - earthing (bool): `true` draws the IEC earth-electrode mark at
///   the `out` end — the earthing-switch symbol. Aim `out` at the
///   earthed side; nothing further connects there.
/// - earth-width (float): length of the longest earth-mark line.
/// - earth-gap (float): spacing between the three earth-mark lines.
/// - stroke: standard style override.
/// - label: standard label dict.
/// -> content
#let switch(name, ..args) = symbol(
  "switch",
  name,
  ..args,
  nodes: 2,
  label-dir: 90deg,
  draw: (ctx, positions, style) => {
    let (len, s, a) = (style.switch-length, style.stroke, style.open-angle)
    let (left, right) = ((-len / 2, 0), (len / 2, 0))
    inline-leads(ctx, positions, len / 2)
    if style.pivot-radius > 0 {
      for pin in (left, right) {
        cetz.draw.circle(
          pin,
          radius: style.pivot-radius,
          stroke: none,
          fill: solid-paint(s),
        )
      }
    }
    // The blade, hinged at the in side.
    cetz.draw.line(
      left,
      if style.closed {
        right
      } else {
        (-len / 2 + len * calc.cos(a), len * calc.sin(a))
      },
      stroke: s,
    )

    if style.earthing {
      // Earth electrode at `out`: three shrinking bars across the axis.
      let end = cetz.vector.dist(..positions) / 2
      for (i, f) in (1, 0.62, 0.28).enumerate() {
        let (x, h) = (end + i * style.earth-gap, style.earth-width * f / 2)
        cetz.draw.line((x, -h), (x, h), stroke: s)
      }
    }

    cetz.draw.anchor("center", (0, 0))
    // North clears the open blade.
    cetz.draw.anchor("north", (0, len * calc.sin(a) + 0.05))
    cetz.draw.anchor("south", (0, -0.1))
  },
)
