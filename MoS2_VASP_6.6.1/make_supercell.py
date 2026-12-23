from pathlib import Path
import numpy as np
s=Path('relax/CONTCAR').read_text().splitlines()
a=np.array([x.split() for x in s[2:5]],float)*float(s[1])
assert np.allclose(a[2],[0,0,20]) and np.max(abs(a[:2,2]))<1e-6
assert s[5].split()==['Mo','S'] and s[6].split()==['1','2'] and s[7].lower().startswith('d')
assert abs(np.linalg.norm(a[0])-np.linalg.norm(a[1]))<1e-5
p=np.array([x.split()[:3] for x in s[8:11]],float)
with open('elph/POSCAR','x') as f:
 print('MoS2 1H relaxed 3x3x1\n1.0',file=f)
 np.savetxt(f,a*[ [3],[3],[1] ],fmt='%.14f')
 print('Mo S\n9 18\nDirect',file=f)
 for r in p:
  for i in range(3):
   for j in range(3):
    print(*((r+[i,j,0])/[3,3,1]),file=f)
