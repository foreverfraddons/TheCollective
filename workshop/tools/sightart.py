import numpy as np
from PIL import Image, ImageDraw, ImageFilter
OUT='/home/claude/build/addons/SecondNature/Media/'
def save(a,n):
    a=np.clip(a,0,255).astype('uint8'); h,w=a.shape[:2]
    b=a[::-1][:,:,[2,1,0,3]].tobytes(); hd=bytes([0,0,2,0,0,0,0,0,0,0,0,0,w&255,w>>8,h&255,h>>8,32,8]); open(OUT+n+'.tga','wb').write(hd+b)
def white(alpha): h,w=alpha.shape; o=np.full((h,w,4),255.); o[...,3]=alpha*255; return o
N=256; y,x=np.mgrid[0:N,0:N]; r=np.hypot(x-127.5,y-127.5)/127.5; ang=np.arctan2(y-127.5,x-127.5)
line=np.clip(1-np.abs(r-.93)/.022,0,1)**.7; glow=np.exp(-((r-.93)/.045)**2)*.45
save(white(np.clip(line+glow,0,1)*(r<1)),'sring')
dash=(np.cos(ang*36)>-.1)*1.; save(white(np.clip(1-np.abs(r-.955)/.014,0,1)*dash),'sdash')
save(white(np.clip((.93-r)/.03,0,1)*(.35+.65*np.clip(r/.93,0,1)**2)),'sdisc')
d=np.minimum(np.minimum(x,N-1-x),np.minimum(y,N-1-y))/127.5; save(white(np.clip(1-d/.42,0,1)**2.2),'sedge')
S=8
for i,o in enumerate((.14,.62,1.)):
    im=Image.new('RGBA',(64*S,64*S),(255,255,255,0)); g=ImageDraw.Draw(im); pts=[]
    f=lambda t:32+(-1+2*t)*27
    top=[(f(t)*S,(32-19*o*np.sin(np.pi*t)**.85)*S) for t in np.linspace(0,1,80)]; bot=[(f(t)*S,(32+19*o*np.sin(np.pi*t)**.85)*S) for t in np.linspace(1,0,80)]
    p=top+bot; g.polygon(p,fill=(0,0,0,215)); g.line(p+p[:3],fill=(0,0,0,255),width=int(9*S),joint='curve'); g.polygon(p,fill=(10,10,10,225)); g.line(p+p[:3],fill=(255,255,255,255),width=int(4.4*S),joint='curve')
    if o>.3: q=9.5*(.55+.45*o); g.ellipse([(32-q)*S,(32-q)*S,(32+q)*S,(32+q)*S],fill=(255,255,255,255)); g.ellipse([(32-q*.42)*S,(32-q*.42)*S,(32+q*.42)*S,(32+q*.42)*S],fill=(0,0,0,255))
    a=np.asarray(im.resize((64,64),Image.LANCZOS)).astype(float); save(a,'seye%d'%i)
# the ring under an enemy, in the manner of the game's own: a thin bright line, a fainter one just inside, colour that thins out to the middle. Behind his legs (the far side, in the middle) it fades: we can only draw on top of him
legs=1-np.exp(-((x-127.5)/127.5/.30)**4)*np.clip((127.5-y)/127.5/.10+.5,0,1)*.9
o=np.clip(1-np.abs(r-.93)/.026,0,1)**.6; i=np.clip(1-np.abs(r-.85)/.014,0,1)**.8*.5; bloom=np.exp(-((r-.93)/.05)**2)*.4
save(white(np.clip(np.maximum(o,i)+bloom*(1-o),0,1)*(r<1)*legs),'sgline')
save(white(np.clip((.93-r)/.02,0,1)*np.clip((r-.30)/.6,0,1)**1.3*legs),'sgfill')
