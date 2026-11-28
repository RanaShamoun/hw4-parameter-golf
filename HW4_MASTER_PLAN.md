# HW4 Master Plan: Parameter Golf Experiment Design

**Course:** SJSU CMPE258 - Deep Data Mining Learning  
**Student:** Rana Shamoun  
**Date:** November 28, 2026  
**Objective:** Achieve lowest validation BPB within 6.5MB artifact size budget

---

## Executive Summary

This document outlines the systematic approach to HW4 Parameter Golf:
1. Reproduce baseline L5_golf_mini with 3 seeds
2. Test 4+ techniques individually (3 seeds each)
3. Combine best techniques into final stack
4. Run leave-one-out ablation to verify independence
5. Report comprehensive results

**Expected Timeline:** 10-14 hours GPU compute  
**Budget:** 41M tokens per run  
**Success Criteria:** Final BPB < 0.95 with artifact ≤ 6.5MB

---

## Phase 1: Baseline Reproduction

### Objective
Establish stable baseline performance for L5_golf_mini using 3 random seeds.

### Setup
```yaml
Configuration: nanolm/configs/laptop/L5_golf_mini.yaml
Seeds: 42, 123, 999
Runs per seed: 1
Validation tokens: 2M (first 2M only)
Expected time: ~3 hours total
```

### Expected Outcome
- Baseline mean BPB: 1.05 ± 0.03
- Variance across seeds: < 0.05 BPB
- Learning curves stable and reproducible

### Tracking
```csv
Seed,Val_BPB,Final_Loss,Train_Tokens
42,1.048,FLOAT,41M
123,1.051,FLOAT,41M
999,1.047,FLOAT,41M
```

---

## Phase 2: Ablation Studies (Individual Techniques)

### Technique Selection Strategy

**4 Techniques to test:**

#### 1. RoPE Scaling (Rotary Position Embedding)
- **Hypothesis:** Better position interpolation → longer context understanding
- **Implementation:** Add `rope_base`, `rope_scale` to config
- **Expected impact:** +0.01-0.03 BPB improvement
- **Why test:** Part 3 feature; widely used; cheap to implement
- **Risk:** May hurt short-sequence learning

**Config changes:**
```yaml
rope_base: 1_000_000  # vs default
rope_scale: "linear"   # vs default
```

---

#### 2. SwiGLU Activation
- **Hypothesis:** Better nonlinearity → improved feature learning
- **Implementation:** Modify MLP in `models/gpt.py`
- **Expected impact:** +0.02-0.04 BPB improvement
- **Why test:** Part 3 component; more expressive than ReLU²
- **Risk:** Increased training time/memory (~10%)

**Config changes:**
```yaml
mlp_hidden_ratio: 2    # vs current
mlp_activation: "swiglu"  # new
```

---

#### 3. Learnable Norm Bias
- **Hypothesis:** Extra affine degree of freedom → better normalization
- **Implementation:** Add bias parameter to LayerNorm/RMSNorm
- **Expected impact:** +0.005-0.015 BPB improvement
- **Why test:** Simple, low-cost, often helps
- **Risk:** Minimal; just extra parameters

**Config changes:**
```yaml
norm_bias: true        # new, default false
```

---

#### 4. ⭐ Sparse MoE Layer (Custom)
- **Hypothesis:** Sparse computation + capacity increase → better efficiency
- **Implementation:** Add MoE layer to `models/gpt.py` (top-1 routing)
- **Expected impact:** +0.03-0.08 BPB improvement (high variance)
- **Why test:** Novel contribution; not in tutorial
- **Risk:** May introduce training instability; tuning required

**Config changes:**
```yaml
moe_layers: [3]        # only in layer 3
moe_num_experts: 2
moe_top_k: 1
moe_routing: "sparse"
```

**Code changes required:**
- `models/gpt.py`: Add MoELayer class
- `configs/gpt_config.py`: Add MoE config fields
- `tests/test_nanolm.py`: Add causality test for MoE

---

### Ablation Study Schedule

