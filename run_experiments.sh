#!/bin/bash
set -e

for op in 1 2 3 4 5 6; do
    issue=$((7-op))

    for t in 1 2 4 8; do
        dir="results/op${op}_issue${issue}_t${t}"
        mkdir -p "$dir"

        echo "Running opLat=$op issueLat=$issue threads=$t"

        ~/gem5/build/X86/gem5.opt \
        --outdir="$dir" \
        ~/gem5/configs/deprecated/example/se.py \
        --cpu-type=X86MinorCPU \
        --num-cpus="$t" \
        --caches --l2cache \
        --mem-size=512MB \
        --cmd="$HOME/Assignment-6-TLP/daxpy" \
        --options="$t" \
        -P "system.cpu[0:${t}].executeFuncUnits.funcUnits[4].opLat=${op}" \
        -P "system.cpu[0:${t}].executeFuncUnits.funcUnits[4].issueLat=${issue}" \
        > "$dir/run.log" 2>&1

        grep -q "Checksum: 147456.00" "$dir/run.log"

        python3 - "$dir" "$op" "$issue" "$t" <<'PY'
import configparser
import sys

folder, op, issue, threads = sys.argv[1:]
c = configparser.ConfigParser()
c.read(folder + "/config.ini")

for i in range(int(threads)):
    cpu = "system.cpu" if int(threads) == 1 else f"system.cpu{i}"
    unit = cpu + ".executeFuncUnits.funcUnits4"
    assert c[unit]["opLat"] == op
    assert c[unit]["issueLat"] == issue
    assert any(s.startswith(unit + ".") and
               c[s].get("opClass") == "FloatAdd"
               for s in c.sections())

print("Configuration verified")
PY

        echo "Completed: $dir"
    done
done

echo "ALL 24 EXPERIMENTS COMPLETED"
