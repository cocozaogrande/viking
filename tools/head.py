"""Extract only the CC0 MakeHuman HM08 head; scale to metres and bake smooth normals."""
import sys
from pathlib import Path
import numpy as np
src=Path(sys.argv[1]).read_text()
assert 'explicitly released as CC0' in src
v=np.array([list(map(float,l.split()[1:])) for l in src.splitlines() if l.startswith('v ')])
faces=[]
for l in src.split('g body\n')[1].split('\ng ')[0].splitlines():
 if not l.startswith('f '):continue
 f=[int(i.split('/')[0])-1 for i in l.split()[1:]]
 if min(v[f,1])<5.94:continue
 for i in range(1,len(f)-1):faces.append([f[0],f[i],f[i+1]])
idx=np.unique(faces)
xyz=(v[idx]-[0,6.15,.50])*[-.118,.113,-.113]
# Wider jaw and stronger supraorbital ridge than the neutral base.
x,y,z=xyz.T
x*=1+.106*np.exp(-((y-.044)/.038)**2)
z-=.005*np.exp(-((y-.143)/.014)**2)*(z<-.06)
faces=np.searchsorted(idx,faces)
normals=np.zeros_like(xyz)
for a,b,c in faces:normals[[a,b,c]]+=np.cross(xyz[b]-xyz[a],xyz[c]-xyz[a])
normals/=np.maximum(1.e-12,np.linalg.norm(normals,axis=1,keepdims=True))
with open('game/head.obj','w') as f:
 f.write(src.split('v -')[0])
 np.savetxt(f,xyz,fmt='v %.6f %.6f %.6f')
 np.savetxt(f,normals,fmt='vn %.5f %.5f %.5f')
 for face in faces:f.write('f '+' '.join(f'{n+1}//{n+1}' for n in face)+'\n')
