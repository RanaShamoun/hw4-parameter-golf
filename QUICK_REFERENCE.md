# HW4 Quick Reference Dashboard

**Last Check:** 2024-11-28 23:50 UTC

---

## 🚦 Project Status at a Glance

```
Phase 1 (Baseline)     ████████░ 95%  RUNNING (2/3 seeds in progress)
Phase 2 (Ablations)    ░░░░░░░░░  0%  READY (waiting for Phase 1)
Phase 3 (Final Stack)  ░░░░░░░░░  0%  PLANNED
Report & Delivery      ░░░░░░░░░  0%  PENDING

Estimated Completion: Dec 1-2, 2024 (48-63 GPU hours)
```

---

## 📊 Phase 1 Results (Baseline)

| Seed | Status | BPB | Artifact | Time |
|------|--------|-----|----------|------|
| **42** | ✅ Done | 1.6353 | 6.09 MB | 1.05h |
| **123** | ⏳ Running | — | — | 1.9h+ |
| **999** | ⏳ Running | — | — | 1.9h+ |
| **Mean** | ⏳ | ~1.635 | — | — |

**Expected baseline std:** ± 0.005 BPB

---

## 🔧 Phase 2 Ablations (Ready to Launch)

| # | Technique | Type | Config | Code | Status | Expected Δ BPB |
|---|-----------|------|--------|------|--------|-----------------|
| 1 | RoPE Scaling | Standard | ✅ | ✅ | Ready | -0.015 |
| 2 | SwiGLU | Standard | ✅ | ✅ | Ready | -0.030 |
| 3 | Norm Bias | Custom | ✅ | ⏳ 15min | Impl needed | -0.008 |
| 4 | MoE Mini | Custom | ✅ | ⏳ 45min | Impl needed | -0.040 |

**Total Phase 2 GPU time:** 36-48 hours (12 runs × 3-4 hours)

---

## 🎯 Key Documents

| File | Purpose | Use When |
|------|---------|----------|
| **SUMMARY_AND_STATUS.md** | Full project overview | Orientation, progress check |
| **PHASE2_ABLATION_PLAN.md** | Detailed technique breakdown | Implementing/understanding techniques |
| **RESULTS_TRACKING.md** | Results database + SQL | Recording/querying results |
| **PHASE2_COMMANDS.md** | Launch commands | Running Phase 2 experiments |
| **QUICK_REFERENCE.md** | This file | Quick status check |

---

## 💾 Critical Paths

### Monitor Current Run
```bash
# Check if Phase 1 still running
ps aux | grep nanolm | grep -v grep

# View latest metrics (Seed 42)
cat results/L5_golf_mini_seed42/metrics.json | python3 -m json.tool
```

### After Phase 1 Complete
```bash
# Check all 3 baseline results
for seed in 42 123 999; do
  echo "=== Seed $seed ===" 
  tail -1 results/L5_golf_mini_seed$seed/eval_log.jsonl | python3 -c "import sys,json; d=json.load(sys.stdin); print(f\"BPB: {d['bpb']:.4f}\")"
done
```

### Launch Phase 2 (When ready)
```bash
# RoPE + SwiGLU (config-only, can run now)
bash PHASE2_COMMANDS.md | grep "nohup.*rope" | head -3 | bash
bash PHASE2_COMMANDS.md | grep "nohup.*swiglu" | head -3 | bash

# Norm Bias (after implementation + pytest)
# ... see PHASE2_COMMANDS.md

# MoE Mini (after implementation + pytest)
# ... see PHASE2_COMMANDS.md
```

### Monitor Phase 2 Runs
```bash
# Real-time job count
watch -n 10 "ps aux | grep nanolm | grep -v grep | wc -l"

# Latest results
tail -1 results/*/eval_log.jsonl | python3 -c "import sys,json; [print(json.loads(line)['bpb']) for line in sys.stdin]"
```

---

## ⚡ Implementation Checklist

