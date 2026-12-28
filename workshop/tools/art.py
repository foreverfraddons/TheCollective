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

# lines round a bar with its own roundness, for corners past 12 (64, margins N+1)
def big(n, line):
    return shape(64, 64, lambda d, s: d.rounded_rectangle((0, 0, 64*s-1, 64*s-1), n*s, outline=255, width=line*s))
# ---- textures for bars (only for addons that have bars). Shades of grey: the bar gives the colour
import random
random.seed(4)
bars = os.path.join(os.path.dirname(out.rstrip("/")), "Bars"); os.makedirs(bars, exist_ok=True)
W, H = 256, 32
def tex(name, fn):
    i = Image.new("RGBA", (W, H)); px = i.load()
    for y in range(H):
        for x in range(W): v = max(0, min(255, int(fn(x, y / (H - 1))))); px[x, y] = (v, v, v, 255)
    i.save(os.path.join(bars, name + ".tga"))
tex("glass", lambda x, v: 255 - 60 * v if v < .48 else 168 + 40 * (v - .48) / .52)
tex("shine", lambda x, v: 150 + 105 * math.exp(-((v - .3) / .17) ** 2) - 30 * v)
tex("lit", lambda x, v: 255 if v < .07 else 235 - 200 * (v - .07) if v < .16 else 205 - 30 * v if v < .9 else 130)
streak = [[random.gauss(0, 1) for _ in range(W)] for _ in range(H)]
for r in streak:
    a = r[0]
    for x in range(W): a = a * .93 + r[x] * .37; r[x] = a
tex("brushed", lambda x, v: 214 - 24 * v + 20 * streak[int(round(v * (H - 1)))][x])
spots = [[random.random() for _ in range(W // 2)] for _ in range(H // 2)]
tex("grain", lambda x, v: 222 - 28 * v - 58 * spots[int(round(v * (H - 1))) // 2][x // 2] ** 2)
tex("stripes", lambda x, v: (236 if ((x + v * (H - 1)) % 16) < 8 else 188) - 26 * v)
tex("blocks", lambda x, v: 92 if x % 16 >= 14 else 244 - 44 * v)
# matte: nearly even, with very soft clouds in it
mr = random.Random(9); mc = Image.new("L", (16, 5)); mc.putdata([mr.randrange(256) for _ in range(80)]); mc = mc.resize((W, H), Image.BICUBIC); mp = mc.load()
tex("matte", lambda x, v: 245 + 10 * mp[x, int(round(v * (H - 1)))] / 255)
g = Image.new("L", (64, 64), 0); ImageDraw.Draw(g).rounded_rectangle((12, 12, 51, 51), 7, outline=255, width=4); g = g.filter(ImageFilter.GaussianBlur(4)).point(lambda v: min(255, int(v * 2.4)))
i = Image.new("RGBA", (64, 64), (255, 255, 255, 0)); i.putalpha(g); i.save(os.path.join(bars, "soft.tga"))
for n in (14, 16, 18, 20, 22, 26, 30): big(n, 1).save(os.path.join(bars, f"e{n}.tga"))
