# Phase 3: Decision Framework & Preparation

## Overview

Phase 3 will be executed immediately when Phase 2 completes. This document outlines the decision framework and prepared templates.

## Decision Criteria (Based on Phase 2 Results)

After Phase 2 completes, use this framework to select techniques for the final stack:

### Selection Rules

1. **Individual Technique Performance (ΔBP per technique):**
   - Tier 1 (Best): ΔBP < -0.025 (strong improvement)
   - Tier 2 (Good): -0.025 ≤ ΔBP < -0.010 (moderate improvement)
   - Tier 3 (Marginal): ΔBP ≥ -0.010 (weak improvement)

2. **Stack Composition:**
   - **Minimum:** 1 strong technique (Tier 1)
   - **Target:** 2 techniques (1 strong + 1 moderate/strong)
   - **Maximum:** 3 techniques (avoid diminishing returns)

3. **Parameter Count Trade-off:**
   - Each technique adds parameters; avoid exceeding 6.5 MB budget
   - MoE adds ~100-200 parameters per expert (acceptable)
   - SwiGLU changes MLP structure (no extra parameters, just reshaping)
   - Norm Bias adds minimal parameters

4. **Expected Combined Effect:**
   - Techniques may NOT be fully additive
   - Leave-one-out ablation will verify interaction effects
   - Target: Final stack < 1.55 BPB

## Predicted Scenarios

### Scenario A: MoE dominates (ΔBP ≈ -0.040)
```
Stack: MoE + SwiGLU (if SwiGLU also shows good ΔBP)
Expected: 1.6383 - 0.040 - 0.030 = 1.5683 BPB ✓ TARGET
```

### Scenario B: SwiGLU + RoPE
```
Stack: SwiGLU + RoPE (if MoE underperforms)
Expected: 1.6383 - 0.027 - 0.015 = 1.5968 BPB (marginal)
```

### Scenario C: MoE alone
```
Stack: MoE only (if interactions are negative)
Expected: 1.6383 - 0.040 = 1.5983 BPB ✓ TARGET
```

### Scenario D: Nothing works well
```
Stack: Continue exploring (adjust hyperparameters or techniques)
Expected: May miss target BPB < 1.55
```

## Phase 3 Configuration Templates

Three templates are prepared:

### Template 1: Two-Technique Stack
```yaml
# For combining two techniques
defaults: [../../../hw3-llm/DeepDataMiningLearning/llm/nanolm/configs/laptop/L5_golf_mini.yaml]
name: final_stack_[technique1]_[technique2]
seed: [42|123|999]
model:
  # Technique 1 params
  # Technique 2 params
```

### Template 2: Single-Technique Stack
```yaml
# For best single technique
defaults: [../../../hw3-llm/DeepDataMiningLearning/llm/nanolm/configs/laptop/L5_golf_mini.yaml]
name: final_stack_[technique]
seed: [42|123|999]
model:
  # Technique params
```

### Template 3: Leave-One-Out
```yaml
# For removing one technique from stack
defaults: [../../../hw3-llm/DeepDataMiningLearning/llm/nanolm/configs/laptop/L5_golf_mini.yaml]
name: final_stack_minus_[technique]
seed: 42  # Only 1 seed for LNO ablation
model:
  # Stack minus one technique
```

## Phase 3 Execution Timeline

**Once Phase 2 completes:**

1. **Analysis (30 minutes):**
   - Extract all 12 Phase 2 BPB values
   - Calculate ΔBP for each technique
   - Determine best 2-3 techniques

2. **Configuration (30 minutes):**
   - Fill in final_stack template(s)
   - Create leave-one-out configs
   - Verify config syntax

3. **Execution (12-18 hours):**
   - Run final stack with 3 seeds: ~6-9 hours
   - Run leave-one-out (2-3 runs): ~4-6 hours
   - Total: ~10-15 hours

4. **Analysis (1-2 hours):**
   - Compare stack results to ablations
   - Verify additive effects
   - Prepare results summary

## Phase 3 Success Criteria

✓ Final stack BPB < 1.55 (5.3% improvement from baseline)
✓ Reproducible across 3 seeds (std dev < 0.005)
✓ Leave-one-out ablation shows technique contributions
✓ Model compresses to < 6.5 MB
✓ Compression gap < 0.001 BPB

## Commands to Execute Phase 3

Once Phase 2 completes, you'll run:

```bash
# 1. Extract Phase 2 results
for f in /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/*/metrics.json; do
  name=$(basename $(dirname "$f"))
  bpb=$(grep '"val_bpb"' "$f" | head -1 | grep -o '[0-9.]*' | head -1)
  echo "$name: $bpb"
done

# 2. Analyze and decide on best techniques
# (Manual step - examine results, choose techniques)

# 3. Create final_stack config(s)
# (Edit template files with best technique parameters)

# 4. Run Phase 3
bash /home/010945389@SJSUAD/Documents/hw4-parameter-golf/PHASE3_RUNNER.sh
```

## Files to Edit When Phase 2 Completes

1. **configs/stack/final_stack_seed42.yaml** - Main stack config
2. **configs/stack/final_stack_seed123.yaml** - Seed 123
3. **configs/stack/final_stack_seed999.yaml** - Seed 999
4. **configs/stack/final_stack_minus_technique1_seed42.yaml** - LNO ablation 1
5. **configs/stack/final_stack_minus_technique2_seed42.yaml** - LNO ablation 2
6. (Optional) configs/stack/final_stack_minus_technique3_seed42.yaml - If 3 techniques

## Next: Review Phase 3 Templates

Templates are prepared in configs/stack/ and ready to be customized once Phase 2 results are available.

