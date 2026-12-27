"""sheet.py out.png Addon:look:tab[:lua-before] ... : one window each, side by side, small"""
import sys; sys.path.insert(0, __import__("os").path.dirname(__import__("os").path.abspath(__file__)))
from run import *; from shot import draw
from PIL import Image
ims = []
for a in sys.argv[2:]:
    n, look, tab, *pre = a.split(":", 3)
    c = Client(); c.load(n, pre[0] if pre else ""); c.start()
    c.lua.execute(f"A = NS['{n}']; A.db.on = true; A:Switch(); A:ToggleWindow(); W.Wait(.2); local w = A.window; w:ClearAllPoints(); w:SetPoint('CENTER'); if '{look}' ~= '' then A:UseLook('{look}') end; A.window.body.collectivePage:Open({tab}); W.Wait(.3)")
    draw(c, "/tmp/s.png", (560, 260, 800, 560)); ims.append(Image.open("/tmp/s.png").copy())
    for e in errors(c): print("ERR", n, e)
W_ = 2; s = Image.new("RGB", (810 * W_, 570 * -(-len(ims) // W_)), (60, 60, 60))
for i, im in enumerate(ims): s.paste(im, (5 + 810 * (i % W_), 5 + 570 * (i // W_)))
s.resize((s.width * 3 // 4, s.height * 3 // 4), Image.LANCZOS).save(sys.argv[1])
