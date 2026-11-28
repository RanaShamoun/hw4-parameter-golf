# HW4 Parameter Golf Results

## Phase 1: Baseline Reproduction

| Seed | Config | Val BPB | Train Loss | Train Steps | Wall Clock (min) | Status |
|------|--------|---------|-----------|------------|-----------------|--------|
| 42   | L5_golf_mini_seed42 | - | - | - | - | ⏳ Pending |
| 123  | L5_golf_mini_seed123 | - | - | - | - | ⏳ Pending |
| 999  | L5_golf_mini_seed999 | - | - | - | - | ⏳ Pending |
| **Mean** | | - | - | - | - | |
| **Std**  | | - | - | - | - | |

**Expected:** BPB ~1.05 ± 0.03

---

## Phase 2: Ablation Studies (Individual Techniques)

### Technique 1: RoPE Scaling
| Seed | Val BPB | Improvement | Status |
|------|---------|-------------|--------|
| 42   | - | - | ⏳ Pending |
| 123  | - | - | ⏳ Pending |
| 999  | - | - | ⏳ Pending |
| **Mean** | - | - | |
| **Std**  | - | - | |

**Expected improvement:** +0.01-0.03

---

### Technique 2: SwiGLU
| Seed | Val BPB | Improvement | Status |
|------|---------|-------------|--------|
| 42   | - | - | ⏳ Pending |
| 123  | - | - | ⏳ Pending |
| 999  | - | - | ⏳ Pending |
| **Mean** | - | - | |
| **Std**  | - | - | |

**Expected improvement:** +0.02-0.04

---

### Technique 3: Norm Bias
| Seed | Val BPB | Improvement | Status |
|------|---------|-------------|--------|
| 42   | - | - | ⏳ Pending |
| 123  | - | - | ⏳ Pending |
| 999  | - | - | ⏳ Pending |
| **Mean** | - | - | |
| **Std**  | - | - | |

**Expected improvement:** +0.005-0.015

---

### Technique 4: MoE Mini ⭐
| Seed | Val BPB | Improvement | Status |
|------|---------|-------------|--------|
| 42   | - | - | ⏳ Pending |
| 123  | - | - | ⏳ Pending |
| 999  | - | - | ⏳ Pending |
| **Mean** | - | - | |
| **Std**  | - | - | |

**Expected improvement:** +0.03-0.08 (high variance)

---

## Phase 3: Final Stack

### Best Combination (TBD based on Phase 2)
| Seed | Val BPB | Status |
|------|---------|--------|
| 42   | - | ⏳ Pending |
| 123  | - | ⏳ Pending |
| 999  | - | ⏳ Pending |
| **Mean** | - | |
| **Std**  | - | |

**Expected:** < 0.95 BPB

---

## Phase 4: Leave-One-Out Ablation

(To be filled after Phase 3)

| Configuration | Val BPB | Contribution | Status |
|---------------|---------|--------------|--------|
| Stack (all)   | - | - | ⏳ |
| Stack - Technique1 | - | - | ⏳ |
| Stack - Technique2 | - | - | ⏳ |
| Stack - Technique3 | - | - | ⏳ |

---

## Compression Analysis

| Quantization | Compressor | Artifact Size (MB) | Bits/Param | BPB Cost | Status |
|---|---|---|---|---|---|
| FP32 | None | - | 32 | - | ⏳ |
| FP16 | None | - | 16 | - | ⏳ |
| INT8 | gzip | - | 8 | - | ⏳ |
| INT4 | gzip | - | 4 | - | ⏳ |

**Goal:** Artifact ≤ 6.5 MB with minimal BPB penalty

---

## Implementation Status

### Code Changes
- [ ] Norm Bias implementation in `models/gpt.py`
- [ ] MoE Layer implementation in `models/gpt.py`
- [ ] Causality test for norm_bias in `tests/test_nanolm.py`
- [ ] Causality test for MoE in `tests/test_nanolm.py`

### Deliverables
- [ ] Baseline configs created
- [ ] Ablation configs created
- [ ] Sweep file created
- [ ] Run script created
- [ ] All Phase 1 runs complete
- [ ] Phase 2 ablations complete
- [ ] Phase 3 stack complete
- [ ] Phase 4 leave-one-out complete
- [ ] Compression table filled
- [ ] 6-8 page report written
- [ ] Leaderboard row submitted

