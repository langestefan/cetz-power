# Symbol catalog

Every export of the package. Default values are in the table at the end; every
key in that table is also an argument of the symbol.

## Shared by all symbols

- **Name first.** `load("l1", …)`: unique in the diagram, and the prefix of its
  anchors: `"l1.tip"`.
- **Placement.** *One point*: `sym(name, p, angle: …)`. *Two points*:
  `sym(name, a, b)` centres the symbol between them, turns it from `a` to `b` and
  draws the leads; `angle:` is then an error. If `a` and `b` are closer together
  than the body, there is no room for leads.
- **Arguments** of every symbol: `stroke`, `fill`, `scale`, `label`, and `angle`
  with one point.
- **Anchors** of every symbol: `in`, `out`. Unless noted also `center`, `north`,
  `south`, `east`, `west`. The name alone is the centre or the connection point.
- **Anchors turn with the symbol, label sides do not.** For a two-point symbol:

  | Run from `a` to `b` | Anchor on the left of the page | on the right | on top | at the bottom |
  |---|---|---|---|---|
  | rightwards | `west` | `east` | `north` | `south` |
  | **downwards** | **`south`** | **`north`** | `west` | `east` |
  | leftwards | `east` | `west` | `south` | `north` |
  | upwards | `north` | `south` | `east` | `west` |

  So a trip signal from the left into a breaker in a downward bay ends at
  `"cb.south"`.
- `stroke: red` changes the colour and keeps the thickness. It colours the symbol; its
  leads follow the wire style, except on transformers, whose leads take the colour
  of their winding.

## Canvas and definitions

| Export | What it is |
|---|---|
| `diagram(length: 1cm, { … })` | The canvas. Required. |
| `cetz` | The CeTZ module, for `cetz.draw.set-style`, `cetz.draw.content`, … |
| `symbol(family, name, ..positions, draw: …)` | Base for your own symbol. |
| `default-styles` | The dictionary behind the defaults table. |

## Coordinates

All return an ordinary coordinate. They accept anchors, tuples, and each other's
results. What they refer to must already be drawn.

| Export | Result |
|---|---|
| `shift(p, x: 0, y: 0)` | `p` moved |
| `cross(x-of, y-of)` | x of the first, y of the second; either may be a number |
| `spread(start, n, step, angle: 0deg)` | array of `n` points |
| `mirror(p, x:)` or `mirror(p, y:)` | `p` mirrored in the line at that x or y |
| `bus-frac(bus, f)` | fraction `f` of the bar, 0 at `start`, 1 at `end` |
| `bus-at(bus, near)` | point of the bar opposite `near`; error if there is none |
| `bus-taps(bus, n, inset: auto)` | array of `n` evenly spaced points |
| `pixel-map(scale, height: H)` | function `P(x, y)` from image pixels to canvas |

`start` is the left end of a horizontal bar and the **bottom** of a vertical one,
unless the bar was drawn with two points in another order.

## Placement

`name` is an element that is already drawn. Sides are directions on the page, also for
rotated symbols.

| Export | Result |
|---|---|
| `right-of(name, gap, offset: 0)` | position with `gap` (default 0.5) between the edges, aligned for a straight conductor |
| `left-of(…)`, `above(…)`, `below(…)` | the same, on the other sides |
| `port(name, side, at)` | point on a side; `at` is a ratio from the left or the top, default where a conductor connects |

The reference of `right-of` may be a point: `below(bus-frac("b", 0.3), 0.5)`. `offset`
moves along the side, to the right or up. They work wherever a coordinate does.

A symbol with two positions takes names for both: it spans between the facing sides.

## Buses and conductors

- **`bus(name, p, length:, angle:, taps:)`**, **`bus(name, a, b)`**, or
  **`bus(name, fit: (p, …), over: 0.2)`**. `fit` spans the given points;
  `over: (ref: h, gap: g)` lines up with another bar (rule 14). `angle: 90deg` is
  vertical. Anchors: `start`, `mid`, `end`, `tap1`…`tapN` with `taps: N`. The name
  alone is the centre.
