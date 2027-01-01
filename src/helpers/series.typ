// Two-node devices in series on one conductor.

#import "/src/deps.typ": cetz
#import "/src/place.typ": is-name
#import "/src/route.typ": route
#import "/src/symbols/grid/wire.typ": wire

/// Put devices in series between two ends, sharing the distance.
///
/// Each device is a function that takes the two ends of its span. That is what
/// a two-node symbol becomes when its name and style are fixed with `.with`:
///
/// ```typst
/// series("hv", "mv",
///   switch.with("q1"),
///   transformer.with("t1", radius: 0.3),
///   breaker.with("cb1"),
/// )
/// ```
///
/// Given the name of an element, or a `port`, the run finds its way like
/// `link`. If it has corners, the devices go on its longest leg, or the one
/// you choose. Between two points it is straight.
///
/// The devices keep their names, so `"t1.east"` and so on are available
/// afterwards. Use `wire` itself as a device for a plain stretch.
///
/// - a, b (str | coordinate): the ends of the run.
/// - ..devices (function): the devices from `a` to `b`.
/// - spans (array | auto): relative length of each span, e.g. `(1, 2, 1)`.
///   `auto` makes them equal.
/// - leg (int | auto): the leg with the devices; 0 is the first, -1 the last.
/// - from, to, side, clearance, jog: steer the route, as on `link`.
/// -> content
#let series(a, b, ..args, spans: auto, leg: auto) = {
  let devices = args.pos()
  let spans = if spans == auto { devices.map(_ => 1) } else { spans }
  assert(
    spans.len() == devices.len(),
    message: "series(): "
      + str(devices.len())
      + " devices but "
      + str(spans.len())
      + " spans",
  )
  let routed = (a, b).any(x => is-name(x) or type(x) == dictionary)
  cetz.draw.get-ctx(ctx => {
    let pts = if routed {
      route(ctx, a, b, ..args.named())
    } else {
      cetz.coordinate.resolve(ctx, a, b).slice(1)
    }
    let legs = pts.windows(2)
    let lengths = legs.map(((p, q)) => cetz.vector.dist(p, q))
    let k = if leg == auto {
      lengths.position(l => l > calc.max(..lengths) - 1e-6)
    } else {
      calc.rem-euclid(leg, legs.len())
    }
    if k > 0 { wire(..pts.slice(0, k + 1)) }
    let at(n) = cetz.vector.lerp(
      ..legs.at(k),
      spans.slice(0, n).sum(default: 0) / spans.sum(),
    )
    for (i, device) in devices.enumerate() { device(at(i), at(i + 1)) }
    if k + 2 < pts.len() { wire(..pts.slice(k + 1)) }
  })
}
