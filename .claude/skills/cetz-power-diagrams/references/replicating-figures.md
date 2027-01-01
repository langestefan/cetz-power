# Redrawing a published figure

Measure the buses, then build the rest from them. Measuring every line and load
as well copies the original's inaccuracies and gives coordinates nobody can edit.

## 1. Measure

With the `oneline-diagram-annotator` skill, which fits buses and circles to the
ink. Its `cetz` command writes a starting point for this step: pixel map, buses,
lines, transformers and loads.

By eye, overlay a grid on the image and read off for each bus its centre, length
and orientation in pixels. Also note the image height.

## 2. Map pixels to the canvas

Image y points down, canvas y up. `pixel-map` converts, and its scale is the one
number that compresses the whole figure (rule 13).

```typst
#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)

#diagram(length: 1cm, {
  let s = 0.017 // cm per pixel
  let P = pixel-map(s, height: 489) // height of the image

  for (n, x, y, length) in (
    ("5", 319.5, 104, 48),
    ("6", 418, 104, 48),
    ("4", 369.75, 159, 48),
  ) {
    bus("b" + n, P(x, y), length: length * s, label: (content: n, side: "east"))
  }

  // From here on: names, no pixels.
  elbow(bus-frac("b5", 0.83), bus-frac("b4", 0.13), corner: "v", stub: 0.2)
  elbow(bus-frac("b6", 0.17), bus-frac("b4", 0.87), corner: "v", stub: 0.2)
  load("l5", "b5")
})
```

Start at a scale that makes the shortest bus about 0.8 units long.

## 3. Improve on the measurement

The figure's topology is the specification; its exact geometry is not. Correct:

- buses a few pixels out of line: give them the same coordinate;
- almost symmetric parts: make them symmetric (rule 7);
- connections at a slant or on a tip: `link`, `bus-at` (rules 2 and 4);
- uneven spacing in a row: one pitch (rule 16).

## 4. Compare

Render at the size of the original and look at the two side by side:

```bash
typst compile --root . figure.typ new.png --ppi 200
magick original.png new.png -resize x900 +append compare.png
```

Compare the proportions first: a box relative to the text in it. If everything is larger
than in the original, lower `diagram(length: …)` by that factor.

Then count, and judge the layout last. Buses, lines, transformers, loads and open
switches must match the original in number and in what they connect. A missing
line is a worse mistake than a crooked one. Then go through the check at the end
of `design-rules.md`.

## Example

`assets/recipe-ieee9-dvpp.typ` was made this way: eighteen measured buses and
three machines, and everything else derived from them.
