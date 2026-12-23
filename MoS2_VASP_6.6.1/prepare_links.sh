#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
test -s elph/phelel_params.hdf5
for folder in fd60 fd120 fd180 fd240 fd360 transport transport120 transport180; do
    if [[ -L "$folder/phelel_params.hdf5" ]]; then
        test -s "$folder/phelel_params.hdf5"
    elif [[ -e "$folder/phelel_params.hdf5" ]]; then
        test -s "$folder/phelel_params.hdf5"
    else
        ln -s ../elph/phelel_params.hdf5 "$folder/"
    fi
done
