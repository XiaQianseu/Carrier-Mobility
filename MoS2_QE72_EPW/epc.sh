#!/bin/bash
#SBATCH -J MoEPC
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
grep 'JOB DONE' ph.out
mkdir save
cp -r _ph0/mos.phsave save/
for i in $(seq 1 $(awk 'NR==2{print $1}' mos.dyn0)); do
 cp mos.dyn$i save/mos.dyn_q$i
 d=_ph0
 if test $i -gt 1; then d=_ph0/mos.q_$i; fi
 test -s $d/mos.dvscf1
 cp $d/mos.dvscf1 save/mos.dvscf_q$i
done
cd ../coarse
mpirun -np 24 epw.x -npool 24 -in epc.in > epc.out 2>&1
grep 'Total program execution' epc.out
for i in crystal.fmt epwdata.fmt vmedata.fmt mos.epmatwp mos.ukk; do test -s $i; done
