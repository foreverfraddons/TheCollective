import math, os, sys
from PIL import Image, ImageDraw
out = sys.argv[1]; S = 8
def m(name, fn, edge=True):
    for kind in (("", "_edge") if edge else ("",)):
        i = Image.new("L", (64 * S, 64 * S), 0); fn(ImageDraw.Draw(i), S, kind == ""); i = i.resize((64, 64), Image.LANCZOS)
        r = Image.new("RGBA", (64, 64), (255, 255, 255, 0)); r.putalpha(i); r.save(f"{out}/{name}{kind}.tga")
def poly(p): return lambda d, s, f: d.polygon([(x * s, y * s) for x, y in p], fill=255) if f else d.line([(x * s, y * s) for x, y in p + p[:2]], fill=255, width=3 * s, joint="curve")
m("square", lambda d, s, f: d.rectangle((0, 0, 64 * s, 64 * s), fill=255) if f else d.rectangle((0, 0, 64 * s - 1, 64 * s - 1), outline=255, width=2 * s))
m("rounded", lambda d, s, f: d.rounded_rectangle((0, 0, 64 * s - 1, 64 * s - 1), 13 * s, fill=255 if f else None, outline=255, width=2 * s))
m("circle", lambda d, s, f: d.ellipse((1 * s, 1 * s, 63 * s, 63 * s), fill=255 if f else None, outline=255, width=3 * s))
m("six", poly([(32, 1), (61, 17), (61, 47), (32, 63), (3, 47), (3, 17)]))
m("cut", poly([(13, 1), (51, 1), (63, 13), (63, 51), (51, 63), (13, 63), (1, 51), (1, 13)]))
