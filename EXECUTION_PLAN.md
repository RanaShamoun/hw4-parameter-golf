# HW4 Parameter Golf: Execution Plan & Getting Started

## 📁 Project Structure (All Set Up)

```
hw4-parameter-golf/
├── README.md                           # Project overview
├── HW4_MASTER_PLAN.md                  # Detailed strategy & hypotheses
├── EXECUTION_PLAN.md                   # This file
├── run_hw4.sh                          # Training script
│
├── configs/
│   ├── baseline/                       # Phase 1: 3 baseline seeds
│   │   ├── L5_golf_mini_seed42.yaml
│   │   ├── L5_golf_mini_seed123.yaml
│   │   └── L5_golf_mini_seed999.yaml
│   │
│   ├── ablations/                      # Phase 2: 4 techniques × 3 seeds
│   │   ├── rope_scaling_seed*.yaml
│   │   ├── swiglu_seed*.yaml
│   │   ├── norm_bias_seed*.yaml        # Requires code change
│   │   └── moe_mini_seed*.yaml         # Requires code change ⭐
│   │
│   ├── stack/                          # Phase 3: Combined techniques
│   │   └── final_stack.yaml
│   │
│   └── hw4_ablation_sweep.yaml         # Full sweep specification
│
├── results/
│   ├── RESULTS_TEMPLATE.md             # Tracking table
│   ├── baseline_results.csv            # (Will be generated)
│   ├── ablation_results.csv            # (Will be generated)
│   └── [training outputs from nanolm]
│
└── logs/
    └── [experiment logs]
```

---

## 🚀 Quick Start: Run Phase 1 (Baseline)

### Step 1: Verify Setup
```bash
cd /home/010945389@SJSUAD/Documents/hw4-parameter-golf

# Check configs exist
ls -la configs/baseline/
# Should show: L5_golf_mini_seed42.yaml, seed123.yaml, seed999.yaml

# Check tutorial repo exists
ls /home/010945389@SJSUAD/Documents/hw3-llm/DeepDataMiningLearning/llm/nanolm/
```

### Step 2: Run One Baseline (Quick Test - ~40-70 min on laptop)
```bash
bash run_hw4.sh baseline_seed42
# This runs ONE seed to verify everything works
# Expected: Val BPB ~1.05, training time ~40-70 min
```

### Step 3: Run All Baseline (3 seeds, ~2-3 hours total)
```bash
bash run_hw4.sh baseline
# Runs all 3 seeds sequentially
```

---

## 📊 Phases Overview

### Phase 1: Baseline (3 seeds) ✓ Config Ready
**Status:** Configs created, ready to run  
**Command:** `bash run_hw4.sh baseline`  
**Expected Time:** ~2-3 hours total (40-70 min per seed)  
**Expected Result:** BPB 1.05 ± 0.03

**Next:** After Phase 1 runs complete, fill in results table.

---

### Phase 2: Ablations (4 techniques × 3 seeds) ⚠️ Partial Ready

**Technique 1: RoPE Scaling** ✓ Config Ready
- **Command:** `bash run_hw4.sh rope_scaling`
- **Status:** No code changes needed
- **Expected:** +0.01-0.03 BPB improvement

**Technique 2: SwiGLU** ✓ Config Ready
- **Command:** `bash run_hw4.sh swiglu`
- **Status:** No code changes needed
- **Expected:** +0.02-0.04 BPB improvement

**Technique 3: Norm Bias** ⚠️ Config Ready, Code Changes Needed
- **Command:** `bash run_hw4.sh norm_bias`
- **Status:** Requires adding `norm_bias` parameter to LayerNorm/RMSNorm
- **Expected:** +0.005-0.015 BPB improvement
- **TODO:** Implement norm_bias in `models/gpt.py`

**Technique 4: MoE Mini** ⭐ ⚠️ Config Ready, Code Changes Needed
- **Command:** `bash run_hw4.sh moe_mini`
- **Status:** Requires new MoELayer class
- **Expected:** +0.03-0.08 BPB improvement
- **TODO:** Implement MoE in `models/gpt.py` + test in `tests/test_nanolm.py`

---

### Phase 3: Final Stack (3 seeds) 🔄 To Be Determined
**Status:** Placeholder config created (will update after Phase 2)  
**Command:** `bash run_hw4.sh final_stack`  
**Expected Time:** ~2-3 hours total  
**Expected Result:** < 0.95 BPB

