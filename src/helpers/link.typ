// Connections that find their own way: conductors (`link`) and control signals
// (`signal`).

#import "/src/deps.typ": cetz
#import "/src/helpers/flow-arrow.typ": flow-arrow, head-run
#import "/src/place.typ": extent, is-name
#import "/src/route.typ": route
#import "/src/symbols/grid/wire.typ": wire

/// Draw the route from `a` to `b` with `draw(..points, ..style)`.
#let _connect(what, draw, a, b, args, run: ctx => 0) = {
  let (from, to) = (args.from, args.to)
  let style = args.remove("style")
  cetz.draw.get-ctx(ctx => {
    for (arg, x, tap) in (("from", a, from), ("to", b, to)) {
      assert(
        tap == auto
          or (
            is-name(x) and extent(ctx, x).bar
          ),
        message: what
          + "(): `"
          + arg
          + ":` is a fraction of a bus, but "
          + repr(x)
          + " is not a bus. For a point on another side, use port()",
      )
    }
    draw(..route(ctx, a, b, ..args, run: run(ctx)), ..style)
  })
}

/// Connect two elements with a conductor: buses, blocks, or any other symbol.
/// It leaves and arrives at a right angle, and taps buses inside the bar.
///
/// ```typst
/// link("b1", "b2")                                // route follows geometry
/// link("b1", "t1.in", from: 0.2, label: [cable])  // bus to an anchor
/// link("b1", "b2", from: 0.8, jog: 0.3)           // turn close to b1
/// link("conv", port("filter", "west", 25%))       // a chosen point on a side
/// ```
///
/// A name stands for the whole element, and the route picks the side. A
/// `port` fixes the side; any other coordinate is a point that can be reached
/// from everywhere. The route is the one with the fewest corners: straight if
/// the two face each other, one corner if possible, else two. With a choice it
/// leaves `a` horizontally. Two buses on one line are connected around them,
/// on the south or east side.
///
/// - a, b (str | coordinate): the ends, already drawn.
/// - from, to (float | auto): tap on `a` and `b`, as a fraction of that bus.
///   `auto` taps opposite the other end if possible, else the centre.
/// - side (str | auto): leave and arrive on this side, around both elements.
/// - clearance (float): how far such a detour stays clear of them.
/// - jog (float | auto): distance from `a` at which a route with two corners
///   turns; `auto` is halfway. Give neighbours different values.
/// - ..style: `kind`, `stroke`, `label` and `ticks`, as on `wire`.
/// -> content
#let link(
  a,
  b,
  from: auto,
  to: auto,
  side: auto,
  clearance: 0.5,
  jog: auto,
  ..style,
) = _connect("link", wire, a, b, (
  from: from,
  to: to,
  side: side,
  clearance: clearance,
  jog: jog,
  style: style,
))

/// A control signal or measurement from `a` to `b`: a dashed arrow that finds
/// its way like `link`, and keeps a straight run before the head.
///
/// ```typst
/// signal("pi", "conv", label: $u$)
/// signal(port("dq0", "west", 25%), "mix")
/// ```
///
/// - ..style: `label`, `stroke`, `dashed` and `scale`, as on `flow-arrow`.
/// -> content
#let signal(
  a,
  b,
  from: auto,
  to: auto,
  side: auto,
  clearance: 0.5,
  jog: auto,
  ..style,
) = _connect(
  "signal",
  flow-arrow.with(dashed: true),
  a,
  b,
  (
    from: from,
    to: to,
    side: side,
    clearance: clearance,
    jog: jog,
    style: style,
  ),
  run: ctx => head-run(ctx, style.named().at("scale", default: 1)),
)
