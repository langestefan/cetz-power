# cetz-power

[![Tests](https://github.com/langestefan/cetz-power/actions/workflows/tests.yml/badge.svg)](https://github.com/langestefan/cetz-power/actions/workflows/tests.yml)
[![Lint](https://github.com/langestefan/cetz-power/actions/workflows/lint.yml/badge.svg)](https://github.com/langestefan/cetz-power/actions/workflows/lint.yml)
[![Docs](https://github.com/langestefan/cetz-power/actions/workflows/docs.yml/badge.svg)](https://github.com/langestefan/cetz-power/actions/workflows/docs.yml)
[![Typst](https://img.shields.io/badge/typst-%E2%89%A50.13.1-239dad)](https://typst.app/)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[![Documentation](https://img.shields.io/badge/docs-langestefan.github.io%2Fcetz--power-0b7285?logo=readthedocs&logoColor=white)](https://langestefan.github.io/cetz-power/)

**Power-system single-line diagrams in Typst, on top of [CeTZ](https://github.com/cetz-package/cetz).**

Draw single-line diagrams in Typst easily and quickly. Support for all basic components: buses, transformers, machines, loads, switchgear, PV, windings, connection points, and many more. 

> [!IMPORTANT]  
> We are constantly adding new symbols and features. If you have a symbol request, don't hesitate to [open an issue](https://github.com/langestefan/cetz-power/issues).

## Quick example

<p align="center">
  <img src="assets/readme-example.svg" alt="Radial feeder: external grid, transformer, breaker, PV panel and loads" width="700">
</p>

```typst
#import "@preview/cetz-power:0.2.0": *

#diagram(length: 1.2cm, {
  let flex = rgb("#29abe2")
  bus("b1", (1.6, 0), length: 1.4, angle: 90deg, label: [1])
  bus("b2", (4.4, 0), length: 1.4, angle: 90deg, label: [2])
  bus("b3", (7.2, 0), length: 1.4, angle: 90deg, label: [3])
  external-grid("g", (0.6, 0), angle: 90deg,
    label: (content: align(center)[150 MVA, \ 10 kV],
            side: "north", distance: 0.25))
  wire("g.in", "b1.mid")
  transformer("t", "b1.mid", "b2.mid",
    primary-stroke: 0.8pt + red, label: [10/0.4 kV])
  wire("b2.mid", "b3.mid")
  breaker("q", (5.6, 0), kind: "cross")
  load("l2", bus-frac("b2", 1/6), elbow: 0.4,
    fill: flex, stroke: flex, label: (content: [flex], side: "east"))
  pv-panel("pv", bus-frac("b3", 0.3), elbow: 0.9)
  load("l3", bus-frac("b3", 1/6), elbow: 0.4, label: [4 MW])
})
```

## Installation

Via Typst Universe (recommended once published):

```typst
#import "@preview/cetz-power:0.2.0": *
```

Or locally by cloning the repo and importing from path:

```typst
#import "path/to/cetz-power/src/lib.typ": *
```

The wildcard form (`: *`) puts every symbol — `diagram`, `bus`, `transformer`, `wire`, … — directly in scope. If you'd rather keep them out of your top-level namespace, use `as pg` and write `pg.diagram(...)`, `pg.bus(...)` instead.

## Available symbols

| Category | |
|---|---|
| Grid | `bus`, `wire`, `elbow`, `junction`, `external-grid`, `transformer`, `transformer3`, `autotransformer`, `ct`, `vt` |
| Generation | `machine`, `pv-panel`, `block`, `plant` (wind, PV, battery), `energy-park` (any mix of wind, solar, battery) |
| Loads | `load`, `factory`, `ev-charger` |
| Electrical | `capacitor`, `resistor`, `inductor`, `diode`, `battery`, `voltagesource`, `currentsource`, `converter`, `igbt`, `ground`, `bolt` |
| Protection | `switch`, `breaker`, `fuse`, `arrester`, `relay` |
| Control | `adder`, `mixer` |
| Windings | `delta`, `wye`, `zigzag` |
| Placing | `right-of`, `left-of`, `above`, `below` (beside an element), `port` (a point on its side) |
| Connecting | `link` (any two elements), `signal` (dashed arrow), `series` (devices in a run), `multi-wire` (bundles) |
| Coordinates | `bus-frac`, `bus-at`, `bus-taps`, `shift`, `cross`, `spread`, `mirror`, `pixel-map` |
| Feeders | `feeder`, `bus-run`, `dali` |
| Annotation | `note`, `flow-arrow`, `phase-ticks`, `area` |

To add a symbol, see [Creating your own symbol](https://langestefan.github.io/cetz-power/extending/custom-symbol/).

## Design

- **Symbols have anchors.** Compass points, plus symbol-specific ones (`tap1..tapN`, `primary`/`secondary`, phase terminals).
- **One- or two-node placement.** One position + `angle:` drops a symbol in place; two positions orient it in→out with its own leads.
- **Cascading styles.** A global `set-style(cetz-power: (...))` changes defaults; per-family overrides live under e.g. `cetz-power.transformer`; per-call arguments override both.
- **One label form.** Symbols, wires and areas all take `label: [text]` or `label: (content:, side:, distance:, size:, …)`, and find a free side by themselves.
- **Positions follow from each other.** Place symbols `right-of` or `below` each other, connect them by name with `link`, and the layout stays aligned when you move something.

## Running the tests

```bash
tests/run.sh                 # compile every test (or: tests/run.sh bus wire)
tests/visual-diff.sh main    # list every diagram that looks different from main
tests/skills/run.sh          # test the Claude Code skills
```

The first needs only `typst`; the second also ImageMagick; the third [uv](https://docs.astral.sh/uv/), or Python with the packages it names. A test passes when it compiles, so use the visual diff to see what a change does.

## Building the docs

The docs are an [Astro Starlight](https://starlight.astro.build) site under `docs/`. Prose is MDX, Typst diagrams are standalone snippets under `docs/snippets/` (in category sub-folders) that get pre-compiled to SVG and embedded via a small `<Snippet>` component. Astro 6 requires Node ≥22.12.

```bash
cd docs
npm ci
npm run dev      # live preview at http://localhost:4321/cetz-power/
npm run build    # static site → docs/dist/
```

The deployed docs are built and pushed to GitHub Pages on every push to `main` by `.github/workflows/docs.yml`.

## Claude Code skills

`.claude/skills/` ships two [Claude Code](https://claude.com/claude-code) skills, picked up automatically when you open the repo:

- **`cetz-power-diagrams`** draws single-line diagrams with this package: which function to use, all symbols and their defaults, layout rules, and how to redraw a published figure.
- **`oneline-diagram-annotator`** reads a diagram from an image: it measures the buses, lines, transformers and loads, lists what connects to what, and exports a first cetz-power drawing. Needs [uv](https://docs.astral.sh/uv/), or a virtual environment with its `requirements.txt`.

## License

MIT. See `LICENSE`.
