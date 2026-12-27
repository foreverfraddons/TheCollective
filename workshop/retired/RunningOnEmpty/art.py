import math, os, sys
from PIL import Image, ImageDraw
out = sys.argv[1]; os.makedirs(out, exist_ok=True); S = 4
def arc(name, right, thick):
    w, h = 64, 256; m = Image.new("L", (w * S, h * S), 0); d = ImageDraw.Draw(m)
    R = 300 * S; cy = h * S / 2; pts_o, pts_i = [], []
    for i in range(101):
        y = (i / 100 - .5) * (h - 8) * S
        x = R - math.sqrt(R * R - y * y)
        pts_o.append((x + 3 * S, cy + y)); pts_i.append((x + (3 + thick) * S, cy + y))
    d.polygon(pts_o + pts_i[::-1], fill=255); m = m.resize((w, h), Image.LANCZOS)
    if right: m = m.transpose(Image.FLIP_LEFT_RIGHT)
    i = Image.new("RGBA", (w, h), (255, 255, 255, 0)); i.putalpha(m); i.save(f"{out}/{name}.tga")
arc("arcL", False, 20); arc("arcR", True, 20); arc("thinL", False, 9); arc("thinR", True, 9)
m = Image.new("L", (64 * 8, 64 * 8), 0); d = ImageDraw.Draw(m)
d.rounded_rectangle((3*64+32, 40, 4*64+32, 100), 20, fill=255); d.rounded_rectangle((120, 90, 392, 470), 60, outline=255, width=34); d.rounded_rectangle((170, 330, 342, 425), 22, fill=255)
m = m.resize((64, 64), Image.LANCZOS); i = Image.new("RGBA", (64, 64), (0, 0, 0, 0)); col = Image.new("RGBA", (64, 64), (224, 168, 127, 255)); i.paste(col, (0, 0), m); i.save(f"{out}/icon.tga")
