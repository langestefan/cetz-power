// The primitive behind every symbol.
//
// `symbol()` resolves the style, places and rotates a named CeTZ group,
// registers the `in`/`out` anchors, and draws the label. A symbol only
// supplies a `draw` closure for its own geometry and anchors.

#import "deps.typ": cetz
#import "label.typ": put-label, resolve-label
#import "layout.typ": compass-dirs, compass-of-angle, perp-of
#import "place.typ": extent, is-beside, opposite-side, side-point
#import "route.typ": straight-ends
#import "utils.typ": normalise-scale, resolve-style

/// Draw a symbol.
///
/// **Placement.** One position puts the symbol's origin there, turned by
/// `angle:`. Two positions centre it between them with local +x pointing from
/// the first (`in`) to the second (`out`). Between two elements given by name,
/// it spans from side to side. Placed `right-of(…)` and so on, the symbol keeps
/// that gap to its own edge.
///
/// **Drawing.** `draw` is called as `(ctx, positions, style) => …` inside the
/// placed group, so it draws in the local frame around (0, 0). `positions` are
/// the resolved coordinates (use their distance for the span of a two-node
/// symbol), `style` is the merged style dict of the family, and `ctx.rotation`
/// holds the symbol's rotation, for counter-rotating text.
///
/// **Anchors.** `in` and `out` always exist (both the origin for a one-node
/// symbol). Anything `draw` registers with `cetz.draw.anchor` is added.
///
/// - family (str): style family, i.e. the key under `cetz-power.*`.
/// - name (str): CeTZ group name, unique in the diagram.
/// - ..args: one or two positions, then style overrides by name.
/// - draw (function): draws the symbol, see above.
/// - nodes (int | array): how many positions the symbol accepts.
/// - label (content | str | dictionary | none): caption beside the symbol, see
///   `label.typ`. Drawn in the world frame, so it stays upright when rotated.
/// - label-dir (angle | none): the symbol's free side as a LOCAL direction,
///   used to place the label of a one-node symbol (e.g. `-90deg` for a load,
///   whose tip points down). Without it such labels go north.
/// - angle (angle): rotation, one-node placement only.
/// -> content
#let symbol(
  family,
  name,
  ..args,
  draw: none,
  nodes: (1, 2),
  label: none,
  label-dir: none,
  angle: 0deg,
) = {
  let positions = args.pos()
  let overrides = args.named()
  let nodes = if type(nodes) == int { (nodes,) } else { nodes }

  assert(
    type(name) == str and name != "",
    message: family + "(): the name must be a non-empty string",
  )
  assert(
    positions.len() in nodes,
    message: family
      + "() takes "
      + nodes.map(str).join(" or ")
      + " position(s), got "
      + str(positions.len()),
  )
  assert(
    type(angle) == std.angle,
    message: family + "(): angle must be an angle (e.g. 90deg)",
  )
  assert(
    positions.len() == 1 or angle == 0deg,
    message: family
      + "(): `angle:` needs a single position; two positions set the direction",
  )

  cetz.draw.get-ctx(ctx => {
    let style = resolve-style(ctx, family, overrides)
    let resolved = if positions.len() == 2 {
      straight-ends(ctx, ..positions)
    } else {
      cetz.coordinate.resolve(ctx, ..positions).slice(1)
    }

    let body(resolved) = cetz.draw.group(name: name, {
      let (a, b) = (resolved.first(), resolved.last())
      let (origin, rotation) = if resolved.len() == 1 {
        (a, angle)
      } else {
        (cetz.vector.lerp(a, b, 0.5), cetz.vector.angle2(a, b))
      }
      cetz.draw.anchor("in", a)
      cetz.draw.anchor("out", b)
      cetz.draw.set-origin(origin)
      cetz.draw.rotate(rotation)
      let (x, y) = normalise-scale(style.scale)
      cetz.draw.scale(x: x, y: y)
      cetz.draw.group(
        name: "shape",
        draw(ctx + (rotation: rotation), resolved, style),
      )
      cetz.draw.copy-anchors("shape")
    })

    if positions.len() == 1 and is-beside(positions.first()) {
      // Draw it once at the origin to see where its facing side ends up.
      let trial = cetz.process.many(ctx, body(((0, 0, 0),))).ctx
      let (x, y) = side-point(
        extent(trial, name),
        opposite-side.at(positions.first().side),
      )
      resolved = (cetz.vector.sub(resolved.first(), (x, y, 0)),)
    }
    body(resolved)
    let rotation = if resolved.len() == 1 {
      angle
    } else {
      cetz.vector.angle2(..resolved)
    }

    let l = resolve-label(label, style.label)
    if l != none {
      // `auto`: the side no conductor leaves from. Two-node symbols connect
      // along their axis, so that is the perpendicular.
      let side = if l.side != auto {
        l.side
      } else {
        compass-of-angle(
          if resolved.len() == 2 {
            perp-of(rotation)
          } else if (
            label-dir != none
          ) {
            label-dir + rotation
          } else {
            90deg
          },
          cardinal-only: true,
        )
      }
      // Sides are world directions; attach at the local anchor ending up there.
      let k = compass-dirs.position(d => d == side)
      let local = compass-of-angle(k * 45deg - rotation)
      put-label(name + ".shape." + local, side, l)
    }

    // Leave the pen at the last position, so `line((), (rel: …))` continues
    // from the symbol.
    cetz.draw.move-to(resolved.last())
  })
}
