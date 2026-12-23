#!/bin/bash
#SBATCH -J MoS2opt
#SBATCH -p bcores48
#SBATCH -N 1
#SBATCH -n 48
#SBATCH --reservation=qc119_30
#SBATCH -t 04:00:00
umask 077
source /data/home/qc119/software/vasp.6.6.1/env.sh
export I_MPI_ADJUST_REDUCE=3
set -e
mpirun -np 48 vasp_std > run.log 2>&1
grep 'reached required accuracy' OUTCAR