- **`wire(p, …, kind:, stroke:, label:, ticks:)`**: through any number of points.
  `kind: "cable"` dashes it. `ticks: 3` or `(count: 3, at: 30%)`. `(rel: (dx, dy))`
  steps from the previous point.
- **`elbow(a, b, corner: "h", stub: 0)`**: one corner, leaving `a` horizontally
  (`"h"`) or vertically (`"v"`). With `stub: d` a stub, a diagonal and a stub.
  Also takes the arguments of `wire`.
- **`link(a, b, from:, to:, jog:, side:, clearance: 0.5)`**: connects two elements with
  the fewest corners. An end is a name, a `port`, or a point. `from`/`to` are taps of a
  bus. It does not avoid symbols in between. Also takes the arguments of `wire`.
- **`multi-wire(source, target, count: 3, inset:, from:, to:)`**: a bundle to
  another bar, or free stubs when `target` is `(dx, dy)`. `inset` is the distance
  from the bar's ends; `from`/`to` are bands `(0.2, 0.8)` instead. Also takes the
  arguments of `wire`.
- **`series(a, b, ..devices, spans: auto, leg: auto)`**: devices between two ends. Names
  and ports are routed like `link`, with the devices on the longest leg or on `leg`
  (0 first, -1 last); points give a straight run. A device
  is a two-point symbol with its name filled in (`switch.with("q1")`), or `wire`.
  `spans: (1, 2, 1)` divides the length.
- **`junction(name, p, open: false)`**: dot, or open point (netopening) with
  `open: true`. Draw after the wires.

## Grid

- **`external-grid(name, p)`**: hatched box above `p`, connected at `in`.
  `angle: 90deg` puts it left of `p`. `width`/`height` for a rectangle.
- **`transformer(name, a, b)`**: two circles. Anchors `primary` (= `in`),
  `secondary` (= `out`). `vector: ("delta", "wye")` marks the windings,
  `oltc: true` adds the tap-changer arrow.
- **`transformer3(name, p)`**: one point only. Anchors `hv`, `lv`, `tv`
  (= `primary`, `secondary`, `tertiary`): left, upper right, lower right.
- **`autotransformer(name, a, b)`**: one circle with a loop.
- **`ct(name, p)`** or two points: circle on the conductor. The secondary leaves
  from `south` or `north`.
- **`vt(name, p)`**: one point only. Hangs below its tap; continue from `out`.

## Generation

- **`machine(name, p, "G")`**: circle with a letter or any content. One point;
  wire it from `east`, `north`, ….
- **`pv-panel(name, p)`**: hangs from `p`, see *Loads*.
- **`block(name, p, body: [wind])`** or two points: labelled box. `radius:` rounds the
  corners. Also has corner anchors.
- **`plant(name, p, kind: "wind-pv")`** or two points: pictogram box. `kind` joins
  one to three of `wind`, `wind2`, `wind3`, `pv`, `pv2`, `pv3`, `bess`, `bess2`
  with hyphens. `variant`: 1 compartments, 2 plain box, 3 no box, 4 and 5 icons
  overlapping in one square. Extra anchors on the south edge: `wind`, `pv`,
  `bess`.
- **`energy-park(name, p, wind: 2, solar: 1, battery: true)`** or two points:
  solid pictogram in a square box, for any mix of technologies. `wind` 0 to 3
  turbines, `solar` 0 to 3 rows, `panels` 1 or 2 up the slope; set at least one
  technology. `wind-fill`, `solar-fill` and `battery-fill` colour the parts;
  `box: false` drops the box. Also has corner anchors.

## Loads

`load`, `factory`, `ev-charger` and `pv-panel` hang from a point:

- `on: "b1"` takes the direction from that bus (`side:` picks the other side);
  `towards: p` aims at a point; or `angle:`. Use one of the three.
- `lead`: length of the lead. `elbow`: sideways step before it turns down.
- Extra anchor `tip`: the far end.

