# Phase 2: Ablation Studies - Detailed Plan

## 📊 Current Status

**Phase 1 (Baseline) Results:**
```
Seed 42:   BPB = 1.6353 ✅ Complete
Seed 123:  BPB = ⏳ Running (started 15:45)
Seed 999:  BPB = ⏳ Running (started 15:45)
```

**Expected Baseline Mean:** BPB ~1.63-1.64 ± 0.01

---

## 🎯 Ablation Strategy

### Why 4 Techniques?
1. **RoPE Scaling** - Standard technique (easy win)
2. **SwiGLU** - Standard technique (better MLP)
3. **Norm Bias** - Custom enhancement (simple code)
4. **MoE Mini** - Custom contribution (novel, complex)

### Measurement Protocol
- **3 seeds per technique** (42, 123, 999) for statistical rigor
- **Compare to baseline** mean for each technique
- **Look for consistency** across all 3 seeds
- **Statistical threshold:** Improvement must be > baseline std dev

---

## 📋 Technique Breakdown

### Technique 1️⃣: RoPE Scaling

**What:** Rotary Position Embedding with improved base frequency  
**Why:** Better position interpolation for longer sequences  
**Expected:** +0.01-0.03 BPB improvement (0.1-0.2% relative)

**Config changes:**
```yaml
model:
  rope_base: 1000000  # Instead of default
  rope_scale: "linear"
```

**Status:** ✅ Config ready, no code changes needed
**Run:** `bash run_hw4.sh rope_scaling`
**Time:** ~3 hours (3 seeds × 1 hr)

**Success criteria:**
- All 3 seeds show improvement
- Improvement is consistent (std < 0.01)
- BPB improvement shows up in eval_log

---

### Technique 2️⃣: SwiGLU

**What:** Switched Linear GLU activation (swish + gating)  
**Why:** More expressive than ReLU² with similar parameter count  
**Expected:** +0.02-0.04 BPB improvement (0.1-0.3% relative)

**Config changes:**
```yaml
model:
  mlp: swiglu
  mlp_mult: 2.67  # Adjust for parameter budget
```

**Status:** ✅ Config ready, no code changes needed
**Run:** `bash run_hw4.sh swiglu`
**Time:** ~3 hours (3 seeds × 1 hr)

**Success criteria:**
- All 3 seeds show improvement
- Training convergence similar to baseline
- No numerical instability

---

### Technique 3️⃣: Norm Bias ⭐ CUSTOM

**What:** Learnable bias in RMSNorm (`x * weight + bias`)  
**Why:** Extra affine parameter for better normalization fit  
**Expected:** +0.005-0.015 BPB improvement (0.03-0.1% relative)

**Config changes:**
```yaml
model:
  norm_bias: true
```

**Status:** ⏳ Needs implementation
**Code changes:**
1. Add `bias` parameter to RMSNorm.__init__()
2. Update RMSNorm.forward() to apply bias
3. Pass `bias=norm_bias` to RMSNorm in make_norm()
4. Add `norm_bias: bool = False` to config.py

**Implementation time:** ~15-20 minutes  
**Testing time:** ~5 minutes (run pytest)
**Run:** `bash run_hw4.sh norm_bias`
**Run time:** ~3 hours (after implementation)

**Success criteria:**
- Gradients flow through bias parameter
- Training curves smoother than baseline
- Improvement consistent across seeds

---

### Technique 4️⃣: MoE Mini ⭐ CUSTOM (Novel Contribution)

**What:** Sparse Mixture of Experts with top-1 routing  
**Why:** Capacity increase with minimal overhead; not in tutorial  
**Expected:** +0.03-0.08 BPB improvement (high variance)

**Config changes:**
```yaml
model:
  moe_layers: [3]      # Apply at layer 3
  moe_num_experts: 2   # 2 experts
  moe_top_k: 1         # Top-1 (sparse)
```

**Status:** ⏳ Needs implementation
**Code changes:**
1. Create MoELayer class with sparse top-1 routing
2. Add to GPT forward pass (apply after layer[i])
3. Add config fields (moe_layers, moe_num_experts, etc.)
4. Add causality test in tests/test_nanolm.py

