import sys,h5py,numpy as np
print('mesh T_K delta_eV net_cm-2 ne_cm-2 nh_cm-2 mu_xx mu_yy sigma_xx sigma_yy tau_s mu_eV')
for d in sys.argv[1:]:
 with h5py.File(d+'/vaspout.h5') as f:
  g=f['results/electron_phonon/electrons']
  t=g['transport_1']; s=g['self_energy_1']
  assert np.isfinite(s['selfen_fan'][()]).all(), 'invalid self-energy'
  fac=20e16/t['cell_volume'][()]
  a=t['mobility'][0]; b=t['e_conductivity'][0]
  row=[t['temps'][0],s['delta'][()],(t['n'][0]-t['n0'][()])*fac,t['ne'][0]*fac,t['nh'][0]*fac,a[0,0],a[1,1],b[0,0],b[1,1],t['tau_average'][0],t['mu'][0]]
  assert np.isfinite(row).all() and min(row[5:9])>0
  print(open(d+'/KPOINTS_ELPH').readlines()[3].split()[0],*['%.9g'%x for x in row])
