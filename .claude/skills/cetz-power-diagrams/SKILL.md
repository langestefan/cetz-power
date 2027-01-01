---
name: cetz-power-diagrams
description: >-
  Use when someone wants to draw, build, code or fix a power-system single-line
  (one-line) diagram, SLD, substation or feeder schematic, or network diagram in
  Typst/CeTZ with the cetz-power package; wants a published network figure (IEEE,
  CIGRE MV/LV) redrawn as vector code; adds a recipe or example to cetz-power; or
  reports layout problems in such a diagram (misaligned buses, slanted joins,
  uneven taps, overlapping labels, lines too long). Not for annotating a raster
  image: that is oneline-diagram-annotator.
---

# Drawing single-line diagrams with cetz-power

**Give a coordinate to the first element, or to the buses. Derive everything else
by name:** `right-of`, `below` and `bus-taps` for positions, `link` and `signal` for
connections. A diagram with coordinates computed by hand drifts out of alignment at
the first edit.

## Setup

```typst
#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram(length: 1cm, {
  bus("hv", (0, 2.5), length: 3, label: (content: [110 kV], side: "east"))
  bus("mv", (0, 0), length: 5, label: (content: [20 kV], side: "east"))

  external-grid("grid", "hv")
  series("hv", "mv", breaker.with("cb"), transformer.with("t1", radius: 0.3))

  let (a, b, c) = bus-taps("mv", 3)
  load("l1", a, on: "mv", label: [4 MW])
  pv-panel("pv", c, on: "mv", label: [2 MW])
})
```

`#diagram` is required: a plain `cetz.canvas` has none of the styles.

Which import to use:

- **Inside the cetz-power repository:** `/src/lib.typ`, compiled with
  `typst compile --root . file.typ out.png --ppi 200`.
- **Anywhere else:** the package is not on Typst Universe yet. Link a clone into
  the local package directory once, then import `@local/cetz-power:<version>`
  (version in `typst.toml`):

  ```bash
  mkdir -p ~/.local/share/typst/packages/local/cetz-power   # Linux
  ln -s /path/to/cetz-power ~/.local/share/typst/packages/local/cetz-power/0.1.1
  ```

  macOS: `~/Library/Application Support/typst/packages/local/…`.

## Which function?

| You want to… | Use |
|---|---|
| put a symbol beside another, edge to edge | `block("b", right-of("a", 0.6))`, `left-of`, `above`, `below` |
| connect any two elements, or an element and a point | `link("a", "b")` |
| a control signal or trip command between elements | `signal("a", "b")`; `dashed: false` for a solid arrow |
| choose the side, or a place along it | `port("a", "west", 25%)`, as an end of `link`, `signal`, `wire` |
| put a symbol between two elements | `transformer("t", "a", "b")` |
| draw a component across a box | `inductor("l", port("box", "west"), port("box", "east"))` |
| put switches, breakers, transformers in one run | `series(a, b, switch.with("q"), transformer.with("t"))` |
| tap a bar exactly opposite something | `bus-at("b", "t1.out")` |
| tap a bar at evenly spaced points | `bus-taps("b", n)` |
| tap a bar at a chosen fraction | `bus-frac("b", 0.2)` |
| hang a load / PV / charger / factory on a bar | `load("l", tap, on: "b")` |
| size a bar to what it connects | `bus("b", fit: (c1, c2), over: 0.2)` |
| a bundle of parallel cables, or departing feeders | `multi-wire("a", "b", count: n, inset: 0.25)` |
| a row of buses spaced by cable length | `bus-run("a", start, stations)` |
| a row of taps with transformer and load each | `feeder("f", start, stations)` |
| a point next to another point | `shift(p, x:, y:)` |
| the corner between two points | `cross(x-of, y-of)` |
| n equally spaced points | `spread(start, n, step)` |
| the other half of a symmetric figure | `mirror(p, x: axis)` |
| a sideways run with perpendicular ends | `elbow(a, b, corner: "v", stub: 0.2)` |
| text on a conductor | `label:` on the `wire` / `link` |
| text anywhere else | `note(pos, [text], side: "east")` |
| phase marks (`///`) | `ticks: 3` on the `wire` / `link` |
| power-flow arrow | `flow-arrow(a, b)` |
| a box around part of the network | `area("x", fit: ("a", "b"), label: [Station])` |

## Labels

One form everywhere: `label: [text]`, or a dictionary with any of `content`,
`side`, `distance`, `size`, `align`, `upright`, `at`. The side is a compass
direction on the page, also for rotated symbols. Leave it out first: the default
is the side without conductors. Buses default to north, where a feed from above
arrives, so give those `side: "west"` or `"east"`.

## Workflow

1. List the buses with orientation and rough position, then what connects them.
2. Set family styles once (`cetz.draw.set-style(cetz-power: (load: (size: 0.2)))`)
   and bind repeated distances to names.
3. Draw in this order: buses or blocks (one table, one loop) → infeed and
   transformers → `link` / `signal` → loads → `note` → `area(fit:)`. Anchors only exist after
   their symbol is drawn.
4. Wire to a rotated symbol with `port("cb", "west")`, whose side is a direction on
   the page. Anchors turn with the symbol: in a downward bay that is `"cb.south"`.
5. Compile, **open the image**, and zoom the dense parts at `--ppi 300`.
   Compiling proves nothing about the layout.
6. Check against `references/design-rules.md`, one kind of problem at a time.

## Error messages

| Message | Cause |
|---|---|
| `unknown argument "…". Accepted: …` | misspelled argument or label key |
| `bus-at(): … misses bus` | the point is not opposite the bar: lengthen or move the bar, or use `link` |
| `the last corner is … from the arrow head` | the line turns right before the head: branch off earlier, move the elements apart, or use a smaller `jog:` |
| `no element named … is drawn yet` | `right-of`, `port` or `link` refers to something drawn later, or misspelled |
| `Unknown element 'x' in elements …` | the symbol is drawn later, or its name is misspelled |
| `expected function, found …`, pointing into CeTZ or `coords.typ` | a closure draws **and** returns a coordinate; split it in two |

## References

- `references/design-rules.md`: the 16 layout rules, each with the function that
  enforces it. Read before the first diagram.
- `references/symbol-catalog.md`: every export with arguments, anchors and all
  default values. Look a symbol up before using it.
- `references/composition-patterns.md`: how a larger diagram is organised.
- `references/replicating-figures.md`: redrawing a published figure from pixel
  positions.
- `assets/recipe-ieee9-dvpp.typ`: a complete network that uses all of this. In
  the repository, `docs/snippets/recipes/` has twenty more.
