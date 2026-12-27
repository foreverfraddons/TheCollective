# Draws every picture of the shared base. Never edit the pictures by hand.
import math, os, sys
from PIL import Image, ImageDraw, ImageFilter
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
S = 8
def save(img, name): img.convert("RGBA").save(os.path.join(out, name + ".tga"))
def shape(w, h, fn):
    m = Image.new("L", (w * S, h * S), 0); fn(ImageDraw.Draw(m), S); m = m.resize((w, h), Image.LANCZOS)
    i = Image.new("RGBA", (w, h), (255, 255, 255, 0)); i.putalpha(m); return i
save(shape(32, 32, lambda d, s: d.rounded_rectangle((0, 0, 32*s-1, 32*s-1), 5*s, fill=255)), "round")
save(shape(32, 32, lambda d, s: d.rounded_rectangle((0, 0, 32*s-1, 32*s-1), 5*s, outline=255, width=s)), "edge")
save(shape(64, 64, lambda d, s: d.ellipse((2*s, 2*s, 62*s, 62*s), fill=255)), "dot")
save(shape(64, 64, lambda d, s: d.ellipse((2*s, 2*s, 62*s, 62*s), outline=255, width=4*s)), "ring")
save(shape(32, 32, lambda d, s: d.line([(4*s, 11*s), (16*s, 23*s), (28*s, 11*s)], fill=255, width=4*s, joint="curve")), "down")
def cross(d, s):
    d.line([(5*s, 5*s), (27*s, 27*s)], fill=255, width=4*s); d.line([(27*s, 5*s), (5*s, 27*s)], fill=255, width=4*s)
save(shape(32, 32, cross), "cross")
save(shape(32, 32, lambda d, s: d.line([(5*s, 17*s), (13*s, 25*s), (27*s, 8*s)], fill=255, width=4*s, joint="curve")), "tick")
save(shape(32, 32, lambda d, s: d.polygon([(16*s, 2*s), (30*s, 16*s), (16*s, 30*s), (2*s, 16*s)], fill=255)), "diamond")
save(shape(32, 32, lambda d, s: d.polygon([(8*s, 4*s), (26*s, 16*s), (8*s, 28*s)], fill=255)), "point")
def star(d, s):
    p = []
    for i in range(10):
        r = 15 if i % 2 == 0 else 6.5; a = -math.pi/2 + i*math.pi/5
        p.append((16*s + r*s*math.cos(a), 16*s + r*s*math.sin(a)))
    d.polygon(p, fill=255)
save(shape(32, 32, star), "star")
# a bar: hardly any shading, brighter at the top
b = Image.new("RGBA", (64, 32))
for y in range(32):
    v = int(255 - 38 * y / 31)
    for x in range(64): b.putpixel((x, y), (v, v, v, 255))
save(b, "bar")
# soft light, for glows
g = Image.new("L", (64, 64), 0); ImageDraw.Draw(g).ellipse((14, 14, 50, 50), fill=255); g = g.filter(ImageFilter.GaussianBlur(7))
i = Image.new("RGBA", (64, 64), (255, 255, 255, 0)); i.putalpha(g); save(i, "glow")
# soft edge round a square, for "ready"
g = Image.new("L", (64, 64), 0); ImageDraw.Draw(g).rounded_rectangle((9, 9, 54, 54), 7, outline=255, width=4); g = g.filter(ImageFilter.GaussianBlur(2.4)).point(lambda v: min(255, int(v*1.7)))
i = Image.new("RGBA", (64, 64), (255, 255, 255, 0)); i.putalpha(g); save(i, "halo")
# fades to nothing: left to right
f = Image.new("RGBA", (64, 8))
for x in range(64):
    for y in range(8): f.putpixel((x, y), (255, 255, 255, int(255 * (1 - x / 63) ** 1.5)))
save(f, "fade")
# the ground behind a preview: dusk hills, our own
w, h = 512, 128
gr = Image.new("RGB", (w, h)); d = ImageDraw.Draw(gr)
for y in range(h): d.line([(0, y), (w, y)], fill=(38 + y // 9, 42 + y // 7, 48 + y // 12))
for k, (base, amp, col) in enumerate([(70, 16, (40, 48, 50)), (88, 12, (34, 42, 38)), (106, 8, (30, 36, 28))]):
    pts = [(x, base - amp * math.sin(x / (47 + 13 * k) + k * 2) - amp * .4 * math.sin(x / 19 + k)) for x in range(0, w + 4, 4)]
    d.polygon(pts + [(w, h), (0, h)], fill=col)
save(gr.filter(ImageFilter.GaussianBlur(.6)), "ground")
# ---- roundness: every rounded thing in every step. rN filled, eN thin line, fN line of two; margins N+3 (textures of 32)
def rr(n, line=0):
    def fn(d, s):
        box = (0, 0, 32*s-1, 32*s-1)
        if n == 0: d.rectangle(box, fill=None if line else 255, outline=255 if line else None, width=line*s or 1)
        else: d.rounded_rectangle(box, n*s, fill=None if line else 255, outline=255 if line else None, width=line*s or 1)
    return shape(32, 32, fn)
for n in range(0, 13): save(rr(n), f"r{n}"); save(rr(n, 1), f"e{n}"); save(rr(n, 2), f"f{n}")
# caps: masks for one end of a bar. k = eighths of half its height. White everywhere else.
for k in range(1, 9):
    r = 32 * k / 16
    def cap(d, s, r=r): d.rounded_rectangle((0, 0, 64*s, 32*s-1), r*s, fill=255)
    m = Image.new("L", (64*S, 32*S), 0); cap(ImageDraw.Draw(m), S); m = m.crop((0, 0, 32*S, 32*S)).resize((32, 32), Image.LANCZOS)
    for name, im in (("L", m), ("R", m.transpose(Image.FLIP_LEFT_RIGHT)), ("T", m.transpose(Image.ROTATE_270)), ("B", m.transpose(Image.ROTATE_90))):
        i = Image.new("RGBA", (32, 32), (255, 255, 255, 0)); i.putalpha(im); save(i, f"c{name}{k}")
    save(shape(64, 64, lambda d, s, r=r: d.rounded_rectangle((0, 0, 64*s-1, 64*s-1), 2*r*s, fill=255)), f"q{k}")
