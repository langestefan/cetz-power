// Two-node devices in series on one conductor.

/// Put devices in series between two points, sharing the distance.
///
/// Each device is a function that takes the two ends of its span. That is what
/// a two-node symbol becomes when its name and style are fixed with `.with`:
///
/// ```typst
/// series("hv.mid", "mv.mid",
///   switch.with("q1"),
///   transformer.with("t1", radius: 0.3),
///   breaker.with("cb1"),
/// )
/// ```
///
/// The devices keep their names, so `"t1.east"` and so on are available
/// afterwards. Use `wire` itself as a device for a plain stretch.
///
/// - a, b (coordinate): the ends of the run.
/// - ..devices (function): the devices from `a` to `b`.
/// - spans (array | auto): relative length of each span, e.g. `(1, 2, 1)`.
///   `auto` makes them equal.
/// -> content
#let series(a, b, ..devices, spans: auto) = {
  let devices = devices.pos()
  let spans = if spans == auto { devices.map(_ => 1) } else { spans }
  assert(
    spans.len() == devices.len(),
    message: "series(): "
      + str(devices.len())
      + " devices but "
      + str(spans.len())
      + " spans",
  )
  let at(k) = {
    if k == 0 {
      a
    } else if k == spans.len() {
      b
    } else {
      (a, spans.slice(0, k).sum() / spans.sum() * 100%, b)
    }
  }
  for (i, device) in devices.enumerate() { device(at(i), at(i + 1)) }
}
