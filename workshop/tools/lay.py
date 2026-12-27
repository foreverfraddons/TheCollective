import sys; sys.path.insert(0, __import__("os").path.dirname(__import__("os").path.abspath(__file__)))
from all import *; from PIL import Image
ims=[]
for l in sys.argv[2].split(","):
    c = world(SCENE + (sys.argv[4] if len(sys.argv)>4 else "")); c.lua.execute(f"T = NS.TheCollective; T.sv.global.done = true; W.Wait(1); T.S.UseLayout('{l}'); W.Wait(.5)"); 
    if ims==[]: c.lua.execute("for s,a in pairs(T.hub.addons) do if not a:Live() then print(s, 'not live', a.held) end end")
    c.lua.execute(sys.argv[3] if len(sys.argv)>3 else "W.Fight(true); W.Wait(.5)")
    draw(c,"/tmp/s.png",(0,0,1920,1080)); ims.append(Image.open("/tmp/s.png").copy())
    for e in errors(c)[:6]: print("ERR",l,e)
s=Image.new("RGB",(1920,1090*len(ims)))
for i,im in enumerate(ims): s.paste(im,(0,1090*i))
s.save(sys.argv[1])
