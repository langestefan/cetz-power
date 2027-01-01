# Composition patterns

How a diagram of more than a handful of symbols is put together. The recipes in
`docs/snippets/recipes/` all follow this.

## Skeleton

```typst
#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram(length: 1cm, {
  // 1. Named distances and colours
  let pitch = 2.2
  let flex = rgb("#2b7bba")

  // 2. Styles for the whole figure
  cetz.draw.set-style(cetz-power: (
    bus: (label: (side: "east", distance: 0.1)),
    transformer: (radius: 0.2, distance: 0.2),
  ))

  // 3. Backdrops
  area("st", (-0.8, 1.4), (2 * pitch + 1.3, 4.7), label: [Substation])

  // 4. All buses, from one table
  for (name, x, y, length) in (
    ("hv", pitch, 4, 5.5),
    ("m1", 0, 1.1, 1),
    ("m2", pitch, 1.1, 1),
    ("m3", 2 * pitch, 1.1, 1),
  ) {
    bus(name, (x, y), length: length, label: name)
  }

  // 5. Connections, by name
  for n in ("1", "2", "3") {
    series(
      bus-at("hv", "m" + n),
      "m" + n,
      breaker.with("cb" + n, size: 0.24),
      transformer.with("t" + n),
    )
  }
  link("m1", "m2", from: 0.8, to: 0.2, side: "south", clearance: 0.8)

  // 6. Loads
  load("l3", "m3", on: "m3", stroke: flex, label: [flexible])
})
```

## Repetition: a table and a loop, or a closure

A `for` loop over a table for things that differ in data. A `let` closure for
things that differ in where they go:

```typc
let lv-drop(name, tap) = {
  let foot = shift(tap, y: -0.6)
  transformer(name, tap, foot, radius: 0.13, distance: 0.16)
  load(name + "-l", foot, lead: 0.12)
}
lv-drop("s1", bus-frac("b6", 0.2))
```

A closure either draws or returns a coordinate. If it needs both, compute the
coordinate outside and pass it in.

For a symbol with a different default, use `.with`:
`let trip = signal.with(stroke: red)`.

## Chains and control schemes

Place the first block, then walk along the chain:

```typst
#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)

#diagram({
  converter("conv", (0, 0), kind: "dc-ac")
  block("lcl", right-of("conv", 0.6), width: 1.2, body: [LCL])
  bus("pcc", right-of("lcl", 0.8), length: 2, angle: 90deg, label: [PCC])
  block("pi", left-of("conv", 0.5), width: 0.7, body: [PI])
  adder("sum", left-of("pi", 0.4))
  block("pll", below("lcl", 0.8), width: 1, body: [PLL])

  link("conv", "lcl")
  link("lcl", "pcc")
  signal("sum", "pi")
  signal("pi", "conv")
  signal("pcc", port("pll", "east"), from: 0.15)
  signal("pll", "sum", label: $theta$)
  signal(shift("sum", x: -1), "sum", label: $i^*$)
  area("ctl", fit: ("sum", "pi"), pad: 0.25)
})
```

## Routing

`link` and `signal` decide the route from the geometry. Between two buses:

| Bars | Route | Steer with |
|---|---|---|
| facing each other | straight | `from:`, `to:` |
| perpendicular | L | `from:`, `to:` |
| parallel, offset | Z | `jog:` (where it turns; vary it to keep neighbours apart) |
| on one line | U | `side:`, `clearance:` |

Giving `side:` always makes it a U around both. Blocks and circles are left from the
middle of a side; `port("a", "north")` chooses which. For anything else, `wire`
through corners made with `cross` and `shift`:

```typc
let corner = shift("t9", x: 1)
wire("t9", corner, cross(corner, "a12"), "a12")
```

Keep runs horizontal or vertical. The only diagonal is the one in `elbow(stub:)`.

## Feeders

- `bus-run`: real buses, spaced by cable length, each named `<run>-<station>`.
  Branches and ties attach with `"a-5"` and `shift("a-5", y: 0.3)`.
- `feeder`: taps without buses, evenly spaced, each with a transformer and load,
  and currents per segment.

A branch off a run turns after a fixed distance (rule 16), and then starts a run
of its own:

```typc
let corner = shift("a-5", x: 0.45, y: 0.3)
wire(shift("a-5", y: 0.3), corner, cross(corner, 12), label: [35 m])
bus-run("t", cross(corner, 12), ((name: "6"), (name: "7", length: 20)))
```

## Colour carries meaning

Voltage level, owner, or flexible versus firm; not decoration. Bind each colour
once, and set it with `stroke:`, which keeps the line thickness. A transformer
between two levels takes `primary-stroke:` and `secondary-stroke:`.

## Styles

Three levels, the later wins:

```typc
cetz.draw.set-style(cetz-power: (stroke: 1pt))                  // everything
cetz.draw.set-style(cetz-power: (transformer: (radius: 0.3)))   // one family
transformer("t", a, b, radius: 0.4, stroke: red)                // one symbol
```

`set-style` affects what is drawn after it, so a later call can switch the style
for the second half of a figure. The families are the rows of the defaults table
in `symbol-catalog.md`.
