#!/bin/bash
set -euo pipefail
mkdir -p test/out

# 可根据项目实际 CLI 修改下面两个标志
SSA_FLAG="--dump-ssa"
REGALLOC_FLAG="--dump-regalloc"

files=(simple_arith branch_phi loop_phi reg_pressure func_calls)

for f in "${files[@]}"; do
  echo "--- Testing $f ---"
  dune exec -- ./bin/main.exe --debug < test/${f}.tc > test/out/${f}.noopt.ssa 2>&1 || { echo "Failed to dump SSA for $f"; continue; }
  dune exec -- ./bin/main.exe $REGALLOC_FLAG --debug < test/${f}.tc > test/out/${f}.regalloc 2>&1 || { echo "Failed to dump regalloc for $f"; continue; }
  echo

done

echo "Tests complete. Inspect test/out/*.{ssa,regalloc} for details."
