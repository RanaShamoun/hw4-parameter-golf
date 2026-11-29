# Phase 3: Final Stack & Leave-One-Out Ablation

## Overview

After Phase 2 completes with ablation results, Phase 3 will:
1. **Build final stack** - combine best 2-3 techniques
2. **Run 3 seeds** - generate final BPB ± std
3. **Leave-one-out ablation** - remove each technique, run 1 seed
4. **Verify additive effects** - check if improvements add up

## Expected Best Techniques (by predicted ΔBP)

### Tier 1 (Best - Target for Stack)
- **MoE Mini:** -0.040 BPB (expected best)
- **SwiGLU:** -0.030 BPB (good)
- **RoPE:** -0.015 BPB (marginal)

### Tier 2 (Minimal)
- **Norm Bias:** -0.008 BPB (small)

## Likely Phase 3 Configuration

If MoE + SwiGLU are best:
```yaml
# Stack: MoE + SwiGLU
defaults: [../../../hw3-llm/DeepDataMiningLearning/llm/nanolm/configs/laptop/L5_golf_mini.yaml]
name: final_stack
seed: 42  # Will run 3 times (42, 123, 999)
model:
  mlp: swiglu
  mlp_mult: 2.67
  moe_num_experts: 4
  moe_top_k: 1
```

Expected final BPB: **1.6383 - 0.040 - 0.030 = 1.5683** (target: < 1.55)

## Leave-One-Out Ablation Design

If final stack has 2 techniques, run:

1. **Full Stack** (seed 42): MoE + SwiGLU
   - Expected: ~1.568 BPB

2. **Without MoE** (seed 42): SwiGLU only
   - Expected: ~1.608 BPB (verify -0.030 from phase 2)

3. **Without SwiGLU** (seed 42): MoE only
   - Expected: ~1.598 BPB (verify -0.040 from phase 2)

**Hypothesis:** If effects add linearly:
- Stack - SwiGLU ≈ MoE result (-0.040 isolated)
- Stack - MoE ≈ SwiGLU result (-0.030 isolated)
- Stack < (technique 1 + technique 2 baseline) = interaction effect

## Configuration Files to Create

```
configs/stack/
├── final_stack_seed42.yaml
├── final_stack_seed123.yaml
├── final_stack_seed999.yaml
├── final_stack_minus_technique1_seed42.yaml
├── final_stack_minus_technique2_seed42.yaml
└── (additional leave-one-out configs)
```

## Timeline

- **Phase 2 runs:** ~24-36 hours (sequential GPU)
- **Phase 3 full stack (3 seeds):** ~6-9 hours
- **Phase 3 leave-one-out (2-3 runs):** ~4-6 hours
- **Total Phase 3:** ~10-15 hours

## Success Criteria

✓ Final stack BPB < 1.55 (5.3% improvement)
✓ Reproducible across 3 seeds (low std, ideally < 0.005)
✓ Leave-one-out ablation confirms technique contributions
✓ Model compresses to < 6.5 MB at int8+lzma

