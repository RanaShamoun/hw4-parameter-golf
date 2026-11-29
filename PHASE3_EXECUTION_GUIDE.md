# Phase 3: Final Stack Ablation - Execution Guide

## Phase 2 Results Summary
Based on completed ablations:

| Technique | Mean BPB | Improvement | Status |
|-----------|----------|-------------|--------|
| **Baseline** | 1.6382 ± 0.0023 | — | Complete (3 seeds) |
| **SwiGLU** | 1.6261 ± 0.0001 | **+0.0121** | ✅ Strong, Run |
| **Rope Scaling** | 1.6356 ± 0.0018 | +0.0026 | ✅ Modest, Include for comparison |
| **MoE Mini** | ⏳ Not yet run | TBD | Need to run |
| **Norm Bias** | ⏳ Not yet run | TBD | Need to run |

## Recommended Phase 3 Strategy

### Option A: Conservative (Recommended)
- **Final Stack**: SwiGLU + Rope Scaling (both show improvement)
- **Leave-One-Out**:
  - Stack without SwiGLU (Rope Scaling only)
  - Stack without Rope Scaling (SwiGLU only)
- **Total runs**: 3 stack + 3 rope_only + 3 swiglu_only = 9 runs

### Option B: Ambitious (if time/budget allows)
- First complete MoE and Norm_bias ablations from Phase 2
- Then combine best 3 techniques for final stack
- Run full leave-one-out ablations

## Recommended Execution: OPTION A (Conservative)

### Step 1: Create Phase 3 Configuration Files

**A. Final Stack (SwiGLU + Rope Scaling)**

```bash
# Create seed42 version
cat > ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed42.yaml << 'ENDFILE'
defaults: [../../../hw3-llm/DeepDataMiningLearning/llm/nanolm/configs/laptop/L5_golf_mini.yaml]
name: final_stack_swiglu_rope_seed42
seed: 42
model:
  mlp: swiglu
  mlp_mult: 2.67
  rope_scaling: "linear"
  rope_scale: 32.0
ENDFILE

# Create seed123 version
sed 's/seed42/seed123/g; s/seed: 42/seed: 123/' ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed42.yaml > ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed123.yaml

# Create seed999 version
sed 's/seed42/seed999/g; s/seed: 42/seed: 999/' ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed42.yaml > ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed999.yaml
```

**B. Leave-One-Out: SwiGLU Only**

```bash
cat > ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed42.yaml << 'ENDFILE'
defaults: [../../../hw3-llm/DeepDataMiningLearning/llm/nanolm/configs/laptop/L5_golf_mini.yaml]
name: final_stack_swiglu_only_seed42
seed: 42
model:
  mlp: swiglu
  mlp_mult: 2.67
ENDFILE

sed 's/seed42/seed123/g; s/seed: 42/seed: 123/' ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed42.yaml > ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed123.yaml
sed 's/seed42/seed999/g; s/seed: 42/seed: 999/' ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed42.yaml > ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed999.yaml
```

**C. Leave-One-Out: Rope Scaling Only**

```bash
cat > ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed42.yaml << 'ENDFILE'
defaults: [../../../hw3-llm/DeepDataMiningLearning/llm/nanolm/configs/laptop/L5_golf_mini.yaml]
name: final_stack_rope_only_seed42
seed: 42
model:
  rope_scaling: "linear"
  rope_scale: 32.0
ENDFILE

sed 's/seed42/seed123/g; s/seed: 42/seed: 123/' ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed42.yaml > ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed123.yaml
sed 's/seed42/seed999/g; s/seed: 42/seed: 999/' ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed42.yaml > ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed999.yaml
```

### Step 2: Training Runs (9 total, run in this order)

**Full Stack (3 seeds)**
```bash
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed42.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed42

python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed123.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed123

python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed999.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed999
```

**Leave-One-Out: SwiGLU Only (3 seeds)**
```bash
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed42.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/swiglu_only_seed42

python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed123.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/swiglu_only_seed123

python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed999.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/swiglu_only_seed999
```

**Leave-One-Out: Rope Only (3 seeds)**
```bash
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed42.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/rope_only_seed42

python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed123.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/rope_only_seed123

python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed999.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/rope_only_seed999
```

### Step 3: Extract Results

After all 9 runs complete:
```bash
cd ~/Documents/hw4-parameter-golf && python3 << 'EOF'
import json
from pathlib import Path

phase3_results = {}
for metrics_file in sorted(Path("results/phase3").glob("*/metrics.json")):
    with open(metrics_file) as f:
        data = json.load(f)
    
    name = data.get("name", "unknown")
    bpb = data.get("val_bpb", 0)
    phase3_results[name] = bpb

print("\n📊 PHASE 3 RESULTS:")
print("="*60)
for name in sorted(phase3_results.keys()):
    print(f"{name:40} BPB: {phase3_results[name]:.6f}")

# Compute means
from collections import defaultdict
groups = defaultdict(list)
for name, bpb in phase3_results.items():
    group = "_".join(name.split("_")[:-1])
    groups[group].append(bpb)

print("\n📈 AGGREGATED RESULTS:")
print("="*60)
for group in sorted(groups.keys()):
    bpbs = groups[group]
    mean = sum(bpbs) / len(bpbs)
    std = (sum((x - mean)**2 for x in bpbs) / len(bpbs))**0.5
    print(f"{group:40} {mean:.6f} ± {std:.6f}")

print("\n✅ ADDITIVITY ANALYSIS:")
print("="*60)
baseline_bpb = 1.638219
swiglu_improvement = 0.012126
rope_improvement = 0.002594
expected_stack_bpb = baseline_bpb - swiglu_improvement - rope_improvement

for group in sorted(groups.keys()):
    bpbs = groups[group]
    mean = sum(bpbs) / len(bpbs)
    
    if "final_stack" in group:
        print(f"Full Stack (actual):       {mean:.6f}")
        print(f"Full Stack (expected):     {expected_stack_bpb:.6f}")
        print(f"Interaction effect:        {(mean - expected_stack_bpb):+.6f}")
    elif "swiglu_only" in group:
        print(f"\nSwiGLU only (actual):      {mean:.6f}")
        print(f"SwiGLU only (expected):    {baseline_bpb - swiglu_improvement:.6f}")
    elif "rope_only" in group:
        print(f"\nRope only (actual):        {mean:.6f}")
        print(f"Rope only (expected):      {baseline_bpb - rope_improvement:.6f}")

EOF
```

## Expected Outcomes

If effects add linearly:
- Full Stack: 1.6232 BPB (baseline - 0.0121 - 0.0026)
- SwiGLU only: 1.6261 BPB (baseline - 0.0121)
- Rope only: 1.6356 BPB (baseline - 0.0026)

## Success Criteria
✅ All 9 Phase 3 runs complete  
✅ BPB improvements match expectations (within ±0.0010)  
✅ No negative interaction effects (or explained if present)  
✅ Artifact size ≤ 6.5 MB  

## Timeline Estimate
- 9 runs × ~1.6 min/run = ~14.4 minutes total
- Plus overhead: ~20 minutes total

