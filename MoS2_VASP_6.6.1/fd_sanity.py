import numpy as np,h5py,sys
for d in sys.argv[1:]:
 with h5py.File(d+'/vaspout.h5') as h:
  g=h['results/electron_phonon/electrons']
  t=g['transport_1']
  w=g['eigenvalues/kpoints_symmetry_weight'][()].flatten()
  e=g['eigenvalues/eigenvalues'][0]
  kT=300*8.617333262e-5
  fac=20e16/t['cell_volume'][()]
  def net(mu):
   occ=2/(1+np.exp(np.clip((e-mu)/kT,-700,700)))
   return (w.dot(occ.sum(1))-24)*fac
  lo,hi=-1,0
  for i in range(60):
   mid=(hi+lo)/2
   if net(mid)>1e12:hi=mid
   else:lo=mid
  print(d,'FD target mu',mid,'actual mu',t['mu'][0],'FD net at actual mu',net(t['mu'][0]))
