# 🎓 HW4: Parameter Golf on a Laptop

**Course:** Deep Data Mining Learning (SJSU CMPE258)  
**Student:** Rana Shamoun  
**Assignment:** HW4 - Final Project: Parameter Golf (Parts 4-5)  
**University:** San José State University (SJSU)  
**Date Started:** November 28, 2026  
**Status:** ⏳ In Progress

---

## 🎯 Challenge

Get the **lowest validation BPB** with a model whose compressed artifact is at most **6.5 MB**.

**Constraints:**
- Training budget: 41M tokens (from `L5_golf_mini.yaml`)
- Evaluation: First 2M validation tokens
- Hard rule: No training on validation data
- Target: Smaller artifact → better compression efficiency

---

## 📋 Project Structure

```
hw4-parameter-golf/
├── README.md                           # This file
├── HW4_MASTER_PLAN.md                 # Detailed experiment plan
├── configs/
│   ├── baseline/                       # Baseline configs (3 seeds)
│   │   ├── L5_golf_mini_seed42.yaml
│   │   ├── L5_golf_mini_seed123.yaml
│   │   └── L5_golf_mini_seed999.yaml
│   ├── ablations/                      # Individual technique tests
│   │   ├── rope_scaling.yaml
│   │   ├── swiglu.yaml
│   │   ├── norm_bias.yaml
│   │   └── moe_mini.yaml
│   └── stack/                          # Combined techniques
│       └── final_stack.yaml
├── results/
│   ├── baseline_results.csv
│   ├── ablation_results.csv
│   ├── stack_results.csv
│   └── final_report.md
└── logs/
    └── [training logs from runs]
```

---

## 🚀 Experiment Phases

### Phase 1: Baseline Reproduction (3 seeds)
- Run L5_golf_mini with seeds 42, 123, 999
- Expected: ~1.0-1.1 BPB
- **Status:** ⏳ Pending

### Phase 2: Ablation Studies (3 seeds each)
Techniques to test:
1. **RoPE Scaling** - Rotary position interpolation
2. **SwiGLU** - Alternative MLP activation
3. **Norm Bias** - Learnable layer norm affine
4. **MoE Mini** ⭐ - Custom sparse MoE layer (not in tutorial)

**Status:** ⏳ Pending

### Phase 3: Final Stack
- Combine best techniques
- Run 3 seeds
- **Status:** ⏳ Pending

### Phase 4: Leave-One-Out Ablation
- Test each technique independently
- Verify additive vs synergistic effects
- **Status:** ⏳ Pending

---

## 📊 Key Metrics to Track

| Phase | Metric | Target |
|-------|--------|--------|
| Baseline | Mean BPB | ~1.05 ± 0.03 |
| Ablations | Best improvement | > +0.05 BPB possible |
| Stack | Final BPB | < 0.95 ± 0.02 |
| Compression | Artifact size | ≤ 6.5 MB |

---

## 🛠️ Implementation Notes

**Base Model (L5_golf_mini):**
- 6 layers × 384 dim, 6 heads (3 KV)
- relu² MLP × 2
- U-Net skips, QK-norm, logit softcap
- Muon optimizer, warmdown schedule
- 41M tokens training budget
- 512 token sequence length

**Custom Technique (MoE):**
- Mixture of Experts with top-1 routing
- 2 experts, minimal overhead
- Sparse capacity increase
- Implementation: `models/gpt.py` + tests

---

## 📝 Deliverables (Expected)

- [ ] 6-8 page report with all results
- [ ] Leaderboard row: final BPB ± std, artifact size, config
- [ ] Code: configs, MoE implementation, tests
- [ ] Results summary with leave-one-out analysis
- [ ] "What we learned" paragraph

---

## 🔗 Related

- Parent repo: https://github.com/lkk688/DeepDataMiningLearning (tutorial)
- Student HW3: https://github.com/RanaShamoun/hw3-llm
- Base config: `nanolm/configs/laptop/L5_golf_mini.yaml`

---

**Last Updated:** 2026-11-28  
**Next Step:** Copy baseline config and begin Phase 1