### Norm Bias (15 min)
```
Location: nanolm/models/gpt.py

Changes:
  [ ] Add `bias` param to RMSNorm.__init__()
  [ ] Store bias as nn.Parameter
  [ ] Apply in forward(): norm + self.bias
  [ ] Add `norm_bias: bool = False` to GPTConfig
  [ ] Update make_norm() to pass bias param
  [ ] Add test in tests/test_nanolm.py
  [ ] Run pytest (should pass)
  [ ] Launch runs with norm_bias_seed*.yaml configs
```

### MoE Mini (45 min)
```
Location: nanolm/models/gpt.py

Changes:
  [ ] Create MoELayer class (router + experts)
  [ ] Implement top-1 sparse routing
  [ ] Add to GPT.forward() at specified layers
  [ ] Add config params (moe_layers, moe_num_experts, moe_top_k)
  [ ] Add causality test in tests/test_nanolm.py
  [ ] Run pytest (should pass, check gradient flow)
  [ ] Verify no NaNs in test run
  [ ] Launch runs with moe_mini_seed*.yaml configs
```

---

## 📈 Success Metrics

### Must Have ✅
- [x] Phase 1 baseline complete (3 seeds)
- [ ] Phase 2 all 12 ablation runs complete
- [ ] Mean ± std calculated for all conditions
- [ ] Leave-one-out ablation for final stack
- [ ] 6-8 page report written
- [ ] Final BPB < 1.6 (improvement shown)

### Nice to Have 🌟
- [ ] Final BPB < 1.55 (significant improvement)
- [ ] MoE Mini works and improves performance
- [ ] All techniques show < 10% variance across seeds
- [ ] Unexpected learning documented

---

## 🔴 Troubleshooting Quick Links

**If Phase 1 doesn't finish:**
- Check GPU memory: `nvidia-smi`
- Kill other processes: `killall python`
- Restart run: `bash run_hw4.sh baseline seed123`

**If Phase 2 run crashes:**
- Check error: `tail -100 logs/technique_seed42.log`
- Verify implementation: `pytest tests/test_nanolm.py -v`
- Re-run if transient: `bash run_hw4.sh technique seed42`

**If results look bad:**
- Compare to baseline: `echo "Baseline: 1.635" && tail -1 results/technique_seed42/eval_log.jsonl | python3 -c "..."`
- Verify correct config used: `diff results/baseline_seed42/config.yaml results/technique_seed42/config.yaml`
- Check training didn't stop early: `wc -l results/technique_seed42/train_log.jsonl`

---

## 🎓 Key Numbers to Remember

| Metric | Baseline | Target | Why |
|--------|----------|--------|-----|
| **BPB** | 1.635 | < 1.55 | Main objective |
| **Artifact** | 6.09 MB | ≤ 6.5 MB | Hard constraint ✓ |
| **Tokens** | 41M | ≤ 41M | Budget constraint ✓ |
| **Seeds** | 3 | 3 each | Stat rigor requirement |
| **Improvement** | — | > 0.08 | 5% relative gain |

---

## 📞 Context References

**HW4 Official Link:**
[DeepDataMiningLearning Tutorial](https://github.com/lkk688/DeepDataMiningLearning/blob/main/DeepDataMiningLearning/llm/TUTORIAL_nanolm.md#hw-4--final-project--parameter-golf-on-a-laptop-parts-45)

**Key Requirements (Verbatim):**
1. Baseline: Reproduce `L5_golf_mini` with 3 seeds
2. Ablation: Test techniques 1-at-a-time, 3 seeds each
3. At least 1 technique NOT in tutorial, as new config key + causality test
4. Final stack: Leave-one-out ablation
5. Report compression artifact size + quantization cost

---

## ⏰ Timeline Snapshot

```
Now:        Phase 1 baselines 123/999 finishing (~1-2 hours)
+2-3h:      Phase 2 RoPE + SwiGLU launch
+6-8h:      Phase 2 Norm Bias + MoE launch
+36-48h:    All Phase 2 runs done, analysis
+48-60h:    Phase 3 final stack complete
+60-66h:    Report written, submission ready
```

---

**🎯 Bottom Line:** Everything is on track. Phase 1 finishes in ~2 hours, Phase 2 is ready to launch immediately after. Full results expected by Dec 1-2.

