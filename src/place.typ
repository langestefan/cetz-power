// Relative placement: points on the sides of drawn elements, and positions
// beside them.
//
// `port` and `right-of` … `below` return dictionaries. `diagram()` registers
// `resolve-place` with CeTZ, which turns them into points, so they work
// wherever a coordinate does. `symbol()` goes one step further: placed
// `right-of` something, it keeps the gap between the two EDGES.
//
// All sides here are directions on the page, also for rotated symbols.

#import "deps.typ": cetz

#let side-dirs = (
  east: (1, 0),
  north: (0, 1),
  west: (-1, 0),
  south: (0, -1),
)
#let opposite-side = (
  east: "west",
  north: "south",
  west: "east",
  south: "north",
)

#let _check-side(what, side) = assert(
  side in side-dirs,
  message: what
    + ": side must be \"north\", \"south\", \"east\" or \"west\", got "
    + repr(side),
)

/// Is `x` the name of an element, rather than a point?
#let is-name(x) = type(x) == str and "." not in x

/// A point on a side of a drawn element.
///
/// ```typst
/// signal(port("dq0", "west", 25%), "mix")
/// wire(port("cb", "west"), (rel: (-1, 0)))
/// ```
///
/// - name (str): the element.
/// - side (str): side of the element as it appears on the page.
/// - at (ratio | auto): position along that side, from the left or the top.
///   `auto` is where a conductor connects, usually the middle.
/// -> coordinate
#let port(name, side, ..at) = {
  _check-side("port()", side)
  assert(
    is-name(name),
    message: "port() takes the name of an element, got " + repr(name),
  )
  (port: name, side: side, at: at.pos().at(0, default: auto))
}

#let _beside(side) = (ref, ..gap, offset: 0) => (
  beside: ref,
  side: side,
  gap: gap.pos().at(0, default: 0.5),
  offset: offset,
)

/// The position to the right of `ref`, an element or a point, at distance
/// `gap` (default 0.5). A symbol placed there keeps `gap` between the edges,
/// and lines up so that a conductor between the two is straight.
///
/// ```typst
/// block("pi", (0, 0), body: [PI])
/// converter("conv", right-of("pi", 0.4))
/// ```
///
/// - offset (float): moves it along the side, to the right or up.
/// -> coordinate
#let right-of = _beside("east")
/// Like `right-of`, to the left. -> coordinate
#let left-of = _beside("west")
/// Like `right-of`, above. -> coordinate
#let above = _beside("north")
/// Like `right-of`, below. -> coordinate
#let below = _beside("south")

/// Is `c` a position beside something, from `right-of` and its siblings?
#let is-beside(c) = type(c) == dictionary and "beside" in c

/// Where a drawn element is on the page.
///
/// - points: its compass and connection anchors, as `(x, y)`;
/// - low, high: the corners of the box around them;
/// - bar: whether it is a bus;
/// - corners: whether its sides are straight, so that a conductor can meet
///   them anywhere.
/// -> dictionary
#let extent(ctx, name) = {
  assert(
    name in ctx.nodes,
    message: "no element named "
      + repr(name)
      + " is drawn yet. Draw it first, or check the name",
  )
  let names = (ctx.nodes.at(name).anchors)(())
  let at(a) = {
    cetz
      .coordinate
      .resolve(ctx, name + "." + a, update: false)
      .at(1)
      .slice(0, 2)
  }
  // Every CeTZ group has a `start` and an `end`; only a bus has taps.
  let bar = "tap1" in names
  let points = if bar {
    ("mid", "start", "end")
  } else {
    ("north", "south", "east", "west", "in", "out").filter(a => a in names)
  }.map(at)
  assert(
    points.len() > 0,
    message: "element " + repr(name) + " has no compass anchors",
  )
  let (xs, ys) = (points.map(p => p.at(0)), points.map(p => p.at(1)))
  let low = (calc.min(..xs), calc.min(..ys))
  let high = (calc.max(..xs), calc.max(..ys))
  let corner(p) = (0, 1).all(k => {
    calc.min(..(low, high).map(c => calc.abs(c.at(k) - p.at(k)))) < 1e-4
  })
  (
    points: points,
    low: low,
    high: high,
    bar: bar,
    corners: not bar and "north-east" in names and corner(at("north-east")),
  )
}

/// The point on `side` of an extent: at `at` along it, or where it connects.
#let side-point(e, side, at: auto) = {
  let (dx, dy) = side-dirs.at(side)
  let (k, l) = if dx != 0 { (0, 1) } else { (1, 0) } // across, along
  let edge = if dx + dy > 0 { e.high.at(k) } else { e.low.at(k) }
  let along = if at != auto {
    // From the left, or from the top.
    let t = float(at)
    if l == 1 { t = 1 - t }
    e.low.at(l) + t * (e.high.at(l) - e.low.at(l))
  } else {
    let mid = (e.low.at(l) + e.high.at(l)) / 2
    e
      .points
      .filter(p => calc.abs(p.at(k) - edge) < 1e-4)
      .map(p => p.at(l))
      .sorted(key: c => calc.abs(c - mid))
      .first()
  }
  if k == 0 { (edge, along) } else { (along, edge) }
}

/// Turn a `port` or `right-of` … dictionary into a point; anything else is
/// returned as it is.
#let resolve-place(ctx, c) = {
  if type(c) != dictionary { return c }
  if "port" in c {
    side-point(extent(ctx, c.port), c.side, at: c.at)
  } else if "beside" in c {
    let (x, y) = if is-name(c.beside) {
      side-point(extent(ctx, c.beside), c.side)
    } else {
      cetz.coordinate.resolve(ctx, c.beside, update: false).at(1).slice(0, 2)
    }
    let (dx, dy) = side-dirs.at(c.side)
    (
      x + dx * c.gap + calc.abs(dy) * c.offset,
      y + dy * c.gap + calc.abs(dx) * c.offset,
    )
  } else {
    c
  }
}
