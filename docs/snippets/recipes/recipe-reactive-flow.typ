#import "/src/lib.typ": *
#set page(margin: 8pt, width: auto, height: auto)
#set text(size: 7pt)

// Figuur 1.2: Direction of reactive power flow. An HV network (+ SG) feeds
// the T-D interface bus; three HV/MV transformers step down to the MV bus,
// three MV/LV transformers step down to the LV feeders, and DALI sensors
// meter the LV interface. Q1 (solid →) flows TSO→DSO, Q2 (dashed ⇠) DSO→TSO.
#diagram(length: 1cm, {
  let row = 1.7 // between the three parallel paths
  let bank = 1.4 // length of a transformer with its leads
  let (tso, dso) = (luma(236), rgb("#dce9f2"))

  cetz.draw.set-style(cetz-power: (
    bus: (length: 2 * row + 0.6),
    transformer: (radius: 0.23, distance: 0.28),
    load: (size: 0.3, lead: 0.22),
  ))

  // ── Main path: HV network, two buses, LV feeder ─────────────────
  external-grid("hv", (0, 0), angle: 90deg, size: 0.8, background: luma(190))
  bus("td", right-of("hv", 3.2), angle: 90deg)
  bus("mv", right-of("td", 3.2), angle: 90deg)
  note("hv.center", [HV Network], distance: 0.5)
  link("hv", "td")
  let sg = ("hv.in", 50%, "td.mid")
  voltagesource("sg", below(sg, 0.47), kind: "ac", radius: 0.28)
  note("sg.east", [SG], side: "east")
  wire(sg, "sg.north")

  // ── Transformer banks: one on each row, both in series ──────────
  for (i, tap) in bus-taps("td", 3, inset: 0.3).enumerate() {
    let id = str(i)
    let in-row = i == 1
    transformer("a" + id, tap, shift(tap, x: bank))
    wire("a" + id + ".out", bus-at("mv", tap))
    transformer(
      "b" + id,
      bus-at("mv", tap),
      shift(bus-at("mv", tap), x: bank),
    )
    for (bank, name) in (("a", [HV/MV]), ("b", [MV/LV])) {
      note(bank + id, name, distance: if in-row { 0.8 } else { 0.4 })
      // Reactive power: Q1 above and Q2 below the middle row.
      if in-row {
        let (west, east) = (-0.5, 0.5).map(x => shift(bank + id, x: x))
        flow-arrow(shift(west, y: 0.62), shift(east, y: 0.62))
        flow-arrow(shift(east, y: -0.62), shift(west, y: -0.62), dashed: true)
      }
    }
  }
  note(shift("a2", x: -1.3, y: -0.85), [T-D interface], side: "west")
  flow-arrow(shift("a2", x: -1.25, y: -0.85), "a2", stroke: 0.7pt)

  // ── LV feeder with metering and loads ───────────────────────────
  let end = shift("b1.out", x: 4.6)
  wire("b1.out", end, label: [400/230 V])
  dali(
    "dali",
    ("b1.out", 25%, end),
    width: 0.55,
    lead: 0.12,
    tail: 0.26,
    box-width: 0.95,
    box-height: 0.5,
    clamp-radius: 0.09,
    tx: (radius: 0.1, distance: 0.1),
  )
  for i in range(3) { load("l" + str(i), shift(end, x: -0.5 - 0.6 * i)) }

  // ── Legend ──────────────────────────────────────────────────────
  let key = shift("b0.out", x: 1.4)
  flow-arrow(key, shift(key, x: 0.8))
  note(shift(key, x: 0.8), [$Q_1$ TSO to DSO], side: "east")
  let key = shift(key, y: -0.42)
  flow-arrow(shift(key, x: 0.8), key, dashed: true)
  note(shift(key, x: 0.8), [$Q_2$ DSO to TSO], side: "east")

  // ── The two areas meet in the HV/MV transformers ────────────────
  let (top, bottom) = (shift("td.end", y: 0.9), shift("td.start", y: -0.5))
  area(
    "tso",
    fit: (shift("hv.north", x: -0.6), cross("a1", top), cross("a1", bottom)),
    pad: 0,
    stroke: none,
    fill: tso,
    label: (content: [TSO area], side: "north", size: 9pt),
  )
  area(
    "dso",
    fit: (cross("a1", top), cross(shift(end, x: 0.6), bottom)),
    pad: 0,
    stroke: none,
    fill: dso,
    label: (content: [DSO area], side: "north", size: 9pt),
  )
})
