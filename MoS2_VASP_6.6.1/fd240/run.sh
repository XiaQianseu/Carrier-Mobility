#!/bin/bash
#SBATCH -J MSfd240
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
mpirun -np 24 vasp_std > run.log 2>&1
grep 'General timing' OUTCAR
grep -i -A 10 'mob cm' OUTCAR | tail -30
/data/home/qc119/anaconda3/bin/python ../mesh_report.py . > result.txt
