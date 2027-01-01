#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 8pt)

// The MV radial feeder of A.H. Javed, "Reactive Power Management and
// Flexibility Aggregation in Active Distribution Networks" (TU Eindhoven,
// 2026), Fig. 5.10. A main feeder with twelve nodes; six of them branch up to
// a second node, and a sub-feeder leaves v4.
//
// The nodes sit on an even pitch. Every node is a vertical bar: the feeder
// taps its centre, branches and loads its body (design rules 2, 6 and 8).
#diagram(length: 1cm, {
  let pitch = 1.0
  let (y-up, y-main, y-sub, y-low) = (1.95, 0, -1.95, -3.2)
  let turn = 0.5 // branches run this far before they turn

  cetz.draw.set-style(cetz-power: (
    bus: (length: 0.6, label: (size: 7pt, distance: 0.03)),
    load: (size: 0.17, lead: 0.18, elbow: 0.13),
  ))

  let node(n, pos) = bus("v" + n, pos, angle: 90deg, label: $v_#n$)
  let drop(n, at: 0.25) = load("l" + n, bus-frac("v" + n, at), on: "v" + n)
  // Out of the body of `from`, one turn, and into the centre of `to`.
  let branch(from, to, at: 0.75) = {
    let corner = shift(bus-frac(from, at), x: turn)
    wire(bus-frac(from, at), corner, cross(corner, to), to)
  }

  // ── Main feeder ─────────────────────────────────────────────────
  let main = (
    "1",
    "2",
    "4",
    "9",
    "11",
    "13",
    "14",
    "16",
    "17",
    "19",
    "20",
    "21",
  )
  let x(n) = main.position(m => m == n) * pitch
  external-grid("grid", (-1.5, -0.42), width: 1.35, height: 0.84, lead: 0)
  for n in main { node(n, (x(n), y-main)) }
  wire("grid.east", "v21")
  for n in main.slice(3) + ("2",) { drop(n) }

  // ── Upper nodes: (node, branches off) ───────────────────────────
  for (n, from) in (
    ("3", "2"),
    ("10", "9"),
    ("12", "11"),
    ("15", "14"),
    ("18", "17"),
    ("22", "20"),
  ) {
    node(n, (x(from) + pitch, y-up))
    branch("v" + from, "v" + n)
    drop(n)
  }

  // ── Sub-feeder off v4 ───────────────────────────────────────────
  for (i, n) in ("5", "6", "8").enumerate() {
    node(n, (x("4") + (i + 1) * pitch, y-sub))
  }
  node("7", (x("4") + 3 * pitch, y-low))
  branch("v4", "v8", at: 0.33)
  branch("v6", "v7", at: 0.33)
  for n in ("5", "8", "7") { drop(n) }
  // Loads that share a bar with a branch sit below it, so they don't cross.
  for n in ("4", "6") { drop(n, at: 0.17) }
})
