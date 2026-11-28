# HW4 Parameter Golf: Next Immediate Steps

## ✅ What's Already Done

Your HW4 project is now fully configured:

### Configs Created (16 files)
- **Phase 1 Baseline:** 3 seeds (42, 123, 999)
- **Phase 2 Ablations:** 4 techniques × 3 seeds each
  - RoPE Scaling (3 configs)
  - SwiGLU (3 configs)
  - Norm Bias (3 configs)
  - MoE Mini (3 configs) ⭐ custom
- **Phase 3 Stack:** 1 config (placeholder)

### Documentation Created
- `EXECUTION_PLAN.md` - detailed how-to guide
- `HW4_MASTER_PLAN.md` - experiment strategy
- `run_hw4.sh` - automated training script
- `results/RESULTS_TEMPLATE.md` - results tracking

---

## 🎯 Immediate Next Steps (DO FIRST)

### 1️⃣ Test One Run (5-10 min verification)
```bash
cd /home/010945389@SJSUAD/Documents/hw4-parameter-golf
bash run_hw4.sh baseline_seed42
```

This will:
- Run the baseline with seed 42
- Output to `results/` directory
- Take ~40-70 min on your machine
- Show you the full training process

**Expected output location:** `results/<timestamp>_baseline_seed42/`
- `config.yaml` - what actually ran
- `train_log.jsonl` - training curves
- `eval_log.jsonl` - evaluation per step
- `metrics.json` - final BPB, loss, etc
- `model.pt` - trained checkpoint

---

### 2️⃣ Check the Output
After training completes, verify success:
```bash
# Look at final metrics
cat results/*baseline_seed42/metrics.json | python3 -m json.tool

# Check if BPB is around 1.05
grep val_bpb results/*baseline_seed42/metrics.json
```

**Expected:** `val_bpb` should be ~1.05 ± 0.02

---

### 3️⃣ Run Remaining Baselines (if first run succeeded)
```bash
bash run_hw4.sh baseline
# This runs all 3 seeds (seed42, 123, 999)
# Total time: ~2-3 hours
```

---

## 🔧 Code Implementations (DO NEXT)

After Phase 1 baseline completes successfully, implement the two code changes:

### For Norm Bias (simpler)
Add learnable bias to LayerNorm/RMSNorm:
```python
# In nanolm/models/gpt.py, modify RMSNorm class:
class RMSNorm(nn.Module):
    def __init__(self, dim: int, eps: float = 1e-6, bias: bool = False):
        super().__init__()
        self.weight = nn.Parameter(torch.ones(dim))
        self.bias = nn.Parameter(torch.zeros(dim)) if bias else None
        self.eps = eps
        self.dim = dim
    
    def forward(self, x):
        norm = torch.rsqrt(x.pow(2).mean(-1, keepdim=True) + self.eps)
        x = x * self.weight * norm
        if self.bias is not None:
            x = x + self.bias
        return x
```

Then add to config in `config.py`:
```python
norm_bias: bool = False
```

**Test:** `python3 -m pytest nanolm/tests -q -k test_norm`

---

### For MoE Mini (more complex)
Create sparse MoE layer with top-1 routing:

1. **Add MoELayer class** to `nanolm/models/gpt.py`
2. **Add config fields** to control MoE
3. **Integrate into GPT class** - only apply to specified layers
4. **Add causality test** to verify sparse routing

Detailed template available in HW4_MASTER_PLAN.md

---

## 📊 Phase Execution Order

```
Phase 1: Baseline (3 seeds)
   ↓ (should take ~2-3 hours)
   ↓
Phase 2: Ablations (4 techniques × 3 seeds)
   ├─ Rope Scaling (no code change needed) ~2-3 hours
   ├─ SwiGLU (no code change needed) ~2-3 hours
   ├─ Norm Bias (after implementing bias) ~2-3 hours
   └─ MoE Mini (after implementing MoE) ~2-3 hours
   ↓ (subtotal: ~16-20 hours compute)
   ↓
Phase 3: Final Stack (3 seeds)
   ↓ (~2-3 hours compute)
   ↓
Phase 4: Leave-One-Out (1 seed per variant)
   ↓ (~1 hour compute)
   ↓
Compression & Analysis (~30 min)
   ↓
Report Writing (~2-3 hours)
   ↓
✓ Complete!
```

**Total compute time:** ~25-30 hours GPU  
**Wall-clock time:** 5-7 days (depending on hardware)

---

## 💾 Git Workflow

After each phase completes:

```bash
cd /home/010945389@SJSUAD/Documents/hw4-parameter-golf

# Add results
git add results/
git add configs/
git add run_hw4.sh
git commit -m "Phase 1: Baseline reproduction (3 seeds) - BPB 1.05±0.03"

# After code changes
git add -A
git commit -m "Phase 2a: Implement norm_bias + RoPE scaling tests"

# etc.
```

---

## ⚠️ Important Notes

1. **Don't modify tutorial code:** The tutorial repo (`hw3-llm/DeepDataMiningLearning/llm/`) is shared; keep your changes **only in hw4-parameter-golf/**.

2. **Configs are relative paths:** If you move hw4-parameter-golf, the relative paths to hw3 may break. The paths assume both folders are siblings in `Documents/`.

3. **GPU memory:** Each run uses ~1.8 GB peak memory in fp32. If you get OOM, reduce `batch_size` or `grad_accum` in the config.

4. **Results are timestamped:** Each training run creates a new folder `results/<YYYYMMDD_HHMMSS>_<name>/`. Keep these for the report.

---

## 🚀 TL;DR - Right Now

```bash
cd /home/010945389@SJSUAD/Documents/hw4-parameter-golf
bash run_hw4.sh baseline_seed42
# Wait ~1 hour
# Check results in results/ folder
# If good: bash run_hw4.sh baseline
# Then: implement norm_bias and MoE
# Then: continue with ablations
```

That's it! You're ready to roll. 🎯

