"""Offline tile and drainage baker. All fields repeat at integer UV boundaries."""
from pathlib import Path
import numpy as np
from scipy.ndimage import gaussian_filter as blur, map_coordinates
from PIL import Image
from scipy.spatial import cKDTree

dest=Path(__file__).parent.parent/'game/surfaces'
n=512
y,x=np.indices((n,n),dtype=float)/n
def value(u,v,f=8,seed=41):
 return map_coordinates(np.random.default_rng(seed).uniform(-1,1,(f,f)),[v*f,u*f],order=3,mode='grid-wrap')
def perlin(u,v,f=8,seed=42):
 angle=np.random.default_rng(seed).uniform(0,np.pi*2,(f,f))
 a,b=u*f,v*f
 i,j=np.floor(a).astype(int),np.floor(b).astype(int)
 a-=i;b-=j
 def dot(k,l):
  t=angle[(j+l)%f,(i+k)%f]
  return (a-k)*np.cos(t)+(b-l)*np.sin(t)
 def smooth(t):return t*t*t*(t*(6*t-15)+10)
 s,h=smooth(a),smooth(b)
 return 1.7*((1-h)*((1-s)*dot(0,0)+s*dot(1,0))+h*((1-s)*dot(0,1)+s*dot(1,1)))
def worley(u,v,seed=43):
 tree=cKDTree(np.random.default_rng(seed).random((240,2)),boxsize=1)
 return tree.query(np.stack([u%1,v%1],-1))[0]*15
def fbm(u,v,f=4,seed=7,kind='normal'):
 out=0;w=1.
 for k in range(6):
  z=perlin(u,v,f<<k,seed+k)
  if kind=='ridged':
   z=(1-abs(z))**2*w
   w=np.clip(1.7*z,0,1)
  if kind=='billow':z=abs(z)
  out+=z*(.5**k)
  u,v=v+.17,-u+.24
 return out
def curl(field):
 return np.stack([np.roll(field,1,0)-np.roll(field,-1,0),np.roll(field,-1,1)-np.roll(field,1,1)],-1)
def warp(u,v):
 for s in [18,52]:
  u,v=u+.1*fbm(u,v,3,s),v+.1*fbm(u,v,3,s+6)
 return u,v
def pack(name,*channels):
 Image.fromarray(np.uint8(255*np.clip(np.stack(channels,-1),0,1))).save(dest/(name+'.png'))
u,v=warp(x,y)
ridge=fbm(u,v,5,7,'ridged')
f=fbm(x,y)
flowdir=curl(f)
pack('noise',value(x,y)*.4+.5,perlin(x,y)*.5+.5,worley(x,y)*.64,f*.42+.5)
pack('gust',flowdir[:,:,0]*4+.5,flowdir[:,:,1]*4+.5,fbm(x,y,5,66,'billow')*.74,ridge*.55)
h=.6*ridge+1.02*fbm(u,v,2,73)+.13*f
def roll(m,d):return np.roll(m,d,(0,1))
dirs=[(1,0),(-1,0),(0,1),(0,-1)]
flow=np.zeros_like(h);water=flow.copy();sed=flow.copy()
for k in range(42):
 water+=.004
 level=h+water
 drops=[np.maximum(level-roll(level,d),0) for d in dirs]
 total=sum(drops)+1.e-9
 flux=np.minimum(water*.6,.23*total)
 flow+=flux
 capacity=flux*total*8.
 moved=(capacity-sed)*.14
 h-=moved;sed+=moved
 advected=flux*sed/np.maximum(water,1.e-9)
 water=(water-flux+sum(roll(flux*q/total,(-a,-b)) for q,(a,b) in zip(drops,dirs)))*.88
 sed+=sum(roll(advected*q/total,(-a,-b)) for q,(a,b) in zip(drops,dirs))-advected
 # Thermal mass transfer above the angle of repose.
 for d in dirs:
  slip=np.maximum(h-roll(h,d)-.032,0)*.09
  h+=roll(slip,(-d[0],-d[1]))-slip
h+=sed
slope=np.hypot(*np.gradient(h))*24
curve=blur(h,3,mode='wrap')-h
wet=blur(flow,1,mode='wrap')*1.3+.35-.43*h+curve*3
pack('drain',h*.31+.5,slope,curve*7+.5,wet)
pack('flow',flow*1.9,wet,.5+f*.37)
for fun in [perlin,value,worley,fbm]:
 assert np.allclose(fun(x[:4],y[:4]),fun(x[:4]+1,y[:4]-1))
