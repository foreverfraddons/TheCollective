"""look.py Addon out.png [class] : the settings window (each look) and the screen in a fight, in one picture"""
import sys; sys.path.insert(0, __import__("os").path.dirname(__import__("os").path.abspath(__file__)))
from run import *; from shot import draw
from PIL import Image
a, out = sys.argv[1], sys.argv[2]; pre = sys.argv[3] if len(sys.argv) > 3 else ""
c = Client(); c.load(a, pre); c.start(); c.lua.execute(f"A = NS['{a}']; A.db.on = true; A:Switch(); A:ToggleWindow(); W.Wait(.2)")
n = len(list(c.lua.eval("A.cfg.looks").values())); ims = []
import os; own = f"{ROOT}/addons/{a}/scene.lua"
if os.path.exists(own): c.lua.execute(open(own).read())
tabs = len(list(c.lua.eval("A.window.body.collectivePage.tabs").values()))
box = (560, 260, 800, 560)
def snap():
    f = f"/tmp/s{len(ims)}.png"; draw(c, f, box); ims.append(Image.open(f).copy())
c.lua.execute("local w = A.window; w:ClearAllPoints(); w:SetPoint('CENTER')")
only = [int(x) for x in sys.argv[4].split(",")] if len(sys.argv) > 4 else None
steps = [x for x in sys.argv[5].split("@@")] if len(sys.argv) > 5 else []
for st in steps: c.lua.execute(st + "; W.Wait(.2)"); snap()
for i in (only if only is not None else range(max(tabs - 1, n))):
    if i < n: c.lua.execute(f"A:UseLook(A.cfg.looks[{i+1}].id)")
    if i < tabs: c.lua.execute(f"A.window.body.collectivePage:Open({i+1})")
    c.lua.execute("W.Wait(.2)"); snap()
W = 2; H = -(-len(ims) // W); s = Image.new("RGB", (810 * W, 570 * H), (60, 60, 60))
for i, im in enumerate(ims): s.paste(im, (5 + 810 * (i % W), 5 + 570 * (i // W)))
s.resize((s.width * 3 // 4, s.height * 3 // 4), Image.LANCZOS).save(out)
for e in errors(c): print("ERR", e)
