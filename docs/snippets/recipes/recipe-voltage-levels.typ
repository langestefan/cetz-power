#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 7pt)

// Figure 2.2: Voltage levels (Phase to Phase, "Electrical power
// system essentials", chapter 2). The Dutch grid as a ladder of
// voltage-level boxes joined by transformers, all black except the
// 0,4 kV level in grey.
//
// The boxes sit on a grid: a level (row) and a column. The connections
// between them are a list of names.
#diagram({
  let pitch = 1.5 // between columns
  let size = 1.0 // of a box
  let lv = luma(140)
  let levels = (
    ehv: (0, [Extra High-voltage]),
    hv: (-2.6, [High-voltage]),
    iv: (-5.0, [Intermediate-voltage]),
    mv: (-8.2, [Medium-voltage]),
    lv: (-11, [Low-voltage]),
  )
  let y(level) = levels.at(level).first()

  cetz.draw.set-style(cetz-power: (
    wire: (stroke: 0.7pt),
    transformer: (radius: 0.2, distance: 0.2, stroke: 0.7pt),
    block: (width: size, height: size, stroke: 1.4pt, body-size: 7pt),
  ))

  let box(name, level, column, kv, ..style) = {
    block(name, (column * pitch, y(level)), body: [#kv kV], ..style)
  }
  // A transformer on the last leg of the way from a to b.
  let tx(a, b, ..style) = series(a, b, leg: -1, transformer.with(
    "t" + b,
    ..style,
  ))

  // ── Boxes ───────────────────────────────────────────────────────
  for (name, level, column, kv) in (
    ("380", "ehv", 2, 380),
    ("220", "ehv", 5.5, 220),
    ("110a", "hv", 0, 110),
    ("150", "hv", 2, 150),
    ("110b", "hv", 5.5, 110),
    ("50", "iv", 1, 50),
    ("25", "iv", 2, 25),
  ) { box(name, level, column, kv) }
  for (i, kv) in (10, 10, 10, 20, 10, 20, 10, 20).enumerate() {
    let (mv, low) = ("mv" + str(i), "lv" + str(i))
    box(mv, "mv", i, kv)
    box(low, "lv", i, [0,4], stroke: lv)
    tx(mv, low, secondary-stroke: lv)
  }

  // ── Transformers between the levels ─────────────────────────────
  for (a, b) in (
    ("380", "220"),
    ("380", "110a"),
    ("380", "150"),
    ("220", "110b"),
    ("220", "mv7"),
    ("150", "50"),
    ("150", "25"),
    ("150", "mv3"),
    ("150", "mv4"),
    ("110a", "mv0"),
    ("50", "mv1"),
    ("25", "mv2"),
  ) { tx(a, b) }
  for b in ("mv5", "mv6") {
    series(port("110b", "south"), b, transformer.with("t" + b), jog: 0.8)
  }

  // ── Level names, transmission and distribution ──────────────────
  let right = 8 * pitch
  for (at, name) in levels.values() {
    note((right - 0.6, at), name, side: "east")
  }
  let split = (y("iv") + y("mv")) / 2
  for (name, top, bottom) in (
    ([Transmission], size / 2, split + 0.1),
    ([Distribution], split - 0.1, y("lv") - size / 2),
  ) {
    let id = repr(name)
    block(
      id,
      (right + 3, (top + bottom) / 2),
      width: 2,
      height: 0.8,
      stroke: 0.7pt,
      body: name,
    )
    flow-arrow(port(id, "north"), cross(id, top), stroke: 1.6pt)
    flow-arrow(port(id, "south"), cross(id, bottom), stroke: 1.6pt)
  }
})
