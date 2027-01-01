# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`cetz-power` is a Typst package that draws power-system single-line diagrams on top of [CeTZ](https://github.com/cetz-package/cetz) `0.4.2` (pinned in `src/deps.typ`). The entry point is `src/lib.typ`. There is no public release yet, so breaking changes are fine; change all call sites in the same commit.

To **draw** a diagram, use the skill `.claude/skills/cetz-power-diagrams/`. Its `references/symbol-catalog.md` lists every export with arguments, anchors and defaults, and `references/design-rules.md` holds the numbered layout rules cited in code and docs. This file is about changing the package.

## Commands

```bash
tests/run.sh [suite …]                   # compile tests/<suite>/test.typ, all suites by default
tests/visual-diff.sh main [dir]          # every diagram that renders differently from main
tests/skills/run.sh [-k name]            # pytest for both skills (uses uv)
python3 tests/skills/sync.py             # after a change in styles.typ or the ieee9-dvpp recipe
typst compile --root . file.typ out.png --ppi 200

cd docs && npm ci && npm run dev         # http://localhost:4321/cetz-power/ (Node 22.12 or newer)
npm run build                            # diagrams, then the site
```

Lint, all checked in CI: `typstyle -i src tests docs/snippets`, `npm run format` in `docs/`, `ruff check` (the Python in `.claude/skills/` and `tests/skills/`).

**A passing test only means "it compiles"**, except in the `coords`, `link` and `place` suites, which assert positions. After any change in `src/`, run `tests/visual-diff.sh main`, look at the images it lists, and be able to explain each. Set `OUT=<dir>` to keep the renders of the base between runs.

## Architecture

- `core.typ`: `symbol()`, behind every symbol. Resolves the style, places and rotates a CeTZ group, adds `in`/`out`, draws the label.
- `styles.typ`: **the only place for defaults**. An entry also defines which arguments a family accepts; anything else is an error.
- `utils.typ`: style and stroke merging, argument checks. `label.typ`: the label form. `layout.typ`: compass and perpendicular directions.
- `shapes.typ`: shared anchors and leads. `drop.typ`: symbols that hang from a bus (`load`, `factory`, `ev-charger`, `pv-panel`), with `on:`, `towards:`, `elbow:`. `symbols/electrical/axial.typ`: two-pole components. `symbols/winding/terminals.typ`: the windings.
- `coords.typ`: functions that return coordinates (`shift`, `cross`, `bus-at`, …).
- `place.typ`: `right-of` and its siblings, and `port`. They return dictionaries, which a CeTZ coordinate resolver registered in `canvas.typ` turns into points. `symbol()` also aligns the facing edges, by a trial draw.
- `route.typ`: the way between two elements, for `link`, `signal`, `series` and symbols between two names.
- `helpers/`: combinations of existing symbols, such as `link`, `series`, `feeder`. Anything that draws its own geometry is a symbol.
- `symbols/<category>/`: one file per symbol. The categories match the docs sidebar.

### Things to know

- **Local frame.** `draw(ctx, positions, style)` draws around `(0, 0)` with +x from `in` to `out`. `ctx.rotation` is there for marks that must stay upright.
- **Anchors rotate with the symbol; label sides are directions on the page.** In a downward run `"cb.south"` is on the left. `core.typ` converts a side to the local anchor. The sides of `port` and `right-of` are also directions on the page.
- **Styles merge in this order:** package defaults and global `cetz-power.*`, then the family, then the call. Strokes fold (`stroke: red` keeps the thickness) and `label` merges per key.
- **Default label side** is `auto`: the perpendicular for two positions, `label-dir` for one.
- `bus`, `wire`, `elbow` and the helpers are not built like the other symbols: a bus is defined by its length, and wires have no group or anchors of their own.
- **CeTZ lerp:** a plain number in `(a, 0.25, b)` is a distance, a ratio `25%` a fraction. `bus-frac` takes a fraction.
- **A function that draws cannot also return a coordinate.** Typst joins the two, and CeTZ fails with `expected function, found …`.
- **Anchors exist only after their symbol is drawn.** Draw `junction` after the wires it covers.
- `diagram()` inserts the defaults. In a plain `cetz.canvas` every symbol lacks its style.

### Adding a symbol

1. `src/symbols/<category>/<name>.typ`, using `shapes.typ`, `drop.typ` or `axial.typ` where they fit. `control/mixer.typ` is the smallest example.
2. Defaults in `src/styles.typ`, export in `src/lib.typ`.
3. `tests/<name>/test.typ`: one `#test({ … })` per variant.
4. A page in `docs/src/content/docs/symbols/<category>/`, listed in `docs/astro.config.mjs`.
5. An entry in `symbol-catalog.md`, then `python3 tests/skills/sync.py`. The skill tests fail without it.
6. The table in `README.md`.

## Docs

Pages are MDX in `docs/src/content/docs/`. Each diagram is its own file under `docs/snippets/`, compiled to `docs/public/diagrams/<name>.svg` and shown with `<Snippet name="<name>" />`. The name is the file name without its folder, so it must be unique across folders.

Examples import `/src/lib.typ` with `: *`, and show `@preview/cetz-power:0.2.0` only in text for users.

Link between pages without the base path (`/symbols/grid/bus/`); `astro.config.mjs` adds it. `docs.yml` publishes `main` to the root of the `gh-pages` branch, and `preview.yml` publishes each pull request to `preview/pr-<number>/` on the same branch.

## Skills

- `cetz-power-diagrams`: in its Markdown, a ```` ```typst ```` block is a complete example that the tests compile; a ```` ```typc ```` block is a fragment whose function names are checked.
- `oneline-diagram-annotator`: reads a diagram from an image. `scripts/annotate.py` is the command line; `topology.py` holds the data model shared by the other modules.

## Release

A push to `main` deploys the docs and updates a draft release from the labels of merged pull requests (`.github/release-drafter.yml`). It does not change `version` in `typst.toml`; do that by hand, along with the version in the README and docs.
