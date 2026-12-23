#!/bin/bash
#SBATCH -J MoS2ep
#SBATCH -p bcores48
#SBATCH -N 1
#SBATCH -n 48
#SBATCH --reservation=qc119_30
#SBATCH -t 12:00:00
umask 077
source /data/home/qc119/software/vasp.6.6.1/env.sh
export I_MPI_ADJUST_REDUCE=3
set -e
ulimit -s unlimited
cd elph
mpirun -np 48 vasp_std > run.log 2>&1
grep 'General timing' OUTCAR
test -s phelel_params.hdf5
test -s CONTCAR_ELPH
cd ../transport
cp ../elph/CONTCAR_ELPH POSCAR
ln -s ../elph/phelel_params.hdf5 .
mpirun -np 24 vasp_std > run.log 2>&1
grep 'General timing' OUTCAR
grep -i -A 10 'mob cm' OUTCAR | tail -30
