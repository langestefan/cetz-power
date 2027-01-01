#import "/src/lib.typ": *
#set page(margin: 8pt, width: auto, height: auto)
#set text(size: 7pt)

// Figuur 13.16: MS-transportverbinding met schakelstation. A substation
// (Onderstation) supplies a switching station (Schakelstation) over six MV
// cables. There a single coupling field (Koppelveld) ties the incoming bar to
// the outgoing one, which fans out to six feeders.
#diagram(length: 1cm, {
  // ── Layout ──────────────────────────────────────────────────────
  let hv = green.darken(20%) // the HV feed is drawn green
  let n = 6 // cables in the link and departing feeders
  let gap = 0.5 // between cables
  let over = 0.25 // bars overshoot the outer cables by this much
  let feed-y = -gap / 2 // the infeed arrives between the top two cables
  let (x-v, x-ts, x-os, x-in, x-out) = (0, 1.6, 5.2, 8.3, 11.3)
  let bar(name, x, caption) = {
    bus(
      name,
      (x, over),
      (x, -(n - 1) * gap - over),
      label: (content: caption, distance: 0.1),
    )
  }

  cetz.draw.set-style(cetz-power: (
    bus: (label: (size: 7pt, align: center, side: "north")),
    note: (label: (side: "south", align: center)),
    area: (
      stroke: 0.7pt,
      label: (side: "north", size: 9pt, distance: 0.09),
    ),
  ))

  // ── Stations (backdrops) ────────────────────────────────────────
  area("os", (x-ts - 0.6, 1.6), (x-os + 0.7, -3.1), label: [Onderstation])
  area("ss", (x-in - 0.7, 1.6), (x-out + 0.9, -3.1), label: [Schakelstation])

  // ── HV infeed ───────────────────────────────────────────────────
  machine("V", (x-v, feed-y), text(fill: hv, size: 9pt)[V], stroke: hv)
  note("V.south", [TS-voeding \ 17.943 MW \ 8.903 Mvar], distance: 0.05)
  bus("ts", (x-ts, feed-y), length: 1, angle: 90deg, stroke: hv, label: (
    content: [TS \ 52.500 kV],
    distance: 0.1,
  ))
  wire("V.east", "ts", stroke: hv)
  bar("osms", x-os, [OS-MS \ 10.512 kV])
  transformer(
    "trafo",
    "ts",
    bus-at("osms", "ts"),
    primary-stroke: hv,
    radius: 0.26,
    distance: 0.28,
    label: (content: [TS/MS], size: 7pt),
  )
  note("ts", "trafo.west", at: 55%, side: "south")[17.943 MW \ 8.903 Mvar]
  note("trafo.east", bus-at("osms", "ts"), at: 45%)[-17.851 MW \ -6.848 Mvar]

  // ── MV link, coupling field and departing feeders ───────────────
  bar("rsin", x-in, [RS-MS \ 9.962 kV])
  bar("rsout", x-out, [RS-MS uitgaand \ 9.962 kV])
  multi-wire("osms", "rsin", count: n, inset: over)
  let coupler = shift("rsin.end", y: over + gap / 2) // between two cables
  wire(coupler, bus-at("rsout", coupler), label: [Koppelveld])
  note(
    coupler,
    side: "south-east",
    align: left,
    distance: 0.1,
  )[17.005 MW \ 6.991 Mvar]
  note(
    bus-at("rsout", coupler),
    side: "south-west",
    align: right,
    distance: 0.1,
  )[
    -17.005 MW \ -6.991 Mvar
  ]
  multi-wire("rsout", (2, 0), count: n, inset: over)
})