One point only.

- **`load(name, p)`**: arrow.
- **`factory(name, p)`**: industrial load. `box: false` for the bare building,
  `smoke: true`.
- **`ev-charger(name, p, kind:)`**: `"ev-charger"`, `"charger"` or `"ev"`.
  The default box is over 1.5 wide; `height: 0.4` suits a dense bar.

## Electrical

With two points the leads fill the distance. With one point, `in` is at the bottom and
`out` at the top, so `angle: 180deg` hangs them from a bar. `lead: x` sets both leads, `lead-out: 0` removes the far one.

- **`capacitor`**, **`resistor`**, **`inductor`**, **`diode`** (conducts from `in`
  to `out`), **`battery`** (`cells: 2`; `in` is the negative pole).
- **`ground(name, p, kind:)`**: hangs down. `"earth"`, `"chassis"`, `"signal"`.

Two points or one:

- **`voltagesource(name, a, b, kind:)`**: `"dc"`, `"ac"`, `"sin"`, `"tri"`, `"saw"`,
  `"rect"`. With one point and `kind: "sin"`: a generator circle.
- **`currentsource(name, a, b, kind:)`**: `"dc"` or `"ac"`; arrow from `a` to `b`.
- **`converter(name, a, b, kind: "ac-dc")`**: either side `ac` or `dc`;
  or two contents, `kind: ([dq0], [abc])`. `width`, `height` for a box that is not
  square.
- **`igbt(name, p)`**: IGBT with diode, one point. Anchors `gate`, `collector`,
  `emitter`. `diode: false`. A VSC is a `block` with `igbt("q", "vsc.center")` in it.
- **`bolt(name, a, b)`**: lightning, two points only. Marks a fault.

## Protection and switching

Two points, or one point on an existing wire:

- **`switch(name, a, b, closed: false)`**: disconnector. `earthing: true` ends in
  earth.
- **`breaker(name, a, b)`**: square. `kind: "cross"` is a small ×. `body: [R]`
  puts a letter in the square.
- **`fuse(name, a, b)`**.
- **`arrester(name, a, b)`**: surge arrester, `b` is the earthed end; put a
  `ground` there.
- **`relay(name, p, [50/51])`**: function box, `kind: "circle"` for a circle. One
  point. Trip command: `signal("r", "cb")`.

## Control blocks

**`adder(name, p)`** (+) and **`mixer(name, p)`** (×): circles, one point. Write
input signs with `note`.

## Windings

**`delta(name, p)`**, **`wye(name, p)`**, **`zigzag(name, p)`**: large winding
diagrams for vector groups, one point. Anchors `u`, `v`, `w`. `terminals:` sets
their captions. For small marks inside a transformer use its `vector:`.

## Composite helpers

- **`bus-run(name, start, stations, …)`**: buses along a line. Station keys:
  `name`, `length`, `device`, `label`, `caption`. Arguments: `pitch`, `lead`,
  `bus-length`, `angle`, `tail`, `label`, `caption`, `format`, `device`. A device
  is a function of `(name:, at:, angle:, station:)`.
- **`feeder(name, start, stations, …)`**: taps along a line. Station keys: `label`,
  `load`, `tx`, `draw`. Arguments: `currents`, `lead`, `spacing`, `tail`, `extend`,
  `angle`, `stroke`, `extend-stroke`, `drop`, `drop-angle`, `drop-draw`, `up`,
  `dot`, `label-gap`, `load-gap`, `tx`, `load`.
- **`dali(name, p, body: [DALI], width:, tx: (…))`**: metering box with current
  clamp and voltage transformer under a horizontal line. Anchors on `<name>`,
  `<name>-ct`, `<name>-vt`.

## Annotation

- **`signal(a, b, …)`**: dashed arrow between two elements, routed like `link` with its
  arguments, plus those of `flow-arrow`.
- **`note(p, body)`**: text beside a point. **`note(a, b, body)`**: along the
  segment between two. Named arguments are the label keys.