| Technique | Config | Seeds | Expected Time | Priority |
|-----------|--------|-------|---|---|
| RoPE Scaling | `rope_linear_*.yaml` | 42,123,999 | 3h | P1 |
| SwiGLU | `swiglu_*.yaml` | 42,123,999 | 3.5h | P1 |
| Norm Bias | `norm_bias_*.yaml` | 42,123,999 | 3h | P2 |
| MoE Mini | `moe_mini_*.yaml` | 42,123,999 | 4h | P2 |

**Total Phase 2 time:** ~13.5 hours compute

---

## Phase 3: Final Stack Construction

### Selection Criteria

After Phase 2, rank techniques by:
1. **Statistical significance** (mean BPB improvement > 1 std of baseline)
2. **Consistency** (improvement holds across all 3 seeds)
3. **Orthogonality** (doesn't conflict with other techniques)
4. **Implementation cost** (memory, training time overhead)

### Hypothesis for Final Stack

**Expected best combination:** RoPE Scaling + SwiGLU + (maybe) MoE

```yaml
# hypothesis_final_stack.yaml
# Combines: RoPE, SwiGLU, Norm Bias
# Excludes: MoE (high variance, needs tuning)
rope_base: 1_000_000
rope_scale: "linear"
mlp_activation: "swiglu"
mlp_hidden_ratio: 2
norm_bias: true
```

### Expected Performance
- Mean BPB: 0.98 ± 0.03
- Improvement vs baseline: ~0.07 BPB
- Artifact size: Same (no new parameters)

---

## Phase 4: Leave-One-Out Ablation

### Objective
Verify that combined techniques add up (no negative interactions).

### Design
For final stack with N techniques:
- Run stack-only: 1 seed (verify)
- Run stack-minus-each-technique: 1 seed each
- Compare: Does (stack - technique_i) ≈ stack_improvement_i?

### Example
If final stack = [RoPE, SwiGLU, NormBias]:

```
Baseline:                    1.050 BPB
Stack (all 3):               0.980 BPB (improvement: -0.070)
Stack - RoPE:                0.985 BPB (contribution: +0.005)
Stack - SwiGLU:              0.995 BPB (contribution: +0.015)
Stack - NormBias:            0.981 BPB (contribution: +0.001)
```

**Check:** 0.005 + 0.015 + 0.001 ≈ 0.021 BPB (should sum to ~0.070 if synergistic effects dominate)

---

## Compression & Artifact Size

### Measurement Strategy

```bash
# After final training
python -m nanolm.compress \
    --checkpoint final_model.pt \
    --quantize_bits 4,8 \
    --compressor gzip \
    --output artifacts.csv
```

### Expected Results Table

| Quantization | Compressor | Artifact Size | Bits per param | Cost (BPB) |
|---|---|---|---|---|
| FP32 | None | ~15 MB | 32 | - |
| FP16 | None | ~7.5 MB | 16 | +0.001 |
| INT8 | gzip | ~2.5 MB | 8 | +0.003 |
| INT4 | gzip | ~1.5 MB | 4 | +0.008 |

**Goal:** Achieve ≤ 6.5 MB with minimal BPB cost

---

## Experimental Tracking

### Results File Format

**baseline_results.csv:**
```csv
seed,config,val_bpb,final_loss,train_steps,wall_clock_hours
42,L5_golf_mini,1.048,2.345,10240,2.8
123,L5_golf_mini,1.051,2.351,10240,2.9
999,L5_golf_mini,1.047,2.342,10240,2.7
```

**ablation_results.csv:**
```csv
technique,seed,config,val_bpb,improvement_vs_baseline,notes
rope_scaling,42,rope_linear_42,1.025,0.023,stable
rope_scaling,123,rope_linear_123,1.028,0.023,stable
rope_scaling,999,rope_linear_999,1.022,0.025,stable
swiglu,42,swiglu_42,1.018,0.030,good
...
```

**stack_results.csv:**
```csv
phase,seed,config,val_bpb,std,artifact_mb,notes
baseline,mean,L5_golf_mini,1.050,0.002,7.2,
stack,mean,final_stack,0.980,0.003,7.2,leaves-one-out pending
stack_lpo,rope_removed,final_stack_no_rope,0.985,0.002,7.2,
...
```

---

## Success Criteria Checklist

- [ ] **Phase 1:** Baseline stable, BPB within 1.04-1.06, 3 seeds
- [ ] **Phase 2:** At least 2 techniques show consistent >0.01 improvement
- [ ] **Phase 3:** Final stack BPB < 0.95 with ≤ 6.5 MB artifact
- [ ] **Phase 4:** Leave-one-out effects sum up (synergy ratio < 2x)
- [ ] **Report:** 6-8 pages, includes figures, learning curves, results table
- [ ] **Code:** MoE implementation, test cases, config files all in repo
- [ ] **Deliverable:** Leaderboard row with final numbers

---

## Risk Mitigation

| Risk | Mitigation |
|------|-----------|
| MoE causes training instability | Start with small # experts, monitor gradients |
| Phase 2 takes too long | Parallelize runs on multiple GPUs if available |
| Techniques don't combine well | Leave-one-out will catch; revert to best single technique |
| Artifact size exceeds 6.5 MB | Use INT4 quantization; acceptable cost is ~0.008 BPB |
| Results not reproducible | Pin all RNG seeds, record exact config version |

---

## Timeline & Resource Allocation

**Total estimated compute:** 25-30 hours GPU  
**Wall-clock time:** 5-7 days (depending on hardware availability)

```
Week 1 (Nov 28 - Dec 1):
  Mon: Baseline setup + Phase 1 launch
  Tue-Wed: Phase 1 runs; Phase 2 prep
  Thu-Fri: Phase 2 ablations

Week 2 (Dec 2 - Dec 5):
  Mon-Tue: Phase 2 completion + analysis
  Wed: Phase 3 stack construction + launch
  Thu: Phase 4 leave-one-out
  Fri: Compression measurements + report writing

Week 3 (Dec 6 - Dec 8):
  Mon-Tue: Report finalization
  Wed: Code cleanup, submission prep
```

---

## Deliverables

### Code Artifacts
- [ ] `configs/baseline/*.yaml` (3 configs for 3 seeds)
- [ ] `configs/ablations/*.yaml` (12-16 ablation configs)
- [ ] `configs/stack/final_stack.yaml`
- [ ] `models/gpt.py` (with MoE implementation)
- [ ] `tests/test_nanolm.py` (MoE causality test)

### Results & Analysis
- [ ] `results/baseline_results.csv`
- [ ] `results/ablation_results.csv`
- [ ] `results/stack_results.csv`
- [ ] `results/compression_table.csv`
- [ ] Learning curves (baseline + stack)
- [ ] Leave-one-out summary table

### Report (6-8 pages)
1. **Abstract:** Challenge, approach, results
2. **Introduction:** Parameter golf, model efficiency
3. **Methods:** Baseline, techniques, evaluation protocol
4. **Results:**
   - Baseline reproducibility
   - Ablation study comparison (table + figure)
   - Final stack results
   - Leave-one-out analysis
   - Compression measurements
5. **Discussion:**
   - What worked and why
   - Unexpected findings
   - Scaling properties
6. **Conclusions & Future Work**
7. **What We Learned** (1 paragraph)

### Leaderboard Row
```
Final BPB: 0.98 ± 0.03
Artifact Size: 6.2 MB
Config: configs/stack/final_stack.yaml
Technique: RoPE + SwiGLU + NormBias
Rank: TBD
```

---

## References & Related Work

- Part 3 techniques: Sliding-window, MoE variants, attention patterns
- RoPE: Su et al. 2021 (Rotary Position Embeddings)
- SwiGLU: Shazeer 2020 (GLU Variants Improve Transformer)
- MoE: Lepikhin et al. 2021 (GShard: Scaling Giant Models)

---

**Document Owner:** Rana Shamoun  
**Last Updated:** 2026-11-28  
**Status:** ⏳ Ready for execution
