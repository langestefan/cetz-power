// A distribution feeder sketch: a straight run with evenly spaced stations,
// a transformer and load under each.

#import "/src/deps.typ": cetz
#import "/src/coords.typ": shift
#import "/src/layout.typ": compass-of-angle
#import "/src/symbols/grid/wire.typ": wire
#import "/src/symbols/grid/transformer.typ": transformer
#import "/src/symbols/loads/load.typ": load as _load
#import "/src/utils.typ": check-keys, fold-stroke, or-auto, resolve-style
#import "note.typ": note

/// Draw a feeder: evenly spaced taps, each with an optional drop.
///
/// For a feeder with real buses spaced by cable length, use `bus-run()`.
///
/// ```typst
/// feeder("f", "ms.mid", (
///   (label: [Station 1], load: [400 kVA]),
///   (label: [Station 2], load: (content: [630 kVA], stroke: red)),
///   (label: [Station 3]),
/// ), currents: ([120 A], [80 A], [30 A], none))
/// ```
///
/// - name (str): base name. Station `i` (from 0) draws `<name>-<i>-t` and
///   `<name>-<i>-l`.
/// - start (coordinate): start of the run.
/// - stations (array): a dictionary per station:
///   - `label` (content): caption, opposite the drop;
///   - `load` (content | dictionary): draws the drop. Either the caption of
///     the load, or its style with the caption under `content`;
///   - `tx` (dictionary | bool): overrides the feeder's `tx`;
///   - `draw` (function): overrides the feeder's `drop-draw`.
/// - currents (array): label per segment, one more than there are stations;
///   `none` skips one.
/// - lead, spacing (float): distance to the first station, and between them.
/// - tail (float | auto): run past the last station; `auto` is `lead`.
/// - extend (float): length of the dashed continuation, `0` for none.
/// - angle (angle): direction of the run. Text stays upright.
/// - stroke (stroke): stroke of the run; folds over the wire stroke.
/// - extend-stroke (stroke): folds over the run's stroke, dashed.
/// - drop (float): length of a drop, up to the load.
/// - drop-angle (angle | auto): direction of the drops; `auto` is
///   perpendicular to the run.
/// - drop-draw (function | auto): draws a drop instead of the transformer and
///   load. Receives `(name:, at:, foot:, angle:, drop:, st:)`.
/// - up (bool): drops above the run.
/// - dot (float): radius of the tap dots, `0` for none.
/// - label-gap (float): distance from the run to the station captions.
/// - load-gap (float): distance from a load's tip to its caption.
/// - tx (dictionary | bool): transformer style; `false` for loads only.
/// - load (dictionary): load style.
/// -> content
#let feeder(
  name,
  start,
  stations,
  currents: (),
  lead: 1.7,
  spacing: 2.5,
  tail: auto,
  extend: 0.6,
  angle: 0deg,
  stroke: auto,
  extend-stroke: auto,
  drop: 0.95,
  drop-angle: auto,
  drop-draw: auto,
  up: false,
  dot: 0.06,
  label-gap: 0.5,
  load-gap: 0.35,
  tx: (:),
  load: (:),
) = cetz.draw.get-ctx(ctx => {
  let n = stations.len()
  let last = lead + calc.max(n - 1, 0) * spacing
  let total = last + or-auto(tail, lead)

  // Move `p` by `d` in the direction `a`.
  let go(p, a, d) = shift(p, x: d * calc.cos(a), y: d * calc.sin(a))
  let along(d) = go(start, angle, d)
  // Captions stay on the run's own far side, wherever the drops point.
  let far-side = if up { angle - 90deg } else { angle + 90deg }
  let drop-dir = or-auto(drop-angle, far-side + 180deg)

  let tx-style = (radius: 0.2, distance: 0.22)
  if type(tx) == dictionary { tx-style += tx }
  let load-style = (size: 0.26, lead: 0.12) + load

  let default-drop(info) = {
    let own = info.st.at("load", default: none)
    if own == none { return }
    if type(own) != dictionary { own = (content: own) }
    let (content, ..own) = own
    let own-tx = info.st.at("tx", default: tx)
    let style = load-style + own + (angle: info.angle + 90deg)
    let id = info.name + "-l"
    if own-tx == false {
      // No transformer: the load hangs straight off the tap.
      _load(id, info.at, ..style, lead: info.drop)
    } else {
      transformer(
        info.name + "-t",
        info.at,
        info.foot,
        ..tx-style,
        ..if type(own-tx) == dictionary { own-tx },
      )
      _load(id, info.foot, ..style)
    }
    cetz.draw.content(
      go(id + ".south", info.angle, load-gap),
      align(center, content),
    )
  }

  // Drops first: the run then covers the roots of their leads.
  for (i, st) in stations.enumerate() {
    check-keys("feeder() station", st, ("label", "load", "tx", "draw"))
    let at = along(lead + i * spacing)
    let label = st.at("label", default: none)
    if label != none {
      cetz.draw.content(go(at, far-side, label-gap), align(center, label))
    }
    let draw = st.at("draw", default: or-auto(drop-draw, default-drop))
    draw((
      name: name + "-" + str(i),
      at: at,
      foot: go(at, drop-dir, drop),
      angle: drop-dir,
      drop: drop,
      st: st,
    ))
  }

  let s = resolve-style(ctx, "wire", (stroke: stroke)).stroke
  wire(start, along(total), stroke: s)
  if extend > 0 {
    wire(
      along(total),
      along(total + extend),
      stroke: fold-stroke(s + (dash: "dashed"), extend-stroke),
    )
  }
  if dot > 0 {
    for i in range(n) {
      cetz.draw.circle(along(lead + i * spacing), radius: dot, fill: black)
    }
  }

  for (i, c) in currents.enumerate() {
    if c == none { continue }
    let from = if i == 0 { 0 } else { lead + (i - 1) * spacing }
    let to = if i < n { lead + i * spacing } else { total }
    note(along((from + to) / 2), c, side: compass-of-angle(far-side))
  }
})
