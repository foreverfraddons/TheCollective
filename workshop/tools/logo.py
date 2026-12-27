"""logo.py out.tga : the wide name of The Collective, for the Layout Editor (512 x 128)"""
import sys, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
S = 4; W, H = 512, 128
im = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
cu, go, cr = (224, 168, 127, 255), (240, 192, 96, 255), (236, 220, 200, 255)
F = "/usr/share/fonts/truetype/dejavu/"
cx, cy = 62 * S, 58 * S
d.ellipse((cx - 44 * S, cy - 44 * S, cx + 44 * S, cy + 44 * S), fill=go); d.ellipse((cx - 40 * S, cy - 40 * S, cx + 40 * S, cy + 40 * S), fill=(43, 32, 26, 255)); d.ellipse((cx - 36 * S, cy - 36 * S, cx + 36 * S, cy + 36 * S), outline=(224, 168, 127, 110), width=S)
for k in range(6):
    a = k * math.pi / 3 - math.pi / 2; x, y = cx + 23 * S * math.cos(a), cy + 23 * S * math.sin(a)
    d.line((cx, cy, x, y), fill=cu, width=int(2.4 * S)); c = go if k % 2 == 0 else cu; d.ellipse((x - 5.5 * S, y - 5.5 * S, x + 5.5 * S, y + 5.5 * S), fill=c)
d.ellipse((cx - 8.5 * S, cy - 8.5 * S, cx + 8.5 * S, cy + 8.5 * S), fill=cr)
f = ImageFont.truetype(F + "DejaVuSerif-Bold.ttf", 47 * S); g = ImageFont.truetype(F + "DejaVuSans-Oblique.ttf", 17 * S)
t = Image.new("RGBA", im.size, (0, 0, 0, 0)); q = ImageDraw.Draw(t)
x = 122 * S; q.text((x, 18 * S), "The ", font=ImageFont.truetype(F + "DejaVuSerif-Bold.ttf", 34 * S), fill=cu)
def word(y, parts, font, x):
    for s, c in parts: q.text((x, y), s, font=font, fill=c); x += q.textlength(s, font=font)
    return x
q.rectangle((0, 0, *t.size), fill=(0, 0, 0, 0))
w = q.textlength("The Collective", font=f); k = min(1, 376 * S / w); f = ImageFont.truetype(F + "DejaVuSerif-Bold.ttf", int(47 * S * k))
end = word(30 * S, [("The ", cu), ("Collective", go)], f, x)
tl = "layout editor  -  every addon, one screen"; q.text((x + (end - x - q.textlength(tl, font=g)) / 2, 84 * S), tl, font=g, fill=(220, 200, 178, 255))
sh = Image.new("RGBA", im.size, (0, 0, 0, 0)); sh.paste((0, 0, 0, 200), (int(1.5 * S), int(2 * S)), t.getchannel("A")); sh = sh.filter(ImageFilter.GaussianBlur(1.6 * S))
im = Image.alpha_composite(Image.alpha_composite(sh, im), t); im.resize((W, H), Image.LANCZOS).save(sys.argv[1])
