"""icon.py out.tga shape : draws an addon icon in copper"""
import sys, math
from PIL import Image, ImageDraw
S = 8
def make(out, fn, col=(224, 168, 127)):
    m = Image.new("L", (64 * S, 64 * S), 0); fn(ImageDraw.Draw(m), S); m = m.resize((64, 64), Image.LANCZOS)
    i = Image.new("RGBA", (64, 64), col + (0,)); i.putalpha(m); i.save(out)
def L(d, s, pts, w=5, f=255): d.line([(x * s, y * s) for x, y in pts], fill=f, width=int(w * s), joint="curve"); [d.ellipse(((x - w / 2) * s, (y - w / 2) * s, (x + w / 2) * s, (y + w / 2) * s), fill=f) for x, y in pts]
def B(d, s, x0, y0, x1, y1, r=5, f=255, o=None, w=4): d.rounded_rectangle((x0 * s, y0 * s, x1 * s, y1 * s), r * s, fill=f if o is None else None, outline=o, width=int(w * s))
def C(d, s, x, y, r, f=255, o=None, w=4): d.ellipse(((x - r) * s, (y - r) * s, (x + r) * s, (y + r) * s), fill=f if o is None else None, outline=o, width=int(w * s))
def star(d, s, x, y, r, f=255): d.polygon([((x + (r if i % 2 == 0 else r * .42) * math.sin(i * math.pi / 5)) * s, (y - (r if i % 2 == 0 else r * .42) * math.cos(i * math.pi / 5)) * s) for i in range(10)], fill=f)
SH = {
 "secondnature": lambda d, s: (C(d, s, 32, 32, 24, o=255, w=4.5), d.polygon([(36 * s, 12 * s), (20 * s, 35 * s), (31 * s, 35 * s), (27 * s, 52 * s), (45 * s, 27 * s), (34 * s, 27 * s)], fill=255)),
 "happydance": lambda d, s: (star(d, s, 32, 30, 20), C(d, s, 12, 14, 4), C(d, s, 53, 13, 3), C(d, s, 51, 50, 4), C(d, s, 13, 49, 3), L(d, s, [(27, 48), (24, 58)], 4), L(d, s, [(37, 48), (42, 57)], 4)),
 "goodhabits": lambda d, s: (B(d, s, 12, 8, 52, 56, 7, o=255, w=4.5), L(d, s, [(20, 23), (25, 28), (33, 18)], 4), L(d, s, [(20, 42), (25, 47), (33, 37)], 4), L(d, s, [(40, 24), (44, 24)], 4), L(d, s, [(40, 43), (44, 43)], 4)),
 "tidbits": lambda d, s: (B(d, s, 5, 24, 59, 40, 5, o=255, w=4), B(d, s, 11, 29, 21, 35, 2), B(d, s, 27, 29, 37, 35, 2), B(d, s, 43, 29, 53, 35, 2)),
 "anysecond": lambda d, s: (C(d, s, 32, 35, 21, o=255, w=5), L(d, s, [(32, 35), (32, 23)], 4.5), L(d, s, [(32, 35), (40, 39)], 4.5), B(d, s, 27, 5, 37, 11, 2)),
 "keyline": lambda d, s: (B(d, s, 7, 20, 27, 40, 5, o=255, w=4.5), B(d, s, 37, 20, 57, 40, 5, o=255, w=4.5), L(d, s, [(10, 49), (24, 49)], 4.5), L(d, s, [(40, 49), (54, 49)], 4.5)),
 "badidea": lambda d, s: (d.polygon([(32 * s, 6 * s), (60 * s, 56 * s), (4 * s, 56 * s)], fill=255), L(d, s, [(32, 24), (32, 39)], 5, 0), C(d, s, 32, 48, 3, 0)),
 "buddysystem": lambda d, s: (C(d, s, 22, 21, 10), C(d, s, 44, 25, 8), B(d, s, 6, 35, 38, 56, 10), B(d, s, 41, 37, 58, 55, 8)),
 "shelflife": lambda d, s: (B(d, s, 5, 42, 59, 49, 2), B(d, s, 11, 22, 24, 39, 3), B(d, s, 28, 14, 40, 39, 3), B(d, s, 44, 27, 54, 39, 3)),
 "stagename": lambda d, s: (d.pieslice((8 * s, 4 * s, 56 * s, 60 * s), 0, 180, fill=255), B(d, s, 8, 12, 56, 34, 4), C(d, s, 22, 26, 4.5, 0), C(d, s, 42, 26, 4.5, 0), d.arc((20 * s, 28 * s, 44 * s, 50 * s), 20, 160, fill=0, width=4 * s)),
 "convene": lambda d, s: (C(d, s, 32, 34, 20, o=255, w=4), C(d, s, 32, 34, 7), *[C(d, s, 32 + 20 * math.cos(a), 34 + 20 * math.sin(a), 6) for a in (-math.pi / 2, math.pi / 6, 5 * math.pi / 6)]),
 "blahblah": lambda d, s: (B(d, s, 7, 10, 57, 44, 9), d.polygon([(17 * s, 42 * s), (31 * s, 42 * s), (15 * s, 57 * s)], fill=255), L(d, s, [(18, 21), (45, 21)], 4, 0), L(d, s, [(18, 32), (36, 32)], 4, 0)),
 "freshpaint": lambda d, s: (B(d, s, 8, 8, 48, 24, 4), L(d, s, [(48, 16), (56, 16), (56, 32), (32, 32), (32, 38)], 4), B(d, s, 27, 38, 37, 58, 3)),
 "baseline": lambda d, s: (L(d, s, [(6, 46), (58, 46)], 5), d.polygon([(32 * s, 8 * s), (46 * s, 24 * s), (37 * s, 24 * s), (37 * s, 38 * s), (27 * s, 38 * s), (27 * s, 24 * s), (18 * s, 24 * s)], fill=255)),
 "everybodyin": lambda d, s: [B(d, s, 7 + 18 * x, 10 + 16 * y, 21 + 18 * x, 22 + 16 * y, 3) for x in range(3) for y in range(3)],
 "eyecontact": lambda d, s: (d.ellipse((4 * s, 14 * s, 60 * s, 50 * s), outline=255, width=int(4.5 * s)), C(d, s, 32, 32, 9)),
 "collective": lambda d, s: (C(d, s, 32, 32, 8), *[(C(d, s, 32 + 22 * math.cos(k * math.pi / 3), 32 + 22 * math.sin(k * math.pi / 3), 5.5), L(d, s, [(32, 32), (32 + 22 * math.cos(k * math.pi / 3), 32 + 22 * math.sin(k * math.pi / 3))], 2.5)) for k in range(6)]),
}
if __name__ == "__main__": make(sys.argv[1], SH[sys.argv[2]])
