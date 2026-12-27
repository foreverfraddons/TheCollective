"""hub.py out.png page[,page...] : pages of The Collective's window, two next to each other"""
import sys; sys.path.insert(0, __import__("os").path.dirname(__import__("os").path.abspath(__file__)))
from all import *; from PIL import Image
ims=[]
c = world(SCENE); c.lua.execute("T = NS.TheCollective; T.sv.global.done = true; W.Wait(1)")
for p in sys.argv[2].split(","):
    if p.startswith("@"): c.lua.execute(p[1:] + "; W.Wait(.3)"); box=(530,240,860,600)
    else: c.lua.execute(f"T.S.Open('{p}'); W.Wait(.3)"); box=(440,210,1040,660)
    draw(c, "/tmp/s.png", box); ims.append(Image.open("/tmp/s.png").copy())
W_=2; w,h=1050,670; s=Image.new("RGB",(w*W_,h*-(-len(ims)//W_)),(60,60,60))
for i,im in enumerate(ims): s.paste(im,(5+w*(i%W_),5+h*(i//W_)))
s.resize((s.width*3//4,s.height*3//4),Image.LANCZOS).save(sys.argv[1])
for e in errors(c)[:9]: print("ERR",e)
