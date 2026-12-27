# The minimap's own pictures (The Collective). Never edit the pictures by hand.
import os
from PIL import Image, ImageDraw, ImageFilter
out = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "addons/TheCollective/Media"); S = 8
def save(n, fn, w=64):
    m = Image.new("L", (w * S, w * S), 0); fn(ImageDraw.Draw(m), S); m = m.resize((w, w), Image.LANCZOS)
    i = Image.new("RGBA", (w, w), (255, 255, 255, 0)); i.putalpha(m); i.save(f"{out}/{n}.tga")
def drawer(d, s):
    d.rounded_rectangle((6*s, 11*s, 58*s, 53*s), 5*s, outline=255, width=6*s); d.line([(6*s, 32*s), (58*s, 32*s)], fill=255, width=5*s)
    for y in (22, 43): d.line([(26*s, y*s), (38*s, y*s)], fill=255, width=5*s)
def mail(d, s): d.rounded_rectangle((5*s, 13*s, 59*s, 51*s), 4*s, outline=255, width=6*s); d.line([(8*s, 17*s), (32*s, 36*s), (56*s, 17*s)], fill=255, width=6*s, joint="curve")
def find(d, s): d.ellipse((8*s, 8*s, 42*s, 42*s), outline=255, width=7*s); d.line([(38*s, 38*s), (56*s, 56*s)], fill=255, width=8*s)
def moon(d, s): d.ellipse((8*s, 6*s, 58*s, 56*s), fill=255); d.ellipse((24*s, 0, 70*s, 46*s), fill=0)
def sun(d, s):
    import math
    d.ellipse((20*s, 20*s, 44*s, 44*s), fill=255)
    for i in range(8):
        a = i * math.pi / 4; d.line([(32*s + 18*s*math.cos(a), 32*s + 18*s*math.sin(a)), (32*s + 28*s*math.cos(a), 32*s + 28*s*math.sin(a))], fill=255, width=6*s)
for n, f in (("drawer", drawer), ("mail", mail), ("find", find), ("moon", moon), ("sun", sun)): save(n, f)
# the shape of the map in the corner: whole at the top and right, fading at the left and below
w = 256; i = Image.new("RGBA", (w, w)); e = lambda v: max(0, min(1, v)) ** 2 * (3 - 2 * max(0, min(1, v)))
for x in range(w):
    for y in range(w): i.putpixel((x, y), (255, 255, 255, int(255 * e((x - 2) / 58) * e((w - 3 - y) / 58))))
i.save(f"{out}/corner.tga")
# round corners in ten steps: maskN gives the map its shape, edgeN is the line on it (10 = a circle)
def shape(k, line):
    w, S2 = 256, 4; m = Image.new("L", (w * S2, w * S2), 0); d = ImageDraw.Draw(m); a = 1 * S2; r = (w / 2 - 1) * S2 * k / 10
    d.rounded_rectangle((a, a, w * S2 - a - 1, w * S2 - a - 1), r, fill=255)
    if line: t = 2.6 * S2; d.rounded_rectangle((a + t, a + t, w * S2 - a - 1 - t, w * S2 - a - 1 - t), max(0, r - t), fill=0)
    i = Image.new("RGBA", (w, w), (255, 255, 255, 0)); i.putalpha(m.resize((w, w), Image.LANCZOS)); i.save(f"{out}/{'edge' if line else 'mask'}{k}.tga")
for k in range(1, 11): shape(k, False); shape(k, True)
# the looks with bars round the map are rounded at their outside, the whole of it: shellN is that shape, lineN the line on it (radius 4.4 a step).
# cutXN: what of the map lies inside it when a corner reaches past a bar of 22 (f: at the top and the bottom, t: only at the top, s: with a strip of 28 at its left)
def outer(k, line):
    r = 4.4 * k; w = 64 if r <= 29 else 128; m = Image.new("L", (w * S, w * S), 0); d = ImageDraw.Draw(m)
    d.rounded_rectangle((0, 0, w * S - 1, w * S - 1), r * S, fill=None if line else 255, outline=255 if line else None, width=S)
    i = Image.new("RGBA", (w, w), (255, 255, 255, 0)); i.putalpha(m.resize((w, w), Image.LANCZOS)); i.save(f"{out}/{'line' if line else 'shell'}{k}.tga")
def cut(name, k, left, up, down):
    w, q, side = 128, 6, 198.0; m = Image.new("L", (w * q, w * q), 0); f = w * q / side; r = (4.4 * k + .6) * f
    ImageDraw.Draw(m).rounded_rectangle((-left * f, -up * f, w * q - 1, w * q - 1 + down * f), r, fill=255)
    i = Image.new("RGBA", (w, w), (255, 255, 255, 0)); i.putalpha(m.resize((w, w), Image.LANCZOS)); i.save(f"{out}/cut{name}{k}.tga")
for k in range(1, 11):
    outer(k, False); outer(k, True); cut("s", k, 28, 0, 22)
    if k > 5: cut("f", k, 0, 22, 22)
    if k == 6: cut("t", k, 0, 22, 54)