**Implementation time:** ~45-60 minutes (most complex)  
**Testing time:** ~10 minutes (run pytest + debug)
**Run:** `bash run_hw4.sh moe_mini`
**Run time:** ~4 hours (MoE adds overhead)

**Success criteria:**
- Sparse routing works (each token → 1 expert)
- Gradients flow through router and experts
- No numerical instability or NaNs
- Training curves convergent

---

## 🗓️ Execution Timeline

### Parallel Execution Strategy:

**While Phase 1 baselines 123/999 finish (15:45-16:45):**
- Implement Norm Bias (~15 min)
- Run pytest to verify (~5 min)

**At 16:45 (after Phase 1 complete):**
- Run RoPE scaling (3 seeds, ~3 hours)
- Run SwiGLU (3 seeds, ~3 hours)
- Implement MoE (~45 min, in parallel)

**Next morning (after first ablations done):**
- Run Norm Bias (3 seeds, ~3 hours)
- Run MoE Mini (3 seeds, ~4 hours)

### Total Phase 2 Time:
- **Compute:** ~16-18 GPU hours
- **Wall-clock:** ~36-48 hours (can parallelize with 2 GPUs)
- **Implementation:** ~1 hour total

---

## 📊 Analysis Plan

After all ablations complete:

### 1. Rank by Improvement
```
Rank  Technique      Mean Improvement   Std    Consistent?
─────────────────────────────────────────────────────────
1.    [Best]         +0.XXX             0.00X  ✓/✗
2.    [2nd Best]     +0.XXX             0.00X  ✓/✗
3.    [3rd]          +0.XXX             0.00X  ✓/✗
4.    [4th]          +0.XXX             0.00X  ✓/✗
```

### 2. Statistical Significance
- **Baseline std:** Measure from 3 seeds (e.g., ±0.01)
- **For each technique:** Is improvement > 2 × baseline std?
- **Decision rule:** If improvement > 2σ, it's "real"

### 3. Consistency Check
- Plot all 3 seeds for each technique
- Look for outliers (seed that doesn't improve)
- Investigate if methodology issue

---

## 🎯 Phase 3: Stack Selection

**Decision rules:**
1. Include techniques with **consistent** improvement (all 3 seeds)
2. Include techniques with **significant** improvement (> 2σ baseline)
3. Prefer techniques with **minimal variance** (smooth convergence)
4. Consider **implementation complexity** (simpler is better for reproducibility)

**Example final stack:**
```yaml
# Hypothetical - will update after Phase 2
final_stack:
  rope_base: 1000000        # +0.015 ± 0.005 ✓
  rope_scale: "linear"
  mlp: swiglu               # +0.030 ± 0.008 ✓
  mlp_mult: 2.67
  norm_bias: true           # +0.008 ± 0.004 ✓
  # MoE excluded (high variance or instability)
```

**Expected:** Combined BPB < 0.95 (improvement ~0.05 from baseline)

---

## ✅ Ablation Checklist

### Pre-ablation:
- [ ] Baselines 123 and 999 complete
- [ ] All 3 baseline BPBs recorded
- [ ] Norm Bias implementation complete
- [ ] MoE implementation complete
- [ ] Code tested (pytest passes)

### RoPE Scaling:
- [ ] Run 3 seeds with rope_scaling config
- [ ] Record BPB for each seed
- [ ] Check if consistent improvement

### SwiGLU:
- [ ] Run 3 seeds with swiglu config
- [ ] Record BPB for each seed
- [ ] Check if consistent improvement

### Norm Bias:
- [ ] Run 3 seeds with norm_bias config
- [ ] Record BPB for each seed
- [ ] Verify bias parameter is used

### MoE Mini:
- [ ] Run 3 seeds with moe_mini config
- [ ] Record BPB for each seed
- [ ] Check router distribution (balanced?)
- [ ] Monitor for training instability

### Analysis:
- [ ] Calculate mean and std for each technique
- [ ] Rank by improvement
- [ ] Select techniques for final stack
- [ ] Update Phase 3 config

---

**Next Step:** Finish Phase 1 baselines, then implement Norm Bias and MoE! 🚀