- **`flow-arrow(p, …, label:, stroke:, dashed: false, scale: 1)`**: arrow with its
  head at the last point.
- **`phase-ticks(a, b, at: 50%)`** or **`phase-ticks(p, angle:)`**: marks on a
  conductor. On a `wire` use `ticks:`.
- **`area(name, a, b, label:, inside: true, stroke:, fill:, radius:)`**: box between two
  opposite corners; draw it first. **`area(name, fit: ("a", "b"), pad: 0.3)`**: box around
  and behind drawn elements. `pad` may be `(x:, top:, bottom:, …)`. Labels are not
  measured.

## Defaults

`set-style(cetz-power: (<family>: (<key>: …)))` changes one for the whole figure.
Lengths without a unit are canvas units. `auto` follows another value, mostly the
stroke.

<!-- defaults:start (generated by tests/skills/sync.py) -->
| Family | Defaults |
|---|---|
| *(all)* | `stroke: 0.8pt + luma(0%)`, `fill: none`, `scale: 1.0`, `label: (content: none, side: auto, distance: 0.15, size: 8pt, align: auto, upright: false, at: 50%)` |
| `wire` | `cable-dash: "dashed"`, `label: (size: 7pt, upright: auto)` |
| `note` | `label: (size: 7pt, upright: auto)` |
| `area` | `stroke: (thickness: 0.6pt, dash: "dashed")`, `label: (side: "north-west", distance: 0.12, size: 7pt)` |
| `bus` | `stroke: 1.8pt`, `length: 3`, `taps: 1`, `label: (side: "north", distance: 0.22)` |
| `junction` | `radius: 0.09`, `open: false`, `fill: auto`, `label: (side: "north", distance: 0.15)` |
| `transformer` | `radius: 0.45`, `distance: 0.35`, `vector: none`, `vector-size: 0.5`, `vector-stroke: auto`, `primary-stroke: auto`, `secondary-stroke: auto`, `primary-fill: auto`, `secondary-fill: auto`, `oltc: false`, `oltc-stroke: 0.7pt`, `label: (distance: 0.2)` |
| `autotransformer` | `radius: 0.32`, `oltc: false`, `oltc-stroke: 0.7pt`, `label: (side: "south", distance: 0.15)` |
| `transformer3` | `radius: 0.32`, `distance: 0.42`, `vector: none`, `vector-size: 0.5`, `vector-stroke: auto`, `primary-stroke: auto`, `secondary-stroke: auto`, `tertiary-stroke: auto`, `primary-fill: auto`, `secondary-fill: auto`, `tertiary-fill: auto`, `lead: 0`, `hv-angle: 180deg`, `lv-angle: 60deg`, `tv-angle: -60deg`, `label: (side: "north", distance: 0.2)` |
| `ct` | `radius: 0.16`, `label: (distance: 0.2)` |
| `vt` | `radius: 0.14`, `distance: 0.14`, `lead: 0.15`, `label: (side: "east", distance: 0.15)` |
| `load` | `size: 0.18`, `fill: auto`, `lead: 0.15`, `elbow: 0.25`, `label: (distance: 0.1)` |
| `factory` | `width: 0.8`, `height: 0.7`, `pipe-width: 0.15`, `teeth: 3`, `box: true`, `box-fill: none`, `windows: 3`, `window-fill: auto`, `smoke: false`, `lead: 0.15`, `elbow: 0.25`, `label: (distance: 0.1)` |
| `ev-charger` | `kind: "ev-charger"`, `height: 0.7`, `box: true`, `box-fill: none`, `lead: 0.15`, `elbow: 0.25`, `label: (distance: 0.1)` |
| `pv-panel` | `size: 0.35`, `aspect: 1.6`, `triangle-fill: none`, `triangle-height: 0.45`, `lead: 0.15`, `elbow: 0.25`, `label: (distance: 0.1)` |
| `machine` | `radius: 0.3`, `letter-size: 10pt`, `label: (side: "north", distance: 0.3)` |
| `block` | `width: 1.15`, `height: 0.55`, `radius: 0`, `body: none`, `body-size: 8pt`, `label: (side: "south", distance: 0.15)` |
| `plant` | `kind: "wind"`, `variant: 1`, `cell: 0.7`, `height: 0.7`, `icon-scale: 0.85`, `icon-stroke: auto`, `icon-fill: auto`, `label: (side: "south", distance: 0.15)` |
| `energy-park` | `wind: 0`, `solar: 0`, `battery: false`, `panels: 1`, `size: 0.9`, `box: true`, `wind-fill: auto`, `solar-fill: auto`, `battery-fill: auto`, `label: (side: "south", distance: 0.15)` |
| `battery` | `cells: 1`, `long-width: 0.5`, `short-width: 0.22`, `gap: 0.12`, `cell-gap: 0.18`, `lead-in: 0.3`, `lead-out: 0.3`, `label: (distance: 0.15)` |
| `capacitor` | `plate-width: 0.5`, `plate-gap: 0.12`, `plate-stroke: auto`, `lead-in: 0.3`, `lead-out: 0.3`, `label: (distance: 0.15)` |
| `resistor` | `width: 0.3`, `length: 0.7`, `lead-in: 0.2`, `lead-out: 0.2`, `label: (distance: 0.15)` |
| `inductor` | `bumps: 4`, `bump-radius: 0.1`, `lead-in: 0.2`, `lead-out: 0.2`, `label: (distance: 0.15)` |
| `diode` | `width: 0.4`, `height: 0.4`, `bar-width: auto`, `lead-in: 0.15`, `lead-out: 0.15`, `label: (distance: 0.15)` |
| `bolt` | `stroke: 1.2pt`, `segments: 4`, `amplitude: 0.12`, `arrow: true`, `arrow-color: auto`, `label: (side: "east", distance: 0.15)` |
| `ground` | `lead: 0.18`, `width: 0.4`, `kind: "earth"`, `label: (distance: 0.1)` |
| `switch` | `switch-length: 0.45`, `pivot-radius: 0.045`, `open-angle: 30deg`, `closed: false`, `earthing: false`, `earth-width: 0.3`, `earth-gap: 0.07`, `label: (distance: 0.18)` |
| `breaker` | `size: 0.3`, `kind: "square"`, `body: none`, `body-size: 7pt`, `label: (distance: 0.15)` |
| `arrester` | `length: 0.6`, `width: 0.26`, `head-length: 0.2`, `head-width: 0.15`, `head-fill: auto`, `label: (distance: 0.15)` |
| `relay` | `kind: "box"`, `width: 0.52`, `height: 0.36`, `radius: 0.24`, `code-size: 7pt`, `label: (side: "north", distance: 0.15)` |
| `fuse` | `length: 0.6`, `width: 0.22`, `label: (distance: 0.15)` |
| `voltagesource` | `radius: 0.3`, `kind: "dc"`, `label: (distance: 0.2)` |
| `currentsource` | `radius: 0.3`, `kind: "dc"`, `label: (distance: 0.2)` |
| `converter` | `size: 0.7`, `width: none`, `height: none`, `kind: "ac-dc"`, `label: (side: "south", distance: 0.15)` |
| `igbt` | `size: 1.0`, `diode: true`, `fill: luma(100%)`, `label: (distance: 0.1)` |
| `adder` | `radius: 0.16`, `label: (side: "north", distance: 0.15)` |
| `mixer` | `radius: 0.16`, `label: (side: "north", distance: 0.15)` |
| `external-grid` | `size: 0.9`, `width: none`, `height: none`, `lead: 0.2`, `line-count: 2`, `background: none`, `label: (side: "north", distance: 0.2)` |
| `winding` | `size: 0.6`, `label-size: 8pt`, `label-distance: 0.18`, `terminals: ("U", "V", "W")`, `label: (side: "north", distance: 0.28)`, `zigzag-kink: 0.5`, `zigzag-offset: 0.18`, `body: true` |
<!-- defaults:end -->
