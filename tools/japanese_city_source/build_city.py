import math, random, json, struct, os, sys, hashlib
from pathlib import Path
from collections import defaultdict
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter, zoom
R=random.Random(14729); rng=np.random.default_rng(14729)
ROOT=Path(__file__).resolve().parents[1]; A=ROOT/'Maps'/'JapaneseCity'; T=A/'Textures'; G=A/'Chunks'; P=A/'Prefabs'
for p in (T,G,P): p.mkdir(parents=True,exist_ok=True)
M={}; buckets=defaultdict(lambda:defaultdict(lambda:[[],[],[],[]])); coll=[]; landmarks=[]; counts=defaultdict(int)
FONT='/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc'
def noise(n,k):
 a=rng.random((k,k)).astype('f'); a=zoom(a,n/k,order=1)[:n,:n]; return (a-a.mean())/(a.std()+1e-5)
def tex(name,col,rough,metal,kind='stone',n=1024):
 if os.environ.get("REUSE_TEXTURES") and (T/f"{name}_normal.png").exists():
  M[name]={"texture":name,"rough":rough,"metal":metal,"col":col,"scale":4 if kind in ("stone","road","soil") else 2};return
 coarse=noise(n,15); medium=noise(n,67); fine=rng.normal(0,1,(n,n)).astype('f'); micro=noise(n,180)
 field=coarse*0.45+medium*.25+micro*.19+fine*.1
 h=field.copy(); c=np.array(col,dtype='f')[None,None,:]+field[:,:,None]*np.array([20,19,16])
 if kind in ('stone','road','metal','wood','soil'):
  moss=np.clip((coarse+medium*.35-.9)*.38,0,.55); moss*=.8 if kind!='metal' else .2
  c=c*(1-moss[:,:,None])+np.array([57,70,35])*moss[:,:,None]
 if kind=='metal':
  rust=np.clip((coarse+medium*.8-.25)*.55,0,.87); c=c*(1-rust[:,:,None])+np.array([111,58,32])*rust[:,:,None]; h+=rust*.7
 if kind=='wood':
  lines=np.sin(np.arange(n)[None,:]*.15+coarse*.4)*.22; h+=lines; c+=lines[:,:,None]*35
 if kind in ('road','stone'):
  cracks=Image.new('L',(n,n)); d=ImageDraw.Draw(cracks)
  for _ in range(30 if kind=='road' else 12):
   x,y=R.randrange(n),R.randrange(n); ang=R.uniform(0,6.28); pts=[(x,y)]
   for j in range(R.randint(5,19)):
    ang+=R.uniform(-.65,.65); l=R.uniform(n*.012,n*.06); x+=math.cos(ang)*l; y+=math.sin(ang)*l; pts.append((x,y))
   d.line(pts,fill=R.randrange(130,240),width=R.randint(1,4)*max(1,n//1024))
   if len(pts)>6:
    x,y=pts[len(pts)//2]; d.line([(x,y),(x+R.uniform(-60,60),y+R.uniform(-60,60)),(x+R.uniform(-120,120),y+R.uniform(-120,120))],fill=110,width=2)
  cr=np.asarray(cracks,dtype='f')/255; c-=cr[:,:,None]*45; h-=cr*1.7
 if kind=='glass': c+=np.sin(np.arange(n)[None,:]/n*math.pi*4)[:,:,None]*10
 if kind=='leaf': c+=np.sin(np.arange(n)[:,None]/n*math.pi*8)[:,:,None]*8
 Image.fromarray(np.uint8(np.clip(c,0,255))).save(T/f'{name}_base.jpg',quality=91,subsampling=0)
 dy,dx=np.gradient(gaussian_filter(h,.7)); normal=np.stack([-dx*.65,-dy*.65,np.ones_like(dx)],-1); normal/=np.linalg.norm(normal,axis=-1,keepdims=True)
 Image.fromarray(np.uint8(np.clip((normal*.5+.5)*255,0,255))).save(T/f'{name}_normal.png')
 r=np.clip(rough+field*.075,.05,1); me=np.clip(metal+field*.025,0,1); ao=np.clip(.94+field*.065,.65,1)
 Image.fromarray(np.uint8(np.stack([ao,r,me],-1)*255)).save(T/f'{name}_orm.jpg',quality=91,subsampling=0)
 M[name]={'texture':name,'rough':rough,'metal':metal,'col':col,'scale':4 if kind in ('stone','road','soil') else 2}
def solid(name,col,rough=.8,metal=0,em=None,alpha=None): M[name]={'col':col,'rough':rough,'metal':metal,'em':em,'alpha':alpha,'scale':1}
for args in [('asphalt',(65,66,63),.68,0,'road',2048),('concrete',(145,142,128),.87,0,'stone',2048),('dark_concrete',(92,95,87),.91,0,'stone',1024),('sidewalk',(144,140,127),.9,0,'stone',1024),('rust',(112,91,71),.75,.68,'metal',1024),('steel',(125,133,127),.55,.75,'metal',1024),('soil',(77,70,43),.96,0,'soil',1024),('bark',(86,72,49),.95,0,'wood',1024),('wood',(114,84,55),.85,0,'wood',1024),('glass',(68,91,94),.25,.25,'glass',1024),('paint_red',(126,48,36),.75,.2,'metal',1024),('paint_cream',(177,172,142),.78,.15,'metal',1024),('paint_blue',(64,92,99),.73,.2,'metal',1024),('leaf',(72,94,39),.93,0,'leaf',1024),('leaf_light',(117,133,58),.92,0,'leaf',1024),('leaf_dark',(42,69,34),.95,0,'leaf',1024),('petal',(180,124,139),.88,0,'leaf',1024),('roadpaint',(189,185,157),.85,0,'stone',1024)]: tex(*args)
solid('black',(25,27,25)); solid('tire',(34,32,29)); solid('window_void',(19,24,23)); solid('warm_glass',(126,95,54),.45,.1,em=[.18,.08,.02]); solid('lantern',(170,58,33),.5,0,em=[.38,.065,.015]); solid('water',(50,84,78),.23,.22); solid('puddle',(48,58,57),.13,.2); solid('yellow',(185,144,46)); solid('wire',(30,30,27),.65,.45); solid('white',(195,190,168))
# Unique fictional storefront and station signage; no real corporate logos.
for name,words,bg,fg in [('station','中央駅',(40,49,41),(226,225,193)),('mall','東都 109',(112,46,43),(228,217,185)),('konbini','コンビニ',(42,89,64),(236,228,192)),('ramen','らーめん',(133,51,35),(237,213,158)),('yokocho','中央横丁',(99,48,34),(233,218,175)),('karaoke','カラオケ',(111,45,55),(229,215,182)),('book','書店',(62,79,81),(231,222,183)),('park','緑ヶ丘公園',(59,71,44),(220,219,182)),('exit','首都高  出口',(35,73,57),(231,226,192)),('game','GAME',(96,54,46),(226,202,149)),('stop','止まれ',(145,141,126),(219,213,189)),('cafe','喫茶店',(83,62,40),(228,209,165)),('pharmacy','薬局',(71,83,47),(227,223,186)),('hotel','ホテル',(52,67,76),(231,220,193))]:
 im=Image.new('RGB',(768,256),bg); d=ImageDraw.Draw(im); f=ImageFont.truetype(FONT,112 if len(words)<6 else 83,index=0); bb=d.textbbox((0,0),words,font=f); d.rounded_rectangle((9,9,759,247),radius=10,outline=fg,width=5); d.text(((768-(bb[2]-bb[0]))/2,(256-(bb[3]-bb[1]))/2-bb[1]),words,font=f,fill=fg)
 for _ in range(3500):
  x,y=R.randrange(768),R.randrange(256); v=R.randint(45,130); d.line((x,y,x+R.randint(1,8),y+R.randint(0,5)),fill=(v,int(v*.92),int(v*.72)),width=1)
 im.save(T/f'sign_{name}.jpg',quality=92); M['sign_'+name]={'sign':name,'col':(255,255,255),'rough':.82,'metal':0,'scale':1}

def chunk(x,z): return f'C{min(4,max(0,int((x+250)//100)))}_{min(4,max(0,int((z+250)//100)))}'
def face(pts,mat,key,uv=None):
 a,b,c=pts[:3]; ux=b[0]-a[0];uy=b[1]-a[1];uz=b[2]-a[2]; vx=c[0]-a[0];vy=c[1]-a[1];vz=c[2]-a[2]
 nx=uy*vz-uz*vy;ny=uz*vx-ux*vz;nz=ux*vy-uy*vx; L=math.sqrt(nx*nx+ny*ny+nz*nz)
 if L<1e-8:return
 nx/=L;ny/=L;nz/=L; data=buckets[key][mat]; base=len(data[0]);data[0].extend(pts);data[1].extend([(nx,ny,nz)]*len(pts))
 if uv is None:
  L=math.sqrt(ux*ux+uy*uy+uz*uz);ux/=L;uy/=L;uz/=L;vx=ny*uz-nz*uy;vy=nz*ux-nx*uz;vz=nx*uy-ny*ux;sc=M[mat]['scale'];uv=[((p[0]*ux+p[1]*uy+p[2]*uz)/sc,(p[0]*vx+p[1]*vy+p[2]*vz)/sc) for p in pts]
 data[2].extend(uv);data[3].extend([base+i for j in range(1,len(pts)-1) for i in (0,j,j+1)])

def box(x,y,z,w,h,d,mat,key=None,rot=0,collision=False):
 if min(w,h,d)<=0:return
 key=key or chunk(x,z); a=w/2;b=h/2;c=d/2; co=math.cos(rot);si=math.sin(rot)
 p=[(x+X*co+Z*si,y+Y,z-X*si+Z*co) for X,Y,Z in [(-a,-b,-c),(a,-b,-c),(a,b,-c),(-a,b,-c),(-a,-b,c),(a,-b,c),(a,b,c),(-a,b,c)]]
 for inds in [(0,3,2,1),(4,5,6,7),(0,4,7,3),(1,2,6,5),(3,7,6,2),(0,1,5,4)]:face([p[i] for i in inds],mat,key)
 if collision: coll.append((x,y,z,w,h,d,rot))
 counts['boxes']+=1

def beam(a,b,r,mat,key=None,sides=7,r2=None):
 a=np.array(a,dtype=float); b=np.array(b,dtype=float); v=b-a; L=np.linalg.norm(v)
 if L<1e-5:return
 v/=L; ref=np.array([0,1,0]) if abs(v[1])<.92 else np.array([1,0,0]); u=np.cross(ref,v);u/=np.linalg.norm(u); q=np.cross(v,u); r2=r if r2 is None else r2
 key=key or chunk((a[0]+b[0])/2,(a[2]+b[2])/2); ring=[u*math.cos(i*math.tau/sides)+q*math.sin(i*math.tau/sides) for i in range(sides)]; p=[(a+r*t).tolist() for t in ring]; s=[(b+r2*t).tolist() for t in ring]
 for i in range(sides): j=(i+1)%sides;face([p[i],p[j],s[j],s[i]],mat,key)
 face(p[::-1],mat,key);face(s,mat,key)

def sign(x,y,z,w,h,name,side=1,key=None):
 key=key or chunk(x,z); box(x,y,z,w+.15,h+.12,.16,'rust',key); zz=z+side*.085
 pts=[(x-w/2,y-h/2,zz),(x+w/2,y-h/2,zz),(x+w/2,y+h/2,zz),(x-w/2,y+h/2,zz)]
 if side<0:pts=pts[::-1]
 face(pts,'sign_'+name,key,[(0,1),(1,1),(1,0),(0,0)] if side>0 else [(0,0),(1,0),(1,1),(0,1)])

def shrub(x,y,z,s=1,key=None,pink=False):
 key=key or chunk(x,z)
 # irregular faceted foliage clusters with varied silhouette and texture
 for j in range(5):
  xx=x+R.uniform(-.65,.65)*s; zz=z+R.uniform(-.65,.65)*s; yy=y+R.uniform(.28,.85)*s; rr=s*R.uniform(.35,.7); m='petal' if pink else R.choice(['leaf','leaf_light','leaf_dark']); n=7
  top=(xx,yy+rr*.78,zz); bot=(xx,yy-rr*.57,zz); ring=[(xx+math.cos(i*math.tau/n)*rr*R.uniform(.8,1.15),yy+R.uniform(-.18,.18)*rr,zz+math.sin(i*math.tau/n)*rr*R.uniform(.8,1.15)) for i in range(n)]
  for i in range(n):
   j=(i+1)%n;face([ring[j],ring[i],top],m,key);face([ring[i],ring[j],bot],m,key)

def grass(x,y,z,s=1,key=None):
 key=key or chunk(x,z)
 for j in range(5):
  a=R.uniform(0,math.tau); xx=x+R.uniform(-.25,.25)*s;zz=z+R.uniform(-.25,.25)*s; h=R.uniform(.25,.9)*s; w=.055*s; dx=math.cos(a)*w;dz=math.sin(a)*w; tip=(xx+math.sin(a)*h*.35,y+h,zz+math.cos(a)*h*.35)
  face([(xx-dx,y,zz-dz),(xx+dx,y,zz+dz),tip],R.choice(['leaf','leaf_light','leaf_dark']),key)

def tree(x,y,z,h=8,key=None,pink=False):
 key=key or chunk(x,z); tip=(x+R.uniform(-.5,.5),y+h*.76,z+R.uniform(-.5,.5)); beam((x,y,z),tip,h*.055,'bark',key,9,h*.018)
 for k in range(5):
  a=R.uniform(0,6.28); yy=y+h*R.uniform(.42,.66); end=(x+math.cos(a)*h*.28,y+h*R.uniform(.71,.95),z+math.sin(a)*h*.28); beam((x,yy,z),end,h*.018,'bark',key,5,h*.006); shrub(*end,h*.30,key,pink)
 shrub(*tip,h*.35,key,pink);counts['trees']+=1

def ac(x,y,z,key,side):
 box(x,y,z,1.05,.68,.40,'paint_cream',key); zz=z+side*.215;beam((x, y, zz),(x,y,zz+side*.06),.25,'dark_concrete',key,12)
 for k in range(5):box(x,y-.22+k*.11,zz+side*.072,.46,.025,.025,'steel',key)
 box(x-.41,y-.47,z,.08,.30,.12,'rust',key);box(x+.41,y-.47,z,.08,.30,.12,'rust',key)

def building(x,z,w,d,floors,style='office',front=1,label=None):
 key=chunk(x,z); h=floors*3.6+1; top=h; c='concrete' if R.random()<.7 else 'dark_concrete'; counts['buildings']+=1
 # solid interior core inset, facade columns/slabs with recessed glazing
 box(x,h/2,z,w-.9,h,d-.9,'dark_concrete',key,collision=True)
 for fl in range(floors+1):
  yy=.25+fl*3.6; box(x,yy,z,w+.15,.33,d+.15,c,key)
 for side in (-1,1):
  zz=z+side*d/2; cols=max(2,int(w/3.2)); step=w/cols
  for k in range(cols+1):box(x-w/2+k*step,h/2,zz,.32,h,.42,c,key)
  for fl in range(floors):
   yy=1.85+fl*3.6
   for k in range(cols):
    xx=x-w/2+(k+.5)*step; broken=R.random()<.18; mat='window_void' if broken else ('warm_glass' if fl==0 and R.random()<.4 else 'glass');
    box(xx,yy,zz-side*.09,step-.48,2.56,.12,mat,key)
    box(xx,yy-1.36,zz,step-.33,.24,.31,c,key);box(xx,yy+1.35,zz,step-.33,.24,.31,c,key)
    if not broken:box(xx,yy,zz+side*.01,.065,2.6,.12,'steel',key)
    else:
     # jagged remaining glazing at edges of missing panel
     q=step*.40; zz2=zz+side*.02; pts=[(xx-q,yy-1.2,zz2),(xx+q*.2,yy-1.2,zz2),(xx-q*.35,yy-.25,zz2),(xx-q,yy+.5,zz2)];face(pts if side>0 else pts[::-1],'glass',key)
    if fl>0 and R.random()<.14:ac(xx+.55,yy-.99,zz+side*.38,key,side)
    if R.random()<.035:shrub(xx,yy-1.4,zz+side*.25,.65,key)
  if style in ('shop','alley','mall','station') and side==front:
   box(x,3.45,zz+side*.55,w-.5,.32,1.9,'steel',key);box(x,3.25,zz+side*1.38,w-.8,.36,.15,'paint_red' if style=='alley' else 'paint_cream',key)
   sign(x,4.36,zz+side*.36,min(w*.75,12),1.32,label or R.choice(['konbini','ramen','book','cafe','pharmacy']),side,key)
   for j in range(2):box(x+(-1 if j==0 else 1)*w*.35,1.2,zz+side*.5,.09,2.4,.09,'steel',key)
 for side in (-1,1):
  xx=x+side*w/2; cols=max(2,int(d/3.5)); step=d/cols
  for fl in range(floors):
   yy=1.9+fl*3.6
   for k in range(cols):
    zz=z-d/2+(k+.5)*step; box(xx-side*.08,yy,zz,.12,2.45,step-.65,R.choice(['glass','glass','window_void','dark_concrete']),key); box(xx,yy,zz-step*.5,.35,3.55,.32,c,key);box(xx,yy-1.3,zz,.25,.24,step-.3,c,key)
 # parapets, roof membrane, rooftop service structures
 box(x,top+.02,z,w,.25,d,'dark_concrete',key)
 for side in (-1,1):box(x,top+.57,z+side*d/2,w,.9,.25,c,key);box(x+side*w/2,top+.57,z,.25,.9,d,c,key)
 box(x-w*.24,top+1.3,z-d*.23,min(w*.31,5),2.5,min(d*.30,5),c,key);box(x-w*.24,top+2.65,z-d*.23,min(w*.35,5.5),.25,min(d*.34,5.5),'steel',key)
 for j in range(max(1,int(w/10))):
  xx=x+R.uniform(-w*.33,w*.33);zz=z+R.uniform(-d*.33,d*.33); box(xx,top+.7,zz,1.8,1.1,1.4,'steel',key); box(xx,top+1.29,zz,1.65,.08,1.25,'rust',key)
  for k in range(4):box(xx,top+.6+k*.15,zz+.72,1.35,.04,.06,'dark_concrete',key)
 if R.random()<.55:
  xx=x+w*.26; zz=z-d*.26; beam((xx,top,zz),(xx,top+4.6,zz),.09,'rust',key);beam((xx-1.4,top+3.8,zz),(xx+1.4,top+3.8,zz),.045,'steel',key)
 if R.random()<.68:
  for j in range(R.randint(2,5)):
   xx=x+R.uniform(-w*.45,w*.45);zz=z+front*(d/2+.12); yy=top-R.uniform(0,2); length=R.uniform(1.5,min(top,8)); beam((xx,yy,zz),(xx+R.uniform(-.4,.4),yy-length,zz),.055,'bark',key,5)
   for k in range(int(length*1.3)):shrub(xx+R.uniform(-.3,.3),yy-k*.72,zz,.32,key)
 return h

R.seed(14729)
# Surface map, canal cutout and continuous ground. Each floor tile covers only its region.
for ix in range(5):
 for iz in range(5):
  xa=-250+ix*100; xb=xa+100; za=-250+iz*100;zb=za+100
  for a,b in [(xa,min(xb,132)),(max(xa,158),xb)]:
   if b>a:box((a+b)/2,-.50,(za+zb)/2,b-a,1,100,'asphalt',f'C{ix}_{iz}',collision=True)
box(145,-5.35,0,26,1,500,'dark_concrete','Canal',collision=True)
box(145,-3.9,0,21.7,.16,500,'water','Canal')
for s in (-1,1):
 x=145+s*12.4;box(x,-2.4,0,1.2,4.8,500,'concrete','Canal',collision=True);box(x,.21,0,1.65,.42,500,'dark_concrete','Canal')
 for z in range(-246,250,6):
  if min(abs(z-v) for v in [-175,-80,0,85,175])<13:continue
  box(x,.65,z,.15,1.1,.15,'rust');
  if z+6<250 and min(abs(z+6-v) for v in [-175,-80,0,85,175])>=13:beam((x,1.12,z),(x,1.12,z+6),.06,'rust')
  if R.random()<.46:shrub(x-s*.32,-.55,z,.9)
for z in [-175,-80,0,85,175]:
 box(145,.1,z,27,.3,19,'asphalt',collision=True)
 for s in [-1,1]:
  box(145,.3,z+s*9,27,.45,.6,'concrete');
  for x in range(132,159,3):box(x,.95,z+s*9,.12,1.1,.12,'rust')
  beam((132,1.45,z+s*9),(158,1.45,z+s*9),.075,'steel')
 # bridge deck girders
 for s in [-1,1]:box(145,-.45,z+s*5.5,27,.8,.8,'dark_concrete')
# roads and markings, no center stripes through intersection
xs=[-180,-90,0,90,185]; zs=[-175,-80,0,85,175]
for x in xs:
 for z in range(-240,241,10):
  if min(abs(z-v) for v in zs)>15:box(x,.012,z,.16,.022,4.5,'roadpaint')
for z in zs:
 for x in range(-240,241,10):
  if 130<x<160:continue
  if min(abs(x-v) for v in xs)>15:box(x,.012,z,4.5,.022,.16,'roadpaint')
for x in xs:
 for z in zs:
  for s in [-1,1]:
   for k in range(-5,6):
    box(x+k*1.6,.024,z+s*11,1.05,.028,3.7,'roadpaint');box(x+s*11,.024,z+k*1.6,3.7,.028,1.05,'roadpaint')
# blocks: sidewalks with curb edge and diverse setbacks
xblocks=[(-248,-192),(-168,-102),(-78,-12),(12,78),(102,130),(160,173),(197,248)]
zblocks=[(-248,-187),(-163,-92),(-68,-12),(12,73),(97,163),(187,248)]
for xa0,xb0 in xblocks:
 for za,zb in zblocks:
  xa,xb=xa0,xb0
  cx=(xa+xb)/2;cz=(za+zb)/2; w=xb-xa;d=zb-za
  # open station plaza, park land and pedestrian spaces
  box(cx,.09,cz,w,.18,d,'sidewalk',collision=True)
  for s in [-1,1]:box(cx,.16,cz+s*(d/2-.14),w,.22,.28,'concrete');box(cx+s*(w/2-.14),.16,cz,.28,.22,d,'concrete')
  if (xa,za) in [(-78,-68),(12,-68),(12,12),(-78,12)]:continue
  if xa in (12,102) and za in (-248,-163):continue
  xa=max(xa,-226);xb=min(xb,226);za=max(za,-226);zb=min(zb,226);w=xb-xa;d=zb-za
  if w<18 or d<18:continue
  nx=2 if w>45 else 1; nz=2 if d>46 else 1
  for i in range(nx):
   for j in range(nz):
    bw=w/nx-R.uniform(7,10);bd=d/nz-R.uniform(7,10);xx=xa+(i+.5)*w/nx;zz=za+(j+.5)*d/nz
    # keep occasional open pocket lots
    if R.random()<.08:
     for k in range(4):tree(xx+R.uniform(-bw*.32,bw*.32),.18,zz+R.uniform(-bd*.32,bd*.32),R.uniform(5,9))
     continue
    if bw<7 or bd<7:continue
    isalley=xa<0 and za>=97; floors=R.randint(2,4) if isalley else R.randint(3,8); building(xx,zz,bw,bd,floors,'alley' if isalley else 'shop' if R.random()<.52 else 'office',1 if j==0 else -1)
# Central station landmark, commercial anchors and open walkable plaza
building(-47,-46,51,31,4,'station',1,'station');landmarks.append(('Central Station',-47,-46))
building(47,-48,43,28,7,'mall',1,'mall');landmarks.append(('East Commercial Tower',47,-48))
building(-50,51,39,25,3,'shop',-1,'konbini');building(52,49,34,25,3,'shop',-1,'ramen')
# Station projecting entrance, multi-level facade canopy and steps
box(-47,3.2,-25,41,.55,9,'steel');box(-47,3.55,-25,41,.18,9,'glass')
for x in [-65,-53,-41,-29]:box(x,1.6,-21,.5,3.2,.5,'concrete')
for i in range(4):box(-47,.06+i*.10,-21-i*.55,32,.12+i*.10,.63,'concrete')
# Skywalk connecting station and commercial complex: deck, structure, glazed walls
box(0,8.1,-49,52,.6,5,'concrete',collision=True);box(0,11.5,-49,52,.35,5.3,'steel')
for x in range(-23,24,3):
 for s in [-1,1]:box(x,9.9,-49+s*2.45,.14,3.1,.14,'steel');box(x+.75,9.9,-49+s*2.45,1.3,2.55,.08,'glass')
for x in [-18,18]:box(x,4,-49,.8,8,.8,'concrete',collision=True)
# exterior stair flights lead to elevated deck, realistic risers and handrails
for i in range(40):
 x=-19; y=.15+i*.207; z=-31-i*.39;box(x,y/2,z,2.6,y,.40,'steel',collision=True)
beam((-20.3,1,-31),(-20.3,9.2,-46.2),.06,'rust');beam((-17.7,1,-31),(-17.7,9.2,-46.2),.06,'rust')
# Park: raised lawn terraces, paths, torii, benches and cherry trees
for cx,cz,w,d,h in [(45,-215,57,55,1.0),(45,-130,57,58,.55),(116,-215,24,55,.7),(116,-130,24,58,.5)]:
 box(cx,h/2,cz,w,h,d,'soil',collision=True)
 for s in [-1,1]:box(cx,h*.5,cz+s*d/2,w,.85,.32,'dark_concrete')
 for i in range(4):box(cx,.12+i*h/4,cz+d/2+.6-i*.45,9,h/4,.48,'concrete',collision=True)
 for j in range(14):tree(cx+R.uniform(-w*.43,w*.43),h,cz+R.uniform(-d*.42,d*.42),R.uniform(5,10),pink=R.random()<.25)
 for j in range(120):grass(cx+R.uniform(-w*.48,w*.48),h,cz+R.uniform(-d*.48,d*.48),R.uniform(.7,1.3))
 box(cx,h+.04,cz,3,.08,d-3,'sidewalk');box(cx,h+.04,cz,w-3,.08,2.5,'sidewalk')
landmarks.append(('Overgrown Park',45,-215))
# torii gate at park entry
for x in [41,49]:beam((x,1,-190),(x,6,-190),.28,'paint_red',sides=12);box(x,1.22,-190,.85,.44,.85,'dark_concrete')
box(45,5.7,-190,11,.53,.75,'paint_red');box(45,6.1,-190,12,.26,.9,'black');box(45,4.6,-190,9.3,.4,.5,'paint_red');sign(45,5.18,-189.5,1.5,.65,'park')
# perimeter raised highway fragments, girders, exposed broken rebar; clear center routes
for axis,offset in [('x',-238),('z',-238),('x',238),('z',238)]:
 for a,b in [(-245,-198),(-184,-115),(-106,-35),(32,100),(119,181),(203,246)]:
  if axis=='x' and 130<a<160:continue
  mid=(a+b)/2; L=b-a; xx=mid if axis=='x' else offset;zz=offset if axis=='x' else mid; w=L if axis=='x' else 10; d=10 if axis=='x' else L
  # avoid crossing the canal, keep the western segment and east end separate
  if axis=='x' and a<158 and b>132:continue
  box(xx,10.0,zz,w,1.2,d,'concrete');box(xx,10.68,zz,w,.16,d,'asphalt')
  for off in [a+6,b-6]:
   x=off if axis=='x' else offset;z=offset if axis=='x' else off;box(x,4.75,z,2.4,9.5,2.4,'concrete',collision=True);box(x,9.1,z,4.5,1,4.5,'dark_concrete')
  for s in [-1,1]:
   for t in np.arange(a+1,b-1,3):
    x=t if axis=='x' else offset+s*4.6;z=offset+s*4.6 if axis=='x' else t;box(x,11.0,z,.12,.9,.12,'rust')
   aa=(a,11.4,offset+s*4.6) if axis=='x' else (offset+s*4.6,11.4,a);bb=(b,11.4,offset+s*4.6) if axis=='x' else (offset+s*4.6,11.4,b);beam(aa,bb,.06,'rust')
  for end,sgn in [(a,-1),(b,1)]:
   for j in range(8):
    cross=R.uniform(-4,4);x=end if axis=='x' else offset+cross;z=offset+cross if axis=='x' else end; e=(x+sgn*R.uniform(.5,2.5),10-R.uniform(.1,1.7),z) if axis=='x' else (x,10-R.uniform(.1,1.7),z+sgn*R.uniform(.5,2.5));beam((x,9.7,z),e,.055,'rust')
  if R.random()<.6:shrub(xx,10.8,zz,1.4)
# physical edge barricades, avoid open map holes
for s in [-1,1]:
 box(s*249,1,0,1.2,2,498,'dark_concrete',collision=True);box(0,1,s*249,498,2,1.2,'dark_concrete',collision=True)
# street furniture, utility wiring and vehicles

def lamp(x,z):
 key=chunk(x,z);beam((x,.18,z),(x,6.4,z),.10,'steel',key,9);beam((x,6.2,z),(x+1.5,6.2,z),.07,'steel',key);box(x+1.55,6.12,z,.63,.18,.3,'black',key);box(x+1.55,6.02,z,.48,.045,.24,'warm_glass',key)
def pole(x,z):
 key=chunk(x,z);beam((x,.18,z),(x,8.5,z),.17,'dark_concrete',key,10,.12);box(x,7.7,z,2.6,.15,.18,'rust',key)
 for dx in [-1,0,1]:beam((x+dx,7.75,z),(x+dx,8.04,z),.09,'steel',key,6)
def vending(x,z,side=1):
 key=chunk(x,z);box(x,1.15,z,1.08,1.94,.78,'paint_red',key,collision=True);box(x,1.47,z+side*.4,.87,.82,.045,'glass',key)
 for i in range(4):
  for j in range(6):box(x-.34+j*.135,1.15+i*.18,z+side*.43,.075,.115,.035,R.choice(['white','yellow','paint_blue','paint_cream']),key)
 box(x,.48,z+side*.42,.65,.22,.07,'black',key);box(x+.34,.85,z+side*.43,.11,.24,.06,'steel',key)
def car(x,z,ang=0,van=False,key=None):
 key=key or chunk(x,z);col=R.choice(['paint_cream','paint_blue','paint_red','steel']);L=4.5 if van else 4.1; W=1.83; co=math.cos(ang);si=math.sin(ang)
 def b(lx,y,lz,w,h,d,m):box(x+lx*co+lz*si,y,z-lx*si+lz*co,w,h,d,m,key,ang)
 def tr(lx,y,lz):return (x+lx*co+lz*si,y,z-lx*si+lz*co)
 b(0,.67,0,W,.62,L,col); b(0,.46,0,W+.06,.19,L-.3,'rust');b(0,1.25,-.3,W-.18,.62 if not van else 1.15,L*.57 if not van else L*.78,col)
 # windshield/rear window angled surfaces, roof, side windows and wheel detail
 for s in [-1,1]:
  zz=s*(1.15 if not van else 1.62); zz2=s*(.82 if not van else 1.45); pts=[tr(-.76,.99,zz),tr(.76,.99,zz),tr(.76,1.55 if not van else 1.88,zz2),tr(-.76,1.55 if not van else 1.88,zz2)];face(pts if s>0 else pts[::-1],'glass',key)
  b(0,.55,s*(L/2+.03),1.7,.18,.13,'steel');b(-.61,.78,s*(L/2+.035),.42,.22,.07,'white' if s>0 else 'paint_red');b(.61,.78,s*(L/2+.035),.42,.22,.07,'white' if s>0 else 'paint_red')
  for lz in [-.62,.45]:b(s*.84,1.28 if not van else 1.53,lz,.04,.38 if not van else .68,.87,'glass')
  for lz in [-1.28,1.28]:
   a=tr(s*.78,.38,lz);e=tr(s*1.02,.38,lz);beam(a,e,.37,'tire',key,16);beam(e,tr(s*1.05,.38,lz),.20,'rust',key,12)
 b(0,.78,L*.26,1.55,.07,.75,col);b(0,.63,L/2+.05,.4,.12,.05,'white');coll.append((x,.75,z,W,1.5,L,ang));counts['vehicles']+=1
 if R.random()<.45:grass(x+.75,.02,z+.5,1,key)
def bike(x,z,key=None):
 key=key or chunk(x,z)
 for q in [-.68,.68]:
  for i in range(16):a=i*math.tau/16;b=(i+1)*math.tau/16;beam((x+.33*math.cos(a)+q,.34+.33*math.sin(a),z),(x+.33*math.cos(b)+q,.34+.33*math.sin(b),z),.027,'tire',key,5)
 a=(x-.68,.34,z);b=(x+.68,.34,z);c=(x-.15,.85,z);d=(x+.3,.83,z);e=(x,.38,z)
 for p,q in [(a,c),(c,d),(d,e),(e,a),(e,c),(d,b)]:beam(p,q,.035,'rust',key,5)
 box(x-.17,.91,z,.25,.06,.13,'black',key);beam((x+.3,.85,z),(x+.44,1.01,z),.025,'steel',key);beam((x+.44,1.01,z-.21),(x+.44,1.01,z+.21),.025,'steel',key)
for x in xs:
 for s in [-1,1]:
  xx=x+s*13
  if 131<xx<159 or abs(xx)>245:continue
  for z in range(-230,235,29):
   if min(abs(z-v) for v in zs)<16:continue
   lamp(xx,z)
   if R.random()<.55:tree(xx,.15,z+4,R.uniform(4.5,7.5))
   if R.random()<.40:car(x+s*5.5,z+R.uniform(-4,4),0,R.random()<.28)
for z in zs:
 for s in [-1,1]:
  zz=z+s*13; pts=[]
  for x in range(-229,246,27):
   if min(abs(x-v) for v in xs)<15 or 130<x<160:
    pts=[];continue
   pole(x,zz)
   if pts and x-pts[-1]<30:
    p=pts[-1]
    for dx in [-.8,0,.8]:
     prev=(p+dx,8,zz)
     for j in range(1,7):
      t=j/6; nxt=(p+dx+(x-p)*t,8-1.25*4*t*(1-t),zz);beam(prev,nxt,.025,'wire',sides=5);prev=nxt
   pts.append(x)
   if R.random()<.5:vending(x,zz+1.4,s)
   if R.random()<.35:bike(x+2,zz)
   if R.random()<.45:car(x, z+s*5.5,math.pi/2,R.random()<.2)
# Laneways, lantern strings and gate
sign(-130,4.1,175+14,8,1.3,'yokocho');
for x in [-134,-126]:box(x,2.0,189,.35,4,.35,'rust')
for z in range(194,240,6):
 beam((-141,4.1,z),(-128,4.1,z),.025,'wire')
 for x in [-139,-130]:
  beam((x,4.1,z),(x,3.55,z),.025,'wire');beam((x,3.18,z),(x,3.57,z),.26,'lantern',sides=12);box(x,3.6,z,.18,.07,.18,'black')
for x in [-141,-128]:
 for z in range(194,240,12):beam((x,.18,z),(x,4.1,z),.09,'rust')
landmarks.append(('Yokocho',-130,189))
# Weathering, puddles, weeds, rubble and utility covers along clear streets.
for _ in range(2600):
 x=R.uniform(-244,244);z=R.uniform(-244,244)
 if 130<x<160:continue
 dx=min(abs(x-v) for v in xs); dz=min(abs(z-v) for v in zs)
 if 9.5<dx<12.5 or 9.5<dz<12.5:grass(x,.025,z,R.uniform(.5,1.5))
 if (dx<9 or dz<9) and R.random()<.12:
  key=chunk(x,z); r=R.uniform(.35,1.65);n=9;pts=[(x+math.cos(i*math.tau/n)*r*R.uniform(.7,1.25),.018,z+math.sin(i*math.tau/n)*r*R.uniform(.35,.85)) for i in reversed(range(n))];face(pts,'puddle',key)
 if (dx<10 or dz<10) and R.random()<.08:
  box(x,.12,z,R.uniform(.15,.8),R.uniform(.10,.3),R.uniform(.12,.6),'dark_concrete',rot=R.uniform(0,math.tau))
for x in xs:
 for z in zs:
  beam((x+4,.015,z+5),(x+4,.033,z+5),.48,'rust',sides=18)
# boundary rubble, placed within map extent
for _ in range(220):
 s=R.choice([-1,1]); axis=R.choice([0,1]); a=R.uniform(-245,245);b=s*R.uniform(242,247);x,z=(a,b) if axis==0 else (b,a)
 if 130<x<160:continue
 h=R.uniform(.15,1.1);box(x,h/2,z,R.uniform(.4,2.4),h,R.uniform(.4,2.4),'concrete',rot=R.uniform(0,6.28));grass(x,.1,z,1.1)
print("Geometry generated",len(buckets),dict(counts),flush=True)
# Reusable standalone modular prop meshes, not instanced in map twice.
# Build in local coordinates after city generation; collision proxies excluded from main scene.
map_coll=list(coll); map_keys=list(buckets); map_counts=dict(counts)
for label,fn in [('CompactCar',lambda:car(0,0,0,False,'Prefab_CompactCar')),('Van',lambda:car(0,0,0,True,'Prefab_Van')),('Tree',lambda:tree(0,0,0,7,'Prefab_Tree')),('CherryTree',lambda:tree(0,0,0,7,'Prefab_CherryTree',True)),('Bicycle',lambda:bike(0,0,'Prefab_Bicycle'))]:fn()
# Export glTF 2.0 binary buffers with shared external PBR image files. Meshes use per-material batches.
def export(key,out):
 mats=[]; images=[]; textures=[]; mat_indices={}; view=[]; access=[]; data=bytearray(); primitives=[]; mn=[];mx=[]; triangles=0
 def texture(uri):
  if uri in images:return images.index(uri)
  i=len(images);images.append(uri);textures.append({'source':i,'sampler':0});return i
 def accessor(array,typ,target):
  a=np.ascontiguousarray(array); off=len(data);data.extend(a.tobytes());data.extend(b'\0'*((-len(data))%4)); vi=len(view);view.append({'buffer':0,'byteOffset':off,'byteLength':a.nbytes,'target':target}); ac={'bufferView':vi,'componentType':5125 if a.dtype==np.dtype('uint32') else 5126,'count':len(a),'type':typ};
  if typ=='VEC3' and target==34962:ac.update({'min':a.min(0).tolist(),'max':a.max(0).tolist()})
  ai=len(access);access.append(ac);return ai
 for name,parts in sorted(buckets[key].items()):
  pos,nor,uv,idx=parts
  if not idx:continue
  a=np.array(pos,dtype='<f4'); n=np.array(nor,dtype='<f4'); t=np.array(uv,dtype='<f4'); i=np.array(idx,dtype='<u4'); assert np.isfinite(a).all() and np.isfinite(n).all() and i.max()<len(a)
  mn.append(a.min(0));mx.append(a.max(0));triangles+=len(i)//3
  m=M[name]; pbr={'baseColorFactor':[v/255 for v in m['col']]+[1],'roughnessFactor':m['rough'],'metallicFactor':m['metal']}; mat={'name':name,'pbrMetallicRoughness':pbr,'doubleSided':name in ('leaf','leaf_light','leaf_dark','petal','glass','wire')}
  if 'texture' in m:
   nme=m['texture'];pbr.update({'baseColorFactor':[1,1,1,1],'baseColorTexture':{'index':texture('../Textures/'+nme+'_base.jpg')},'metallicRoughnessTexture':{'index':texture('../Textures/'+nme+'_orm.jpg')},'roughnessFactor':1,'metallicFactor':1});mat['normalTexture']={'index':texture('../Textures/'+nme+'_normal.png'),'scale':.8};mat['occlusionTexture']={'index':texture('../Textures/'+nme+'_orm.jpg'),'strength':.65}
  if 'sign' in m:pbr['baseColorTexture']={'index':texture('../Textures/sign_'+m['sign']+'.jpg')}
  if m.get('em'):mat['emissiveFactor']=m['em']
  mi=len(mats);mats.append(mat)
  primitives.append({'attributes':{'POSITION':accessor(a,'VEC3',34962),'NORMAL':accessor(n,'VEC3',34962),'TEXCOORD_0':accessor(t,'VEC2',34962)},'indices':accessor(i,'SCALAR',34963),'material':mi,'mode':4})
 if not primitives:return None
 out.with_suffix('.bin').write_bytes(data); doc={'asset':{'version':'2.0','generator':'Cross Studio / JapaneseCity deterministic environment builder'},'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'name':key,'mesh':0}],'meshes':[{'name':key,'primitives':primitives}],'materials':mats,'images':[{'uri':x} for x in images],'textures':textures,'samplers':[{'magFilter':9729,'minFilter':9987,'wrapS':10497,'wrapT':10497}],'buffers':[{'uri':out.with_suffix('.bin').name,'byteLength':len(data)}],'bufferViews':view,'accessors':access};out.write_text(json.dumps(doc,separators=(',',':')),encoding='utf-8')
 return {'file':str(out.relative_to(A)),'triangles':triangles,'materials':len(mats),'min':np.min(mn,axis=0).tolist(),'max':np.max(mx,axis=0).tolist(),'bytes':len(data)}
manifest=[]
for key in sorted(buckets):
 out=(P if key.startswith('Prefab_') else G)/(key+'.gltf'); item=export(key,out)
 if item:manifest.append(item)
# Native Godot scene, collision and optional cinematic atmosphere, no camera/control scripts.
map_items=[i for i in manifest if i['file'].startswith('Chunks/')]; lines=[];resources=[];nodes=[];idx=1
for i in map_items:
 name=Path(i['file']).stem;resources.append(f'[ext_resource type="PackedScene" path="res://Maps/JapaneseCity/{i["file"]}" id="{idx}"]'); nodes.append(f'[node name="{name}" parent="Geometry" instance=ExtResource("{idx}")]');idx+=1
# shape resources deduplicated by exact dimensions
shapes={}; cnodes=[]
for k,(x,y,z,w,h,d,rot) in enumerate(map_coll):
 size=tuple(round(v,5) for v in (w,h,d)); sid=shapes.get(size)
 if sid is None:
  sid=f'Box_{len(shapes)+1}';shapes[size]=sid
 cnodes.append(f'[node name="Shape_{k+1:04d}" type="CollisionShape3D" parent="Collision"]\nposition = Vector3({x:.5f}, {y:.5f}, {z:.5f})\nrotation = Vector3(0, {rot:.7f}, 0)\nshape = SubResource("{sid}")')
subs=[f'[sub_resource type="BoxShape3D" id="{sid}"]\nsize = Vector3({w}, {h}, {d})' for (w,h,d),sid in shapes.items()]
subs+=['''[sub_resource type="ProceduralSkyMaterial" id="SkyMaterial"]
sky_top_color = Color(0.24, 0.31, 0.36, 1)
sky_horizon_color = Color(0.63, 0.65, 0.58, 1)
ground_bottom_color = Color(0.17, 0.19, 0.16, 1)
ground_horizon_color = Color(0.53, 0.56, 0.50, 1)
sun_angle_max = 12.0

[sub_resource type="Sky" id="Sky"]
sky_material = SubResource("SkyMaterial")

[sub_resource type="Environment" id="CityEnvironment"]
background_mode = 2
sky = SubResource("Sky")
ambient_light_source = 3
ambient_light_color = Color(0.67, 0.73, 0.75, 1)
ambient_light_energy = 0.62
reflected_light_source = 2
tonemap_mode = 2
ssao_enabled = true
ssao_radius = 2.5
ssao_intensity = 1.5
glow_enabled = true
glow_intensity = 0.25
fog_enabled = true
fog_light_color = Color(0.62, 0.66, 0.61, 1)
fog_density = 0.0019
volumetric_fog_enabled = true
volumetric_fog_density = 0.012
volumetric_fog_albedo = Color(0.66, 0.70, 0.66, 1)
volumetric_fog_length = 110.0
adjustment_enabled = true
adjustment_brightness = 0.98
adjustment_contrast = 1.08
adjustment_saturation = 0.88''']
header=f'[gd_scene load_steps={1+len(resources)+len(shapes)+3} format=3]'
root='''[node name="JapaneseCity500" type="Node3D"]

[node name="Geometry" type="Node3D" parent="."]'''
light='''[node name="Atmosphere" type="Node3D" parent="."]

[node name="WorldEnvironment" type="WorldEnvironment" parent="Atmosphere"]
environment = SubResource("CityEnvironment")

[node name="LateAfternoonSun" type="DirectionalLight3D" parent="Atmosphere"]
rotation_degrees = Vector3(-42, -36, 0)
light_color = Color(1, 0.91, 0.76, 1)
light_energy = 1.5
shadow_enabled = true
directional_shadow_max_distance = 180.0'''
# Warm local lighting near station and commercial areas, lights limited to a few prominent spaces
for j,(x,y,z) in enumerate([(-47,3,-22),(47,4,-31),(-50,3,35),(52,3,35),(-130,3.7,195),(-130,3.7,213),(-130,3.7,231)]):light+=f'\n\n[node name="WarmAccent{j+1}" type="OmniLight3D" parent="Atmosphere"]\nposition = Vector3({x}, {y}, {z})\nlight_color = Color(1, 0.57, 0.28, 1)\nlight_energy = 1.2\nomni_range = 8.0'
# Optional drifting dust in the desktop scene. A small opaque mesh avoids alpha sorting costs.
dust_subs=['[sub_resource type="StandardMaterial3D" id="DustMaterial"]\nalbedo_color = Color(0.73, 0.72, 0.59, 0.35)\ntransparency = 1\nshading_mode = 0', '[sub_resource type="SphereMesh" id="DustMesh"]\nmaterial = SubResource("DustMaterial")\nradius = 0.035\nheight = 0.07\nradial_segments = 4\nrings = 2']
dust='[node name="DriftingDust" type="CPUParticles3D" parent="Atmosphere"]\nposition = Vector3(0, 5, 0)\namount = 60\nlifetime = 8.0\npreprocess = 8.0\nmesh = SubResource("DustMesh")\nemission_shape = 3\nemission_box_extents = Vector3(28, 4, 28)\ndirection = Vector3(1, 0.15, 0.2)\nspread = 35.0\ngravity = Vector3(0, 0, 0)\ninitial_velocity_min = 0.15\ninitial_velocity_max = 0.5'
# Landmark markers are inert, useful to game integration.
markers='[node name="Landmarks" type="Node3D" parent="."]'
for name,x,z in [('Crossroads',0,0)]+landmarks+[('CanalBridge',145,0)]:markers+=f'\n\n[node name="{name.replace(" ","")}" type="Marker3D" parent="Landmarks"]\nposition = Vector3({x}, 0.3, {z})'
scene='\n\n'.join([header,*resources,*subs,root,*nodes,'[node name="Collision" type="StaticBody3D" parent="."]\ncollision_layer = 1\ncollision_mask = 0',*cnodes,light,markers])+'\n';desktop=scene.replace(header,f'[gd_scene load_steps={3+len(resources)+len(shapes)+3} format=3]',1).replace(root,'\n\n'.join(dust_subs)+'\n\n'+root,1).replace(markers,dust+'\n\n'+markers,1);(A/'JapaneseCity500.tscn').write_text(desktop)
# Lightweight profile: native scene with no volumetric fog, no SSAO or bloom, no additional scripts.
compat=scene.replace('ssao_enabled = true','ssao_enabled = false').replace('glow_enabled = true','glow_enabled = false').replace('volumetric_fog_enabled = true','volumetric_fog_enabled = false');(A/'JapaneseCity500_Web.tscn').write_text(compat.replace('name="JapaneseCity500"','name="JapaneseCity500Web"',1))
report={'map_size':[500,500],'coordinate_range':[-250,250],'seed':14729,'scene':'Maps/JapaneseCity/JapaneseCity500.tscn','map_meshes':map_items,'prefabs':[i for i in manifest if i['file'].startswith('Prefabs/')],'triangles':sum(i['triangles'] for i in map_items),'collision_shapes':len(map_coll),'counts':map_counts,'landmarks':landmarks,'texture_files':len(list(T.iterdir())),'limitations':['Procedural geometry and synthesized textures; not hand-sculpted AAA production assets.','Godot runtime and GPU profiling not available in the generation environment.','Buildings are predominantly exterior shells with solid collision cores; no complete interiors.']};(A/'manifest.json').write_text(json.dumps(report,indent=2));print(json.dumps({k:v for k,v in report.items() if k not in ['map_meshes','prefabs']},indent=2))
