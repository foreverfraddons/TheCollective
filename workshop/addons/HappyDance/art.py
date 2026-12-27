import math, os, sys
from PIL import Image, ImageDraw, ImageFilter
out = sys.argv[1]; os.makedirs(out, exist_ok=True); S = 6
def rgba(w, h): return Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
# mirror ball
im = rgba(128, 128); d = ImageDraw.Draw(im); R = 58 * S; c = 64 * S
for i in range(-6, 7):
    for j in range(-6, 7):
        a, b = i / 7 * math.pi / 2, j / 7 * math.pi / 2
        x, y = math.sin(a) * math.cos(b), math.sin(b)
        w, h = math.cos(a) * math.cos(b) * .19, math.cos(b) * .19
        if x * x + y * y < .98:
            v = int(120 + 110 * ((i * 7 + j * 13) % 5) / 4); d.rectangle((c + (x - w / 2) * R, c + (y - h / 2) * R, c + (x + w / 2) * R, c + (y + h / 2) * R), fill=(v, min(255, v + 8), min(255, v + 22), 255))
im.resize((128, 128), Image.LANCZOS).save(f"{out}/ball.tga")
# a beam of light, soft
g = Image.new("L", (64, 256), 0); ImageDraw.Draw(g).polygon([(29, 0), (35, 0), (62, 255), (2, 255)], fill=255); g = g.filter(ImageFilter.GaussianBlur(5))
for y in range(256):
    for x in range(64): g.putpixel((x, y), int(g.getpixel((x, y)) * (1 - y / 255) ** .8 * .8))
i = Image.new("RGBA", (64, 256), (255, 255, 255, 0)); i.putalpha(g); i.save(f"{out}/beam.tga")
# cloth
im = rgba(256, 64); d = ImageDraw.Draw(im)
d.polygon([(0, 14*S), (40*S, 14*S), (40*S, 60*S), (0, 60*S), (14*S, 37*S)], fill=(150, 96, 62, 255)); d.polygon([(256*S, 14*S), (216*S, 14*S), (216*S, 60*S), (256*S, 60*S), (242*S, 37*S)], fill=(150, 96, 62, 255))
d.rectangle((26*S, 4*S, 230*S, 50*S), fill=(196, 134, 92, 255)); d.rectangle((26*S, 8*S, 230*S, 10*S), fill=(240, 192, 96, 255)); d.rectangle((26*S, 44*S, 230*S, 46*S), fill=(240, 192, 96, 255))
im.resize((256, 64), Image.LANCZOS).save(f"{out}/cloth.tga")
# legs and arms for the thing you won
im = rgba(128, 128); d = ImageDraw.Draw(im); k = (60, 44, 34, 255)
for p in ([(48, 92), (44, 108), (36, 114)], [(80, 92), (84, 106), (94, 110)], [(30, 62), (14, 50), (16, 34)], [(98, 62), (114, 66), (120, 52)]):
    d.line([(x * S, y * S) for x, y in p], fill=k, width=7 * S, joint="curve")
    for x, y in p: d.ellipse(((x - 3.5) * S, (y - 3.5) * S, (x + 3.5) * S, (y + 3.5) * S), fill=k)
d.rounded_rectangle((24*S, 110*S, 42*S, 120*S), 4*S, fill=(196, 74, 60, 255)); d.rounded_rectangle((86*S, 106*S, 104*S, 116*S), 4*S, fill=(196, 74, 60, 255))
im.resize((128, 128), Image.LANCZOS).save(f"{out}/limbs.tga")
