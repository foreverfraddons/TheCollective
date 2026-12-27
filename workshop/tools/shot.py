"""Draws what the stand-in client would show, from the addon's own frames. usage: from shot import draw; draw(client, 'out.png', box=(l,b,w,h))"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw, ImageFont, ImageChops, ImageOps
from run import ROOT, Client
STRATA = ["WORLD", "BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP"]
LAYER = {"BACKGROUND": 0, "BORDER": 1, "ARTWORK": 2, "OVERLAY": 3, "HIGHLIGHT": 4}
_tex, _font = {}, {}
def tex(path, addon_root):
    path = str(path)
    if path not in _tex:
        rel = path.replace("\\", "/").split("Interface/AddOns/")[-1]
        f = f"{addon_root}/{rel}"
        im = None
        for e in ("", ".tga", ".png"):
            if os.path.isfile(f + e): im = Image.open(f + e).convert("RGBA"); break
        if im is None:      # a picture of the game: a plain stand-in tile
            n = sum(map(ord, path)) * 2654435761
            im = Image.new("RGBA", (32, 32), (60 + n % 120, 60 + (n >> 8) % 110, 70 + (n >> 16) % 110, 255))
            d = ImageDraw.Draw(im); d.rectangle((0, 0, 31, 31), outline=(20, 20, 20, 255)); d.ellipse((9, 9, 22, 22), fill=(230, 220, 190, 200))
        _tex[path] = im
    return _tex[path]
def font(name, size):
    b = "Bold" if "Bold" in str(name) else "Regular"
    k = (b, max(6, round(size)))
    if k not in _font: _font[k] = ImageFont.truetype(f"{ROOT}/media/Kit/Overpass-{b}.ttf", k[1], layout_engine=ImageFont.Layout.BASIC)
    return _font[k]
def tint(im, col, alpha):
    r, g, b, a = im.split()
    m = lambda ch, v: ch.point(lambda x: int(x * max(0, min(1, v))))
    return Image.merge("RGBA", (m(r, col[0]), m(g, col[1]), m(b, col[2]), m(a, col[3] * alpha)))
def draw(c, out, box=None, back=(24, 30, 34), addon_root=None):
    c.lua.execute("W.asTool = true")          # (the picture may know what an addon may not)
    lua = c.lua; addon_root = addon_root or f"{ROOT}/dist"
    l0, b0, w0, h0 = box or (0, 0, 1920, 1080)
    img = Image.new("RGBA", (int(w0), int(h0)), back + (255,))
    solve = lua.eval("function(o) local ok, l, b, w, h = pcall(W.solve, o); if ok and l then return l, b, w, h end end")
    frames = [f for f in lua.eval("W.frames").values()]
    order = []
    alpha_of = lua.eval("function(f) local a = 1; while f do a = a * f._alpha; f = f._parent end return a end")
    clip_of = lua.eval("""function(f) local o = {}; while f do if f._kind == 'ScrollFrame' or f._SetClipsChildren then o[#o + 1] = f end f = f._parent end return unpack(o) end""")
    for f in frames:
        if not f["IsVisible"](f): continue
        order.append((STRATA.index(f["GetFrameStrata"](f)), f["GetFrameLevel"](f) or 0, f["_id"], f))
    order.sort(key=lambda t: t[:3])
    def place(im, x, y, clips):
        nonlocal img
        if clips:
            m = Image.new("L", img.size, 0); cl, cb, cr, ct = -1e9, -1e9, 1e9, 1e9
            for (l, b, w, h) in clips: cl, cb, cr, ct = max(cl, l), max(cb, b), min(cr, l + w), min(ct, b + h)
            x0, y0, x1, y1 = cl - l0, h0 - (ct - b0), cr - l0, h0 - (cb - b0)
            if x1 <= x0 or y1 <= y0: return
            lay = Image.new("RGBA", img.size, (0, 0, 0, 0)); lay.paste(im, (x, y))
            ImageDraw.Draw(m).rectangle((round(x0), round(y0), round(x1) - 1, round(y1) - 1), fill=255)
            lay.putalpha(ImageChops.multiply(lay.getchannel("A"), m)); img.alpha_composite(lay)
        else:
            if x + im.width <= 0 or y + im.height <= 0: return
            if x < 0 or y < 0: im = im.crop((max(0, -x), max(0, -y), im.width, im.height)); x, y = max(0, x), max(0, y)
            if im.width and im.height and x < img.width and y < img.height: img.alpha_composite(im, (x, y))
    def masked(im, r, x, y):
        for m in (r["_masks"].values() if r["_masks"] else []):
            g = solve(m)
            if not g or not m["_tex"]: continue
            l, b, w, h = g; mm = tex(m["_tex"], addon_root).getchannel("A").resize((max(1, round(w)), max(1, round(h))), Image.BILINEAR)
            lay = Image.new("L", im.size, 255); lay.paste(mm, (round(l - l0) - x, round(h0 - (b + h - b0)) - y)); im.putalpha(ImageChops.multiply(im.getchannel("A"), lay))
        return im
    def region(r, a, clips):
        if not r["_shown"]: return
        got = solve(r)
        if not got: return
        l, b, w, h = got; s = r["GetEffectiveScale"](r)
        a = a * r["_alpha"]
        col = list(r["_color"].values()) if r["_color"] else [1, 1, 1, 1]
        x, y, W, H = round(l - l0), round(h0 - (b + h - b0)), max(1, round(w)), max(1, round(h))
        if r["_kind"] == "FontString":
            t = r["_text"]
            if not t or a <= 0: return
            f = font(r["_font"], r["_size"] * s)
            text(str(t), f, x, y, W, H, r["_jh"] or "CENTER", r["_jv"] or "MIDDLE", col, a, r["_flags"], clips, r["_wrap"] is not False and (r["_w"] > 0 or len(r["_pts"]) > 1), r["_max"], r["_w"] > 0 or len(r["_pts"]) > 1)
            return
        if w <= 0 or h <= 0: return
        if r["_flat"]:
            fc = list(r["_flat"].values()); 
            if r["_color"]: fc = [p * q for p, q in zip(fc, col)]
            im = Image.new("RGBA", (W, H), tuple(int(max(0, min(1, v)) * 255) for v in fc[:3]) + (int(fc[3] * a * 255),))
        elif r["_tex"]:
            t = tex(r["_tex"], addon_root)
            if r["_tc"] and len(r["_tc"]) >= 4 and len(r["_tc"]) < 8:
                q = list(r["_tc"].values()); lft, rgt, top, bot = q[:4]; flip = rgt < lft; vf = bot < top
                if flip: lft, rgt = rgt, lft
                if vf: top, bot = bot, top
                t = t.crop((round(lft * t.width), round(top * t.height), max(round(rgt * t.width), round(lft * t.width) + 1), max(round(bot * t.height), round(top * t.height) + 1)))
                if flip: t = ImageOps.mirror(t)
                if vf: t = ImageOps.flip(t)
            if r["_slice"]:
                m = min(int(r["_slice"][1]), W // 2, H // 2) or 1; n = int(r["_slice"][1])
                im = Image.new("RGBA", (W, H)); tw, th = t.size
                xs, ys = [(0, n, 0, m), (n, tw - n, m, W - m), (tw - n, tw, W - m, W)], [(0, n, 0, m), (n, th - n, m, H - m), (th - n, th, H - m, H)]
                for (sx0, sx1, dx0, dx1) in xs:
                    for (sy0, sy1, dy0, dy1) in ys:
                        if dx1 > dx0 and dy1 > dy0: im.paste(t.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.BILINEAR), (dx0, dy0))
            else: im = t.resize((W, H), Image.LANCZOS)
            if r["_rot"]: im = im.rotate(math.degrees(r["_rot"]), Image.BICUBIC)
            if r["_grey"]: g = im.convert("L"); im = Image.merge("RGBA", (g, g, g, im.getchannel("A")))
            im = tint(im, col, a)
        else: return
        place(masked(im, r, x, y), x, y, clips)
    def text(t, f, x, y, W, H, jh, jv, col, a, flags, clips, wrap, maxl, cut=False):
        import re
        base = tuple(int(max(0, min(1, v)) * 255) for v in col[:3])
        parts, cur = [], base
        for tok in re.split(r"(\|c[0-9a-fA-F]{8}|\|r|\n)", re.sub(r"\|T.*?\|t", "#", t)):
            if tok.startswith("|c"): cur = tuple(int(tok[4 + 2 * i:6 + 2 * i], 16) for i in range(3))
            elif tok == "|r": cur = base
            elif tok: parts += [(p, cur) for p in re.findall(r"\n|[^ \n]+ *| +", tok)]
        lines, line, lw = [], [], 0
        for p, cc in parts:
            if p == "\n": lines.append((line, lw)); line, lw = [], 0; continue
            pw = f.getlength(p)
            if wrap and line and lw + f.getlength(p.rstrip()) > W + 2: lines.append((line, lw)); line, lw = [], 0
            line.append((p, cc)); lw += pw
        lines.append((line, lw))
        if maxl: lines = lines[: int(maxl)]
        lh = f.size * 1.2; th = lh * len(lines)
        lay = Image.new("RGBA", img.size, (0, 0, 0, 0)); d = ImageDraw.Draw(lay)
        yy = y + (0 if jv == "TOP" else (H - th if jv == "BOTTOM" else (H - th) / 2))
        for ln, lw in lines:
            xx = x + (0 if jh == "LEFT" else (W - lw if jh == "RIGHT" else (W - lw) / 2)); n = 0
            for p, cc in ln:
                if cut and not wrap and xx - x + f.getlength(p.rstrip()) > W + 7 and W > 4:
                    while p and xx - x + f.getlength(p + "...") > W: p = p[:-1]
                    d.text((xx, yy + lh / 2), p + "...", font=f, fill=cc + (int(a * 255),), anchor="lm", stroke_width=1 if flags == "OUTLINE" else 0, stroke_fill=(0, 0, 0, int(a * 255))); break
                d.text((xx, yy + lh / 2), p, font=f, fill=cc + (int(a * 255),), anchor="lm", stroke_width=1 if flags == "OUTLINE" else 0, stroke_fill=(0, 0, 0, int(a * 255)))
                xx += f.getlength(p)
            yy += lh
        bb = lay.getbbox()
        if bb: place(lay.crop(bb), bb[0], bb[1], clips)
    for _, _, _, f in order:
        a = alpha_of(f)
        if a <= 0.001: continue
        cl = clip_of(f); cl = [] if cl is None else (list(cl) if isinstance(cl, tuple) else [cl])
        clips = [g for g in (solve(k) for k in cl) if g]
        regs = sorted(f["_regions"].values(), key=lambda r: (LAYER.get(r["_layer"], 2), r["_sub"] or 0, r["_id"]))
        done = False
        def fillbar():
            if f["_kind"] == "StatusBar" and f["_bartex"]:
                got = solve(f)
                if not got: return
                l, b, w, h = got; mn, mx, v = f["_min"] or 0, f["_maxv"] or 1, f["_value"] or 0
                fr = max(0, min(1, (v - mn) / ((mx - mn) or 1))); col = list(f["_color"].values()) if f["_color"] else [1, 1, 1, 1]
                if f["_orient"] == "VERTICAL": ww, hh = w, h * fr; xx, yb = l, b + (h - hh if f["_rev"] else 0)
                else: ww, hh = w * fr, h; xx, yb = l + (w - ww if f["_rev"] else 0), b
                if ww >= 1 and hh >= 1:
                    full = tex(f["_bartex"]["_tex"], addon_root); full = (full.rotate(90, expand=True) if f["_orient"] == "VERTICAL" and not f["curve"] else full).resize((max(round(w), 1), max(round(h), 1))); ox, oy = round(xx - l), round((b + h) - (yb + hh)); im = tint(full.crop((ox, oy, ox + round(ww), oy + round(hh))), col, a * f["_bartex"]["_alpha"]); px, py = round(xx - l0), round(h0 - (yb + hh - b0)); place(masked(im, f["_bartex"], px, py), px, py, clips)
            if f["_kind"] == "Cooldown" and f["_cd"] and f["_SetDrawSwipe"] is not False:
                got = solve(f); s0, d0 = f["_cd"][1], f["_cd"][2]; now = lua.eval("W.now")
                if got and d0 > 0:
                    l, b, w, h = got; fr = max(0, min(1, (now - s0) / d0)); W_, H_ = max(1, round(w)), max(1, round(h))
                    im = Image.new("RGBA", (W_, H_)); ImageDraw.Draw(im).pieslice((-W_, -H_, 2 * W_, 2 * H_), -90 + 360 * fr, 270, fill=(0, 0, 0, int(150 * a))); place(im, round(l - l0), round(h0 - (b + h - b0)), clips)
                    if not f["_SetHideCountdownNumbers"]:
                        rem = max(0, d0 - (now - s0)); t = f"{int(rem)}" if rem < 60 else f"{int(rem // 60)}m"
                        text(t, font("Bold", H_ * .42), round(l - l0), round(h0 - (b + h - b0)), W_, H_, "CENTER", "MIDDLE", [1, 1, 1, 1], a, "OUTLINE", clips, False, 1)
        for r in regs:
            if not done and LAYER.get(r["_layer"], 2) >= 2: fillbar(); done = True
            region(r, a, clips)
        if not done: fillbar()
        if f["_kind"] == "Slider" and f["_thumb"]: pass
        if f["_kind"] == "EditBox" and f["_text"]:
            got = solve(f)
            if got: l, b, w, h = got; text(str(f["_text"]), font("Regular", f["_size"] or 13), round(l - l0), round(h0 - (b + h - b0)), round(w), round(h), "LEFT", "MIDDLE", [1, 1, 1, 1], a, "", clips, False, 1)
        if f["_kind"] == "PlayerModel":
            got = solve(f)
            if got: l, b, w, h = got; im = Image.new("RGBA", (max(1, round(w)), max(1, round(h)))); ImageDraw.Draw(im).ellipse((im.width * .35, im.height * .1, im.width * .65, im.height * .35), fill=(200, 170, 140, 255)); ImageDraw.Draw(im).rounded_rectangle((im.width * .3, im.height * .36, im.width * .7, im.height * .95), 12, fill=(90, 110, 150, 255)); place(im, round(l - l0), round(h0 - (b + h - b0)), clips)
    img.convert("RGB").save(out); return out
