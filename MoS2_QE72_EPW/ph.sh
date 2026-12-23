#!/bin/bash
#SBATCH -J MoQEph
#SBATCH -p bcores48
#SBATCH -N 1
#SBATCH -n 48
#SBATCH --reservation=qc119_30
#SBATCH -t 15:00:00
umask 077
source /data/home/qc119/software/qe-7.2-epw/env.sh
ulimit -s unlimited
set -e
cd phonons
mpirun -np 48 pw.x -nk 6 -in scf.in > scf.out 2>&1
grep 'convergence has been achieved' scf.out
mpirun -np 48 ph.x -nk 6 -in ph.in > ph.out 2>&1
grep 'JOB DONE' ph.out
