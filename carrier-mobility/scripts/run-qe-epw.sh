#!/usr/bin/env bash
# Run within the selected compute allocation after loading QE/EPW.
# Usage: bash run-qe-epw.sh STAGE PROJECT_DIRECTORY [TRANSPORT_DIRECTORY]
set -euo pipefail
stage=${1:?choose phonons, nscf, wannier, epc or transport}
project=${2:?provide project directory}
prefix=${PREFIX:-mos}
ranks=${RANKS:-24}
pools=${POOLS:-12}
epw_pools=${EPW_POOLS:-$ranks}
run_pw() {
    "${MPIEXEC:-mpirun}" -np "$ranks" "${PW_EXE:-pw.x}" -nk "$pools" -in "$1.in" > "$1.out" 2>&1
    grep 'JOB DONE' "$1.out"
}
run_epw() {
    "${MPIEXEC:-mpirun}" -np "$ranks" "${EPW_EXE:-epw.x}" -npool "$epw_pools" -in "$1.in" > "$1.out" 2>&1
    grep 'Total program execution' "$1.out"
}
need_fresh_output() {
    for output in "$@"; do
        if [[ -e $output ]]; then
            echo "$output already exists; use a fresh run directory or archive the previous output." >&2
            exit 2
        fi
    done
}
cd "$project"
case "$stage" in
    phonons)
        cd phonons
        need_fresh_output scf.out ph.out
        run_pw scf
        "${MPIEXEC:-mpirun}" -np "$ranks" "${PH_EXE:-ph.x}" -nk "$pools" -in ph.in > ph.out 2>&1
        grep 'JOB DONE' ph.out
        ;;
    nscf)
        cd coarse
        need_fresh_output scf.out nscf.out
        run_pw scf
        run_pw nscf
        ;;
    wannier)
        cd coarse
        need_fresh_output wann.out
        run_epw wann
        test -s "$prefix.ukk"
        ;;
    epc)
        cd coarse
        need_fresh_output epc.out
        test -s "$prefix.ukk"
        cd ../phonons
        grep 'JOB DONE' ph.out
        mkdir -p save
        cp -r "_ph0/$prefix.phsave" save/
        count=$(awk 'NR==2 {print $1}' "$prefix.dyn0")
        for ((i=1; i<=count; i++)); do
            cp "$prefix.dyn$i" "save/$prefix.dyn_q$i"
            source_dir=_ph0
            if ((i>1)); then source_dir="_ph0/$prefix.q_$i"; fi
            test -s "$source_dir/$prefix.dvscf1"
            cp "$source_dir/$prefix.dvscf1" "save/$prefix.dvscf_q$i"
        done
        cd ../coarse
        run_epw epc
        for file in crystal.fmt epwdata.fmt vmedata.fmt "$prefix.epmatwp" "$prefix.ukk"; do test -s "$file"; done
        ;;
    transport)
        cd "${3:?provide transport directory, e.g. n12}"
        need_fresh_output epw.out
        for file in crystal.fmt epwdata.fmt vmedata.fmt "$prefix.epmatwp" "$prefix.ukk"; do
            test -s "../coarse/$file"
            if [[ ! -e $file ]]; then ln -s "../coarse/$file" .; fi
            test -s "$file"
        done
        run_epw epw
        grep -A 6 'Elec density' epw.out
        grep -A 6 'Hole density' epw.out
        ;;
    *) echo "Unknown stage: $stage" >&2; exit 2 ;;
esac