---

### Phase 4: Leave-One-Out Ablation 🔄 To Be Done
**Status:** Planned for after Phase 3  
**Run:** Stack minus each technique (1 seed per variant)  
**Purpose:** Verify orthogonality of effects

---

## 🔧 Implementing Code Changes

### For Norm Bias:
1. Open `/home/010945389@SJSUAD/Documents/hw3-llm/DeepDataMiningLearning/llm/nanolm/models/gpt.py`
2. Find `RMSNorm` class
3. Add optional `bias` parameter that creates learnable bias
4. Add to config schema in `config.py`

### For MoE Mini:
1. Create new `MoELayer` class in `models/gpt.py`
   - Input: [B, T, D]
   - 2 experts, top-1 routing
   - Apply to specified layers only
   - Output: [B, T, D]
2. Add config parameters: `moe_layers`, `moe_num_experts`, `moe_top_k`, `moe_routing`
3. Add causality test in `tests/test_nanolm.py`
   - Verify gradient flow through router
   - Verify sparse assignment

---

## 📈 Running & Analyzing

### Single Run (Test)
```bash
bash run_hw4.sh baseline_seed42
# Output goes to: results/<timestamp>_<name>/
```

### All Baseline (Production)
```bash
bash run_hw4.sh baseline
```

### Analyze Results
After runs complete:
```bash
cd /home/010945389@SJSUAD/Documents/hw3-llm/DeepDataMiningLearning/llm
python3 -m nanolm.analyze <results_dir>
```

---

## 📋 Tracking Checklist

### Phase 1: Baseline
- [ ] Run baseline_seed42
- [ ] Run baseline_seed123
- [ ] Run baseline_seed999
- [ ] Collect mean ± std BPB
- [ ] Verify ~1.05 ± 0.03

### Phase 2: Ablations
- [ ] Implement norm_bias code
- [ ] Implement MoE code
- [ ] Run rope_scaling × 3 seeds
- [ ] Run swiglu × 3 seeds
- [ ] Run norm_bias × 3 seeds
- [ ] Run moe_mini × 3 seeds
- [ ] Analyze which techniques help most

### Phase 3: Final Stack
- [ ] Choose best combination
- [ ] Update final_stack.yaml
- [ ] Run 3 seeds
- [ ] Verify < 0.95 BPB

### Phase 4: Leave-One-Out
- [ ] Run stack - technique1
- [ ] Run stack - technique2
- [ ] Run stack - technique3
- [ ] Verify effects sum up

### Compression & Report
- [ ] Run compression study
- [ ] Write 6-8 page report
- [ ] Submit leaderboard row

---

## 🎯 Success Criteria

| Criterion | Status | Expected |
|-----------|--------|----------|
| Baseline stable | ⏳ | 1.05 ± 0.03 |
| ≥2 techniques help | ⏳ | > 0.01 improvement |
| Final stack | ⏳ | < 0.95 BPB |
| Artifact size | ⏳ | ≤ 6.5 MB |
| Leave-one-out | ⏳ | Effects sum |
| Report complete | ⏳ | 6-8 pages |

---

## 🛠️ Troubleshooting

### "Config not found"
Make sure you're running from the correct directory and paths are absolute.

### "CUDA out of memory"
Reduce batch size or max_time_sec in config.

### "RoPE parameters not recognized"
Need to check if `rope_base` and `rope_scale` are valid keys in your nanolm version.

### Training seems very slow
Verify GPU is being used: `nvidia-smi` should show python process.

---

## 📞 Reference

- Tutorial: https://github.com/lkk688/DeepDataMiningLearning/blob/main/DeepDataMiningLearning/llm/TUTORIAL_nanolm.md
- Nanolm repo: `/home/010945389@SJSUAD/Documents/hw3-llm/DeepDataMiningLearning/llm`
- Output format: `outputs/nanolm/<timestamp>_<name>/`
  - `config.yaml` - resolved config
  - `train_log.jsonl` - training curves
  - `eval_log.jsonl` - evaluation curves
  - `model.pt` - checkpoint
  - `metrics.json` - final metrics

---

**Last Updated:** 2026-11-28  
**Next Step:** Run Phase 1 baseline with `bash run_hw4.sh baseline`

