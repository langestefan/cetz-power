#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 8pt)

// Phase to Phase, "Netten voor distributie van elektriciteit", figs.
// 2.26-2.28 — the three ways an LV service connection taps a street
// cable: (A.1a) a branch joint (aftakmof) on an LS-hoofdkabel, (A.1b)
// the auxiliary cores (hulpaders) of an LS-combikabel, and (A.1c) an
// OV public-lighting cable with a branch drop and a loop-through
// (rijgsysteem). Each variant shows its cable cross-section on the
// right. Squares are `breaker` boxes (switchgear, transfer points);
// dots are closed `junction`s (joints, service boxes).
//
// The variants share four functions: a station, a drop, a cable section
// and a caption. Only the three stations have a position.
#diagram(length: 1cm, {
  let (cred, cyel) = (rgb("#e2001a"), rgb("#ffde00")) // the book's palette
  let (cblu, cbrn) = (rgb("#29abe2"), rgb("#a97c50"))
  let neutral = tiling(size: (6pt, 6pt))[
    #place(rect(width: 6pt, height: 6pt, fill: cyel))
    #for (a, b) in ((0pt, 6pt), (-3pt, 3pt), (3pt, 9pt)) {
      place(line(start: (a, b), end: (b, a), stroke: 2.4pt + cblu))
    }
  ]
  let dashed = (dash: "dashed", thickness: 0.8pt)

  cetz.draw.set-style(cetz-power: (
    breaker: (size: 0.2, fill: white),
    junction: (radius: 0.13),
    transformer: (radius: 0.3, distance: 0.36),
    wire: (label: (size: 7pt, distance: 0.08)),
    note: (label: (size: 7pt)),
  ))

  // ── Shared parts ────────────────────────────────────────────────
  // MS bus with two cables, transformer between breakers, LS bus.
  let station(id, y) = {
    let vbus = bus.with(length: 1.1, angle: 90deg)
    vbus("ms" + id, (0, y), label: [MS])
    vbus("ls" + id, right-of("ms" + id, 2.5), label: [LS])
    for at in (0.25, 0.75) {
      let tap = bus-frac("ms" + id, at)
      wire(tap, shift(tap, x: -0.5))
    }
    series(
      "ms" + id,
      "ls" + id,
      breaker.with("q1" + id),
      transformer.with("t" + id),
      breaker.with("q2" + id),
      spans: (1, 1.6, 1),
    )
    note("ms" + id + ".start", emph[A.1#id], size: 10pt, side: "south-east")
  }
  // Names below each other to the right of a joint, from row `first` on.
  // Red ones are part of the connection.
  let row = 0.28
  let names(joint, first: 0, ..rows) = {
    for (i, name) in rows.pos().enumerate(start: first) {
      let red = name in ([Knip], [Verbinding], [Overdrachtspunt])
      note(
        shift(joint, x: 0.1, y: -row * (i + 0.95)),
        text(fill: if red { cred } else { black }, name),
        side: "east",
      )
    }
  }
  // A service drop of a number of rows: joint, transfer point on the row
  // before the last, service box below the last.
  let drop(id, joint, rows: 5) = {
    let box = shift(joint, y: -row * (rows + 0.9))
    wire(joint, box)
    breaker("op" + id, shift(joint, y: -row * (rows - 1.05)))
    junction("mof" + id, joint)
    junction("kast" + id, box)
  }
  // Cross-section at the end of the cable: four cores, each with a colour
  // and a name, and four auxiliary cores between them.
  let section(id, cores, aux: ()) = {
    let centre = shift("ls" + id + ".mid", x: 6.7)
    cetz.draw.circle(centre, radius: 1.12, stroke: 1.1pt, fill: white)
    for (i, (fill, ..name)) in cores.enumerate() {
      let (x, y) = ((-1, 1), (1, 1), (-1, -1), (1, -1)).at(i)
      let at = shift(centre, x: 0.44 * x, y: 0.42 * y)
      cetz.draw.circle(at, radius: 0.34, stroke: 0.9pt, fill: fill)
      for (body, paint) in name {
        cetz.draw.content(at, text(7pt, paint, emph(body)))
      }
    }
    for (i, fill) in aux.enumerate() {
      let at = (rel: (i * 90deg, 0.87), to: centre)
      cetz.draw.circle(at, radius: 0.11, stroke: 0.7pt, fill: fill)
    }
  }
  let caption(id, body, y: -2.35) = note(
    shift("ls" + id + ".mid", x: 2.25, y: y),
    strong(body),
    size: 8pt,
    distance: 0,
  )
  let phases = (
    (cred, ([fase], white)),
    (cyel, ([fase], black)),
    (neutral, ([nul], blue.darken(35%))),
    (cblu, ([fase], white)),
  )
  // A point `x` along the cable that leaves the LS bus at height `y`.
  let along(id, x, y: 0) = shift("ls" + id + ".mid", x: x, y: y)
  let (switch-at, end-at) = (0.4, 6)

  // ── A.1a — branch joint on an LS-hoofdkabel (fig. 2.26) ─────────
  station("a", 0)
  wire(along("a", 0), along("a", end-at))
  breaker("qa", along("a", switch-at))
  drop("a", along("a", 2.65))
  section("a", phases)
  names(
    "mofa.center",
    [Knip],
    [Verbinding],
    [LS-aansluitkabel],
    [Overdrachtspunt],
    [Aansluitkast],
  )
  for (x, name) in (
    (1.2, [LS-hoofdkabel]),
    (2.65, [Aftakmof]),
    (4.1, [LS-hoofdkabel]),
  ) {
    note(along("a", x), name, distance: 0.22)
  }
  caption("a", [Figuur 2.26 Aansluiting op een LS-hoofdkabel])

  // ── A.1b — hulpaders of an LS-combikabel (fig. 2.27) ────────────
  station("b", -4)
  for y in (0.12, -0.12) {
    wire(along("b", 0, y: y), along("b", end-at, y: y))
    breaker("qb" + str(int(y > 0)), along("b", switch-at, y: y))
  }
  // The cable around both pairs, open where the cross-section covers it.
  cetz.draw.line(
    along("b", end-at, y: 0.66),
    along("b", 0.75, y: 0.66),
    along("b", 0.75, y: -0.66),
    along("b", end-at, y: -0.66),
    stroke: dashed,
  )
  drop("b", along("b", 2.65, y: -0.12), rows: 6)
  section("b", phases, aux: (cyel, cred, neutral, cblu))
  names("mofb.center", [Knip])
  names(
    "mofb.center",
    first: 2,
    [Verbinding],
    [LS-aansluitkabel],
    [Overdrachtspunt],
    [Aansluitkast],
  )
  note(along("b", 2.65, y: 0.66), [LS-kabel])
  note(along("b", 1.45, y: 0.12), [Hoofdaders])
  for x in (1.45, 4.3) {
    note(along("b", x, y: -0.12), [Hulpaders], side: "south")
  }
  caption(
    "b",
    y: -2.7,
    [Figuur 2.27 Aansluiting op de hulpaders van een LS-combikabel],
  )

  // ── A.1c — OV cable, branch drop + loop-through (fig. 2.28) ─────
  station("c", -8.2)
  wire(along("c", 0, y: 0.12), along("c", 2.3, y: 0.12))
  wire(along("c", 2.4, y: 0.12), along("c", 3.6, y: 0.12), stroke: dashed)
  wire(along("c", 0, y: -0.12), along("c", end-at, y: -0.12))
  for y in (0.12, -0.12) {
    breaker("qc" + str(int(y > 0)), along("c", switch-at, y: y))
  }
  drop("c", along("c", 1.45, y: -0.12))
  names(
    "mofc.center",
    [Knip],
    [Verbinding],
    [LS-aansluitkabel],
    [Overdrachtspunt],
    [Aansluitkast],
  )
  // The loop-through: the cable goes down to the service box and back up.
  let (left, right) = (along("c", 3.45, y: -0.12), along("c", 4, y: -0.12))
  link(left, right, side: "south", clearance: row * 3)
  junction("in", left)
  junction("uit", right)
  let loop = shift((left, 50%, right), y: -row * 3)
  let box = shift(loop, y: -row * 2.9)
  wire(loop, box)
  breaker("opl", (loop, 50%, box))
  junction("kastl", box)
  names("uit.center", [Knip], [Verbinding], [Rijgsysteem])
  names("uit.center", first: 4, [Overdrachtspunt])
  section("c", ((cbrn,), (black,), (cblu,), (white,)))
  note(along("c", 1.1, y: 0.12), [LS-hoofdkabel], distance: 0.2)
  note(along("c", 0.7, y: -0.12), [OV-kabel], side: "south", distance: 0.15)
  caption(
    "c",
    [Figuur 2.28 Aansluiting op een OV-hoofdkabel met aftaksysteem en met rijgsysteem],
  )
})
