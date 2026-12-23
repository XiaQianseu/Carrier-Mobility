#!/usr/bin/env bash
# Run inside an allocated compute job or a suitable local environment.
# Usage: bash run-vasp.sh STAGE PROJECT_DIRECTORY [TRANSPORT_DIRECTORY]
set -euo pipefail
stage=${1:?choose relax, elph or transport}
project=${2:?provide project directory}
case "$stage" in
    relax|elph) folder=$stage ;;
    transport) folder=${3:?provide transport directory, e.g. fd180} ;;
    *) echo "Unknown stage: $stage" >&2; exit 2 ;;
esac
cd "$project/$folder"
for file in INCAR POSCAR POTCAR KPOINTS; do test -s "$file"; done
if [[ $stage == transport ]]; then
    test -s KPOINTS_ELPH
    if [[ ! -e phelel_params.hdf5 ]]; then
        ln -s ../elph/phelel_params.hdf5 .
    fi
    test -s phelel_params.hdf5
fi
if [[ -e OUTCAR ]]; then
    echo "OUTCAR already exists; use a new run directory or archive the previous output." >&2
    exit 2
fi
"${MPIEXEC:-mpirun}" -np "${RANKS:-24}" "${VASP_EXE:-vasp_std}" > run.log 2>&1
grep 'General timing' OUTCAR
case "$stage" in
    elph) test -s phelel_params.hdf5; test -s CONTCAR_ELPH ;;
    transport) grep -A 4 'Transport for self-energy accumulator' OUTCAR ;;
esac
