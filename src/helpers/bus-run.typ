// A feeder drawn from a table: a spine with a real bus at every station,
// spaced in proportion to the cable lengths.

#import "/src/deps.typ": cetz
#import "/src/coords.typ": shift
#import "/src/layout.typ": compass-of-angle
#import "/src/helpers/note.typ": note
#import "/src/symbols/grid/bus.typ": bus
#import "/src/symbols/grid/wire.typ": wire
#import "/src/utils.typ": check-keys

/// Draw a feeder with a bus at every station.
///
/// Station `s` becomes the bus `<name>-<s>`, so branches and ties attach by
/// anchor (`"a-5.mid"`) instead of by coordinate.
///
/// ```typst
/// bus-run("a", "b2.mid", pitch: 0.05,
///   device: info => load(info.name, info.at), (
///   (name: "3"),
///   (name: "4", length: 20),
///   (name: "5", length: 30, device: info => pv-panel(info.name, info.at)),
/// ))
/// ```
///
/// - name (str): base name.
/// - start (coordinate): start of the spine.
/// - stations (array): a dictionary per station:
///   - `name` (str, required): bus name suffix, also the default caption;
///   - `length` (number): length of the segment into the station. Without it
///     the station sits `lead` further and the segment has no label;
///   - `device` (function | none): overrides the run's `device`;
///   - `label` (content | dictionary | none): segment label; by default the
///     length. A dictionary may hold only keys to change, e.g.
///     `(side: "south")`;
///   - `caption` (content | dictionary | none): text at the bus; by default
///     the station name.
/// - pitch (float): spine distance per unit of `length`.
/// - lead (float): distance to a station without `length`.
/// - bus-length (float): length of the bars.
/// - angle (angle): direction of the run.
/// - tail (float): spine past the last station.
/// - label (dictionary): label keys for all segment labels.
/// - caption (dictionary): label keys for all captions.
/// - format (function): turns a `length` into its label.
/// - device (function | none): draws what hangs at a station. Receives
///   `(name:, at:, angle:, station:)`: a unique name, the coordinate on the
///   spine, the run's direction and the station's dictionary.
/// -> content
#let bus-run(
  name,
  start,
  stations,
  pitch: 0.05,
  lead: 0.45,
  bus-length: 1,
  angle: 0deg,
  tail: 0,
  label: (:),
  caption: (:),
  format: l => [#l m],
  device: none,
) = {
  // The point `d` along the spine.
  let at(d) = shift(start, x: d * calc.cos(angle), y: d * calc.sin(angle))
  // "north" on a horizontal run.
  let up = compass-of-angle(angle + 90deg)
  let label = (side: up, distance: 0.05, size: 5.5pt) + label
  let caption = (side: label.side, distance: 0.08, size: 8pt) + caption
  // A station's own entry over the run's: `none` drops it, content replaces
  // the text, a dictionary overrides keys.
  let merge(base, own, content) = if own != none {
    (
      base
        + (content: content)
        + if type(own) == dictionary {
          own
        } else if own != auto {
          (content: own)
        }
    )
  }

  let d = 0
  let placed = ()
  for st in stations {
    check-keys("bus-run() station", st, (
      "name",
      "length",
      "device",
      "label",
      "caption",
    ))
    let prev = d
    let length = st.at("length", default: none)
    d += if length == none { lead } else { length * pitch }
    placed.push((prev: prev, d: d, length: length, st: st))
  }

  for (prev, d, length, st) in placed {
    let text = if length != none { format(length) }
    wire(at(prev), at(d), label: merge(
      label,
      st.at("label", default: auto),
      text,
    ))
  }
  if tail > 0 { wire(at(d), at(d + tail)) }

  // Devices before the bars, so that the bars cover the lead roots.
  for (d, st, ..) in placed {
    let draw = st.at("device", default: device)
    if draw != none {
      draw((
        name: name + "-" + st.name + "-dev",
        at: at(d),
        angle: angle,
        station: st,
      ))
    }
  }

  for (d, st, ..) in placed {
    let id = name + "-" + st.name
    bus(id, at(d), length: bus-length, angle: angle + 90deg)
    let cap = merge(caption, st.at("caption", default: auto), st.name)
    if cap != none {
      let (content, ..keys) = cap
      note(id + ".end", content, ..keys)
    }
  }
}
