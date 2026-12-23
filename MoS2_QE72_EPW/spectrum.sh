#!/bin/bash
#SBATCH -J MoDisp
#SBATCH -p bcores48
#SBATCH -N 1
#SBATCH -n 1
#SBATCH --reservation=qc119_30
#SBATCH -t 15:00:00
umask 077
source /data/home/qc119/software/qe-7.2-epw/env.sh
ulimit -s unlimited
set -e
cd spectrum
cp ../phonons/mos.dyn* .
mpirun -np 1 q2r.x -in q2r.in > q2r.out 2>&1
mpirun -np 1 matdyn.x -in matdyn.in > matdyn.out 2>&1
test -s mos.freq
