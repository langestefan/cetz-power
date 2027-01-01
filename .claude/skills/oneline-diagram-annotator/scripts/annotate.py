# /// script
# requires-python = ">=3.10"
# dependencies = ["numpy", "scipy", "Pillow>=10.1"]
# ///
"""Turn the image of a single-line diagram into data.

    annotate.py deskew  scan.png -o straight.png
    annotate.py detect  figure.png -o net.json [--overlay draft.png]
    annotate.py refine  figure.png net.json [-o better.json] [--no-grow]
    annotate.py render  figure.png net.json -o overlay.png
    annotate.py netlist net.json [--json]
    annotate.py cetz    net.json -o figure.typ
"""

from __future__ import annotations

import argparse
import json
import sys

from PIL import Image

import topology
from detect import detect
from export import cetz, netlist, netlist_text
from geometry import read_ink, skew
from refine import refine, report
from render import render


def say_problems(topo):
    for problem in topo.check():
        print(f"problem: {problem}")


def run_deskew(args):
    image, ink = read_ink(args.image)
    angle = skew(ink)
    image.rotate(-angle, Image.BICUBIC, expand=True, fillcolor="white").save(args.output)
    print(f"turned by {-angle} degrees: {args.output}")


def run_detect(args):
    image, ink = read_ink(args.image)
    angle = skew(ink)
    if abs(angle) > 0.3:
        print(f"note: the image is turned by about {angle} degrees; run deskew first")
    if args.region:
        x0, y0, x1, y1 = args.region
        keep = ink[y0:y1, x0:x1].copy()
        ink[:] = False
        ink[y0:y1, x0:x1] = keep
    topo, notes = detect(image, ink, min_bus=args.min_bus, rmax=args.rmax)
    topology.save(topo, args.output)
    print(f"{args.output}: " + ", ".join(
        f"{len(getattr(topo, k))} {k}" for k in ("buses", "lines", "transformers", "machines", "loads")))
    for note in notes:
        print(f"look at: {note}")
    say_problems(topo)
    if args.overlay:
        render(image, ink, topo, args.overlay)


def run_refine(args):
    _, ink = read_ink(args.image)
    topo = topology.load(args.net)
    before = {name: c for c, name in report(ink, topo)}
    refine(ink, topo, window=args.window, grow=not args.no_grow)
    rows = report(ink, topo)
    print("on ink, worst first (before -> after):")
    for c, name in rows:
        if c < 0.97 or args.all:
            print(f"  {before[name]:.2f} -> {c:.2f}  {name}")
    print(f"  {sum(c >= 0.97 for c, _ in rows)} of {len(rows)} elements at 0.97 or better")
    say_problems(topo)
    topology.save(topo, args.output or args.net)


def run_render(args):
    image, ink = read_ink(args.image)
    topo = topology.load(args.net)
    if tuple(topo.size) != image.size:
        sys.exit(f"{args.net} describes an image of {topo.size}, this one is {image.size}")
    render(image, ink, topo, args.output)


def run_netlist(args):
    net = netlist(topology.load(args.net))
    print(json.dumps(net, indent=2, ensure_ascii=False) if args.json else netlist_text(net))


def run_cetz(args):
    topo = topology.load(args.net)
    with open(args.output, "w", encoding="utf-8") as out:
        out.write(cetz(topo, scale=args.scale, package=args.package))
    say_problems(topo)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    commands = parser.add_subparsers(required=True, metavar="command")

    def command(name, run, help, image=True, net=True, output=True):
        c = commands.add_parser(name, help=help)
        c.set_defaults(run=run)
        if image:
            c.add_argument("image")
        if net:
            c.add_argument("net", help="network file (JSON)")
        if output:
            c.add_argument("-o", "--output", required=output == "required")
        return c

    command("deskew", run_deskew, "turn a tilted scan upright", net=False, output="required")
    c = command("detect", run_detect, "draft a network from an image", net=False, output="required")
    c.add_argument("--overlay", help="also draw the draft over the image")
    c.add_argument("--region", type=int, nargs=4, metavar=("X0", "Y0", "X1", "Y1"))
    c.add_argument("--min-bus", type=int, default=20, help="shortest bus in pixels (20)")
    c.add_argument("--rmax", type=int, default=40, help="largest circle radius in pixels (40)")
    c = command("refine", run_refine, "fit a network to the ink and measure it")
    c.add_argument("--no-grow", action="store_true", help="keep the bus lengths")
    c.add_argument("--window", type=int, default=8, help="largest correction in pixels (8)")
    c.add_argument("--all", action="store_true", help="list every element")
    command("render", run_render, "draw a network over the image", output="required")
    c = command("netlist", run_netlist, "list what connects to what", image=False, output=False)
    c.add_argument("--json", action="store_true")
    c = command("cetz", run_cetz, "write a cetz-power diagram", image=False, output="required")
    c.add_argument("--scale", type=float, help="cm per pixel")
    c.add_argument("--package", default="/src/lib.typ", help='import, e.g. "@local/cetz-power:0.2.0"')
    args = parser.parse_args(argv)
    args.run(args)


if __name__ == "__main__":
    main()
