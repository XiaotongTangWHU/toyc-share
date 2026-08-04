#!/bin/bash
set -euo pipefail
mkdir -p test/out

files=(opt_constfold opt_dce opt_unreach opt_hoist)

for f in "${files[@]}"; do
  echo "--- Testing $f ---"
  dune exec -- ./bin/main.exe --debug < test/${f}.tc > test/out/${f}.noopt.ir 2>&1 || { echo "Failed to run no-opt for $f"; continue; }
  dune exec -- ./bin/main.exe -opt --debug < test/${f}.tc > test/out/${f}.opt.ir 2>&1 || { echo "Failed to run opt for $f"; continue; }
  if diff -u test/out/${f}.noopt.ir test/out/${f}.opt.ir >/dev/null; then
    echo "No IR changes for $f (optimization did not alter IR)"
  else
    echo "IR changed for $f (see diff):"
    diff -u test/out/${f}.noopt.ir test/out/${f}.opt.ir || true
  fi
  echo

done

echo "Tests complete. Inspect test/out/*.ir for details."
