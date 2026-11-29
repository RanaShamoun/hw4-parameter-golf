#!/bin/bash

echo "========================================================================"
echo "Phase 2 Ablation Study - Live Monitor"
echo "========================================================================"
echo "Updated: $(date)"
echo ""

# Count completed runs
completed=$(find /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations -name "metrics.json" | wc -l)
total=12

echo "Progress: $completed / $total ablations completed"
echo ""

echo "Completed Results:"
for f in /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/*/metrics.json; do
  if [ -f "$f" ]; then
    name=$(basename $(dirname "$f"))
    bpb=$(grep '"val_bpb"' "$f" | head -1 | grep -o '[0-9.]*' | head -1)
    if [ -n "$bpb" ]; then
      printf "  %-40s BPB=%.6f\n" "$name:" "$bpb"
    fi
  fi
done

echo ""
echo "Current Running Job:"
ps aux | grep nanolm.train | grep -v grep | head -1 || echo "  (none)"

echo ""
echo "Commands:"
echo "  Monitor log: tail -f /tmp/phase2_simple.log"
echo "  Kill runner: pkill -f run_phase2_simple.sh"
echo ""

