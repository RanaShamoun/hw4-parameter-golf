#!/bin/bash
# Phase 3 Execution Script: Final Stack + Leave-One-Out Ablations
# Total: 9 runs (3 full stack + 3 SwiGLU only + 3 Rope only)
# Expected time: ~20-25 minutes

set -e

# Navigate to nanolm directory where the module is installed
cd ~/Documents/hw3-llm/DeepDataMiningLearning/llm

echo "=================================================="
echo "PHASE 3: Final Stack & Leave-One-Out Ablations"
echo "=================================================="
echo ""

# Create phase3 results directory if it doesn't exist
mkdir -p ~/Documents/hw4-parameter-golf/results/phase3

echo "🚀 Starting 9 training runs..."
echo ""

# Full Stack Training (3 seeds)
echo "📍 Run 1/9: Full Stack - Seed 42"
python3 -m nanolm.train -c ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed42.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed42

echo "📍 Run 2/9: Full Stack - Seed 123"
python3 -m nanolm.train -c ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed123.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed123

echo "📍 Run 3/9: Full Stack - Seed 999"
python3 -m nanolm.train -c ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed999.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed999

# SwiGLU Only (3 seeds)
echo "📍 Run 4/9: SwiGLU Only - Seed 42"
python3 -m nanolm.train -c ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed42.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/swiglu_only_seed42

echo "📍 Run 5/9: SwiGLU Only - Seed 123"
python3 -m nanolm.train -c ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed123.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/swiglu_only_seed123

echo "📍 Run 6/9: SwiGLU Only - Seed 999"
python3 -m nanolm.train -c ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed999.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/swiglu_only_seed999

# Rope Only (3 seeds)
echo "📍 Run 7/9: Rope Only - Seed 42"
python3 -m nanolm.train -c ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed42.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/rope_only_seed42

echo "📍 Run 8/9: Rope Only - Seed 123"
python3 -m nanolm.train -c ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed123.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/rope_only_seed123

echo "📍 Run 9/9: Rope Only - Seed 999"
python3 -m nanolm.train -c ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed999.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/rope_only_seed999

echo ""
echo "✅ All Phase 3 runs completed!"
echo ""

# Extract and display results
python3 << 'EOF'
import json
from pathlib import Path
from collections import defaultdict

phase3_results = defaultdict(list)
for metrics_file in sorted(Path("results/phase3").glob("*/metrics.json")):
    with open(metrics_file) as f:
        data = json.load(f)
    
    name = data.get("name", "unknown")
    bpb = data.get("val_bpb", 0)
    group = "_".join(name.split("_")[:-1])
    phase3_results[group].append((name, bpb))

baseline = 1.638219
swiglu_improvement = 0.012126
rope_improvement = 0.002594

print("\n" + "="*70)
print("PHASE 3 RESULTS ANALYSIS")
print("="*70)

for group in sorted(phase3_results.keys()):
    results = phase3_results[group]
    bpbs = [bpb for _, bpb in results]
    mean = sum(bpbs) / len(bpbs)
    std = (sum((x - mean)**2 for x in bpbs) / len(bpbs))**0.5
    
    if "final_stack" in group:
        expected = baseline - swiglu_improvement - rope_improvement
        interaction = mean - expected
        print(f"\n📊 FULL STACK:")
        print(f"   Actual BPB:      {mean:.6f} ± {std:.6f}")
        print(f"   Expected BPB:    {expected:.6f}")
        print(f"   Interaction:     {interaction:+.6f} {'(synergy)' if interaction < 0 else '(interference)'}")
    elif "swiglu_only" in group:
        expected = baseline - swiglu_improvement
        print(f"\n📊 SwiGLU ONLY:")
        print(f"   Actual BPB:      {mean:.6f} ± {std:.6f}")
        print(f"   Expected BPB:    {expected:.6f}")
        print(f"   Match:           {'✓' if abs(mean - expected) < 0.001 else '✗'}")
    elif "rope_only" in group:
        expected = baseline - rope_improvement
        print(f"\n📊 ROPE ONLY:")
        print(f"   Actual BPB:      {mean:.6f} ± {std:.6f}")
        print(f"   Expected BPB:    {expected:.6f}")
        print(f"   Match:           {'✓' if abs(mean - expected) < 0.001 else '✗'}")

print("\n" + "="*70)

EOF

echo ""
echo "🎯 Next steps:"
echo "1. Review results above for interaction effects"
echo "2. Measure model size: python -m nanolm.compress out_path=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed42"
echo "3. Write final report (6-8 pages)"
echo "4. Create leaderboard submission"
