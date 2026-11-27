# sheet.py t0 t1 step cols out [crop x0 y0 x1 y1 in game px]  (frames from v1f, game coords)
import sys
from PIL import Image, ImageDraw
t0,t1,step,cols,out=float(sys.argv[1]),float(sys.argv[2]),float(sys.argv[3]),int(sys.argv[4]),sys.argv[5]
crop=[int(v) for v in sys.argv[6:10]] if len(sys.argv)>9 else [0,0,640,480]
src=sys.argv[10] if len(sys.argv)>10 else 'v1f'
w,h=crop[2]-crop[0],crop[3]-crop[1]
sc=min(1.0, 1920/(cols*w))
W,H=int(w*sc),int(h*sc)
ts=[];t=t0
while t<=t1+1e-6: ts.append(t); t+=step
rows=(len(ts)+cols-1)//cols
o=Image.new('RGB',(cols*W,rows*H)); d=ImageDraw.Draw(o)
for i,t in enumerate(ts):
    im=Image.open('%s/%05d.jpg'%(src,int(round(t*30))+1)).resize((640,480),Image.NEAREST).crop(crop).resize((W,H),Image.NEAREST)
    x,y=(i%cols)*W,(i//cols)*H; o.paste(im,(x,y)); d.text((x+2,y+2),'%.2f'%t,fill=(255,255,0))
o.save(out); print(o.size)
