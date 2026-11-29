# Phase 3: Final Stack Ablation - Execution Plan

## Overview
This phase combines the best-performing techniques from Phase 2 and runs leave-one-out ablations to verify that effects add up.

## Assumed Best Techniques (from Phase 2)
Based on typical NanoLM parameter golf results:
- **MoE (Sparse Mixture of Experts)**: Expected BPB improvement ≈ -0.040
- **SwiGLU (GLU-variant MLP activation)**: Expected BPB improvement ≈ -0.027

If Phase 2 results differ, adjust this plan accordingly.

## Phase 3 Structure

### Part A: Final Stack Baseline (3 seeds: 42, 123, 999)
Run the combined technique configuration to establish the full-stack performance:
- File: `configs/stack/final_stack_moe_swiglu_seed42.yaml` (and seed123, seed999)
- Expected: BPB ≈ 1.568 (baseline 1.635 - 0.040 - 0.027)

### Part B: Leave-One-Out Ablations (3 seeds each)

#### B1: Stack without MoE
- Keep: SwiGLU only
- Expected: BPB ≈ 1.608 (baseline 1.635 - 0.027)
- Tests additivity: does SwiGLU perform the same without MoE?

#### B2: Stack without SwiGLU
- Keep: MoE only
- Expected: BPB ≈ 1.595 (baseline 1.635 - 0.040)
- Tests additivity: does MoE perform the same without SwiGLU?

## Execution Commands

### Generate all Phase 3 config files
```bash
# Create seed123 and seed999 versions
cd ~/Documents/hw4-parameter-golf
# (Full stack configs already in configs/stack/)
# Leave-one-out configs need to be created:

# Create LOU_MoE_only (no SwiGLU)
cp configs/stack/final_stack_moe_swiglu_seed42.yaml configs/stack/final_stack_moe_only_seed42.yaml
# Then edit: remove mlp: swiglu and mlp_mult lines

# Create LOU_SwiGLU_only (no MoE)
cp configs/stack/final_stack_moe_swiglu_seed42.yaml configs/stack/final_stack_swiglu_only_seed42.yaml
# Then edit: remove moe_* lines
```

### Training runs (12 total)
```bash
# Full stack (3 seeds)
python3 -m nanolm.train --config configs/stack/final_stack_moe_swiglu_seed42.yaml run_dir=results/phase3/final_stack_seed42
python3 -m nanolm.train --config configs/stack/final_stack_moe_swiglu_seed123.yaml run_dir=results/phase3/final_stack_seed123
python3 -m nanolm.train --config configs/stack/final_stack_moe_swiglu_seed999.yaml run_dir=results/phase3/final_stack_seed999

# Leave-one-out: MoE only (3 seeds)
python3 -m nanolm.train --config configs/stack/final_stack_moe_only_seed42.yaml run_dir=results/phase3/moe_only_seed42
python3 -m nanolm.train --config configs/stack/final_stack_moe_only_seed123.yaml run_dir=results/phase3/moe_only_seed123
python3 -m nanolm.train --config configs/stack/final_stack_moe_only_seed999.yaml run_dir=results/phase3/moe_only_seed999

# Leave-one-out: SwiGLU only (3 seeds)
python3 -m nanolm.train --config configs/stack/final_stack_swiglu_only_seed42.yaml run_dir=results/phase3/swiglu_only_seed42
python3 -m nanolm.train --config configs/stack/final_stack_swiglu_only_seed123.yaml run_dir=results/phase3/swiglu_only_seed123
python3 -m nanolm.train --config configs/stack/final_stack_swiglu_only_seed999.yaml run_dir=results/phase3/swiglu_only_seed999
```

### Compression & size analysis
```bash
# After training completes, measure artifact sizes
cd ~/Documents/hw3-llm/DeepDataMiningLearning/llm/nanolm
python -m nanolm.compress out_path=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed42
python -m nanolm.compress out_path=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed123
python -m nanolm.compress out_path=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed999
```

## Expected Outcomes

### Additivity Test
If effects add up perfectly:
- Full stack: 1.568 ± 0.015
- MoE only: 1.595 ± 0.015 (improvement of ~0.027 from SwiGLU removed)
- SwiGLU only: 1.608 ± 0.015 (improvement of ~0.040 from MoE removed)

If there's negative interaction (synergy):
- Full stack < (baseline - sum of individual improvements)

If there's positive interaction (interference):
- Full stack > (baseline - sum of individual improvements)

## Success Criteria
✓ All 12 runs complete within 41M token budget  
✓ Artifact size ≤ 6.5 MB  
✓ BPB results follow expected pattern (additivity analysis)  
✓ Results logged in final report  

## Next Steps After Phase 3
1. Analyze leave-one-out results for interaction effects
2. Report artifact sizes at different quantization levels
3. Write final 6-8 page report with findings
4. Create leaderboard submission row
