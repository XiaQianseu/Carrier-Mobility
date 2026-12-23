#!/bin/bash
#SBATCH -J MoMob
#SBATCH -p bcores48
#SBATCH -N 1
#SBATCH -n 48
#SBATCH --reservation=qc119_30
#SBATCH -t 15:00:00
umask 077
source /data/home/qc119/software/qe-7.2-epw/env.sh
ulimit -s unlimited
set -e
cd "$1"
for f in crystal.fmt epwdata.fmt vmedata.fmt mos.epmatwp mos.ukk; do
 test -s ../coarse/$f
 ln -s ../coarse/$f .
done
mpirun -np 24 epw.x -npool 24 -in epw.in > epw.out 2>&1
grep 'Total program execution' epw.out
grep -A6 'Elec density' epw.out
test -s mos_elcond_e
