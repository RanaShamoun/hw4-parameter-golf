# Phase 3 Ready: Final Stack & Leave-One-Out Ablations

## ✅ Setup Complete

All 9 configuration files have been created for Phase 3:

### Full Stack (3 seeds)
- `configs/stack/final_stack_swiglu_rope_seed42.yaml`
- `configs/stack/final_stack_swiglu_rope_seed123.yaml`
- `configs/stack/final_stack_swiglu_rope_seed999.yaml`

### Leave-One-Out: SwiGLU Only (3 seeds)
- `configs/stack/final_stack_swiglu_only_seed42.yaml`
- `configs/stack/final_stack_swiglu_only_seed123.yaml`
- `configs/stack/final_stack_swiglu_only_seed999.yaml`

### Leave-One-Out: Rope Scaling Only (3 seeds)
- `configs/stack/final_stack_rope_only_seed42.yaml`
- `configs/stack/final_stack_rope_only_seed123.yaml`
- `configs/stack/final_stack_rope_only_seed999.yaml`

## 📊 Phase 2 Summary (What We Know Works)

| Technique | Mean BPB | Improvement | Status |
|-----------|----------|-------------|--------|
| **Baseline** | 1.6382 ± 0.0023 | — | ✅ 3 seeds complete |
| **SwiGLU** | 1.6261 ± 0.0001 | **+0.0121** | ✅ Strong signal |
| **Rope Scaling** | 1.6356 ± 0.0018 | +0.0026 | ✅ Modest signal |

## 🎯 Phase 3 Hypothesis

**Combined Effect**: SwiGLU + Rope Scaling should achieve **~1.6232 BPB** (if effects are additive)

**Leave-one-out predictions**:
- SwiGLU only: ~1.6261 BPB (rope removed, SwiGLU contribution unchanged)
- Rope only: ~1.6356 BPB (SwiGLU removed, rope contribution unchanged)

**Interaction analysis**: Any deviation from these predictions indicates synergy/interference.

## 🚀 Ready to Execute

To run Phase 3 training, use these commands:

### Full Stack Training (9 runs total)

```bash
# Full Stack - Seed 42
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed42.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed42

# Full Stack - Seed 123
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed123.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed123

# Full Stack - Seed 999
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_rope_seed999.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed999

# SwiGLU Only - Seed 42
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed42.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/swiglu_only_seed42

# SwiGLU Only - Seed 123
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed123.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/swiglu_only_seed123

# SwiGLU Only - Seed 999
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_swiglu_only_seed999.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/swiglu_only_seed999

# Rope Only - Seed 42
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed42.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/rope_only_seed42

# Rope Only - Seed 123
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed123.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/rope_only_seed123

# Rope Only - Seed 999
python3 -m nanolm.train --config ~/Documents/hw4-parameter-golf/configs/stack/final_stack_rope_only_seed999.yaml run_dir=~/Documents/hw4-parameter-golf/results/phase3/rope_only_seed999
```

## 📈 Expected Timeline

- **Per run**: ~1.6 minutes
- **Total (9 runs)**: ~14 minutes
- **With overhead**: ~20-25 minutes

## 📝 After Phase 3 Completes

1. **Extract Results**:
```bash
cd ~/Documents/hw4-parameter-golf && python3 << 'EOF'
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
```

2. **Measure Model Size**:
```bash
cd ~/Documents/hw3-llm/DeepDataMiningLearning/llm/nanolm
python -m nanolm.compress out_path=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed42
```

3. **Document Findings** in report

## ✨ Next Phase: Report Writing

After Phase 3 completes and results are verified:
- Analyze interaction effects
- Write 6-8 page report
- Create leaderboard submission
- Measure artifact sizes at different quantization levels

---

**Status**: ✅ Ready for execution
**Estimated completion**: ~20-25 minutes
**Success criteria**: All 9 runs complete with consistent BPB improvements
