// A bundle of parallel wires off a bus.

#import "/src/coords.typ": bus-at, bus-frac, bus-taps, shift
#import "/src/symbols/grid/wire.typ": wire

/// Draw `count` evenly spaced wires from a bus, to another bus or into open
/// space.
///
/// ```typst
/// multi-wire("b1", "b2", count: 6, inset: 0.25)
/// multi-wire("b2", (1.5, 0), count: 6, inset: 0.25)   // departing feeders
/// ```
///
/// - source (str): bus the wires leave.
/// - target (str | array): bus they end on, or the displacement `(dx, dy)` of
///   free stubs.
/// - inset (float | auto): distance of the outer wires from the ends of the
///   source bar. The wires then land exactly opposite on the target. `auto`
///   uses `from` and `to`.
/// - from, to (array): the band `(start, end)` the bundle covers on the
///   source and target bar as fractions, for bundles that fan out or skew.
/// - ..style: `kind`, `stroke`, `label`, `ticks`, as on `wire()`.
/// -> content
#let multi-wire(
  source,
  target,
  count: 3,
  inset: auto,
  from: (0, 1),
  to: (0, 1),
  ..style,
) = {
  assert(
    type(count) == int and count >= 1,
    message: "multi-wire count must be a positive integer, got " + repr(count),
  )
  assert(
    inset == auto or (from, to) == ((0, 1), (0, 1)),
    message: "multi-wire(): use either `inset:` or `from:`/`to:`",
  )
  let band(bus, (a, b)) = range(count).map(i => {
    bus-frac(bus, a + (b - a) * if count == 1 { 0.5 } else { i / (count - 1) })
  })
  let starts = if inset == auto {
    band(source, from)
  } else {
    bus-taps(source, count, inset: inset)
  }
  let ends = if type(target) != str {
    starts.map(p => shift(p, x: target.at(0), y: target.at(1)))
  } else if inset == auto {
    band(target, to)
  } else {
    starts.map(p => bus-at(target, p))
  }
  for (a, b) in starts.zip(ends) { wire(a, b, ..style) }
}
