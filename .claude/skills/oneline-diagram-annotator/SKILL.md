---
name: oneline-diagram-annotator
description: >-
  Use when someone has an image of a single-line (one-line) electrical diagram, such
  as a power-system schematic, CIGRE or IEEE benchmark network, substation or feeder
  drawing, and wants it analysed, traced, digitised, labelled or annotated; wants to
  know where its buses, lines, switches or transformers are; wants a topology or
  netlist from it; or wants to redraw it as vector code and needs coordinates. Use it
  instead of estimating pixel positions by eye. Not for drawing a new diagram: that is
  cetz-power-diagrams.
---

# Reading single-line diagrams from an image

**The scripts measure, you read.** Shapes and positions come from the ink. What is
which node, and what connects to what, comes from you looking at the figure. Never
type a coordinate you have not measured or checked in the overlay.

## Setup

With [uv](https://docs.astral.sh/uv/) there is none; dependencies are installed on
the first run:

```bash
uv run scripts/annotate.py --help
```

Without uv, in this directory: `python3 -m venv .venv`, then
`.venv/bin/pip install -r requirements.txt`, and run `.venv/bin/python` instead of
`uv run`. Paths below are relative to this directory.

## Workflow

1. **Look at the image**, and at enlarged crops of its dense parts. Write down the
   number of buses, lines, transformers, loads and switches. You compare against
   this count in step 5.

2. **Draft.**

   ```bash
   uv run scripts/annotate.py detect figure.png -o net.json --overlay draft.png
   ```

   If it reports a tilt, run `deskew figure.png -o straight.png` first and continue
   with the straight image. Each `look at:` line is ink it could not name, with its
   pixel box. Each one is an element for step 3 or can be ignored on purpose.

3. **Correct `net.json`** (format: `references/network-file.md`). View `draft.png`
   next to the original and go through the reading rules below. `detect` names buses
   1, 2, 3…; give everything the name it has in the figure. It never finds:

   - switches, breakers, and lines interrupted by them;
   - dashed lines;
   - external grids, PV panels and other boxes;
   - text, so also names, lengths and impedances.

4. **Fit and measure.**

   ```bash
   uv run scripts/annotate.py refine figure.png net.json
   ```

   This moves every element onto the ink near it and prints how much of each lies on
   ink. Below 0.97, look at the spot: a wrong seed, a wrong corner, or a line that
   crosses a symbol. A `problem:` is a mistake in the file; fix it. When a bus grows
   into something next to it, set its ends by hand and use `--no-grow`.

5. **Check.**

   ```bash
   uv run scripts/annotate.py render figure.png net.json -o overlay.png
   uv run scripts/annotate.py netlist net.json
   ```

   Open the overlay and zoom in. Compare the counts with step 1, and the netlist with
   the figure, line by line. Ink under a line says nothing about whether it connects
   the right buses. A `?` is a connection that was not found.

6. **Deliver** what was asked: the overlay, `net.json`, the netlist (`--json` for a
   program), or a drawing:

   ```bash
   uv run scripts/annotate.py cetz net.json -o figure.typ
   ```

   The Typst file is a starting point with the right topology and positions. Continue
   with the `cetz-power-diagrams` skill, which sets the styles and the layout.

In a small or poor scan the buses and lines still come out, but arrows and circles
under some 12 pixels are missed, and a transformer may be read as one machine. Use the
largest version of the image there is, and rely on the count from step 1.

Thin or few buses: if `detect` finds none, or takes lines for buses, the weights are
too close. Add the buses by hand, roughly; `refine` places them exactly.

## Reading rules

The mistakes that are made every time.

**Buses**

1. Connections tap the inside of a bar, not its end. A tap on the very end is
   misread.
2. Check the orientation of every bus separately. A tall bar with lines entering from
   the sides is a vertical bus.
3. A bar runs on to its outermost load or device, often one end further than the
   lines suggest.
4. Thick bars are buses, thin ones are lines. In a dense figure the weight is the
   only reliable difference.
5. Where bars lie close together, place the bus by hand within a few pixels of the
   right one before `refine`. It keeps to the nearest band of ink, and cannot end up
   between two.

**Lines**

6. Most lines have corners: horizontal, diagonal, vertical, and mirrored on the other
   side. Follow the actual path, and don't draw one diagonal for it.
7. One line for each pair of buses. A feeder through five buses is four lines.
8. Draw every lead, to the point where it really lands: from a breaker up to the
   busbar, from a corner transformer to the side of a bus. Those at the top of the
   figure are forgotten most.

**Devices**

9. Read the whole chain at the top: source, HV bus, breaker or switch, transformer.
10. A transformer is a branch between two buses, not a line. It needs a lead or a bus
    on both sides.
11. A switch sits on the conductor itself, not beside it. Its blade leans `/` or `\`;
    leave `lean` out to have it read from the image, and check the overlay.
12. A machine connects through a short lead at the height of its centre. Include the
    lead.
13. Find all loads, and count them. Arrows point down, up and sideways, and are often
    coloured. A box with a chevron is a PV panel, other boxes are devices, a small
    double circle is a transformer to low voltage.
14. Loads may leave a bus with an elbow: sideways first, then down.
15. A load belongs to the bus where its arrow starts (`at`). Its tip is often closer
    to the next bus.

## Overlay

The colours don't depend on telling red from green: orange buses, magenta lines, teal
switches, violet transformers, blue machines, black loads, yellow taps. Keep them. Don't
repeat labels that are legible in the figure.
