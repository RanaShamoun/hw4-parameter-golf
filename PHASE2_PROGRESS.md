# Phase 2: Ablation Study - Progress Monitor

**Start Time:** $(date)
**Expected Duration:** ~24-36 hours (sequential execution)
**Status:** ⏳ RUNNING

## 12 Runs: 4 Techniques × 3 Seeds

### Technique 1: RoPE Scaling (rope_base: 10000 → 100000)
- [ ] seed 42
- [ ] seed 123  
- [ ] seed 999

### Technique 2: SwiGLU (mlp: relu2 → swiglu)
- [ ] seed 42
- [ ] seed 123
- [ ] seed 999

### Technique 3: Norm Bias (learnable bias in RMSNorm)
- [ ] seed 42
- [ ] seed 123
- [ ] seed 999

### Technique 4: MoE Mini (Sparse Mixture of Experts - CUSTOM)
- [ ] seed 42
- [ ] seed 123
- [ ] seed 999

## Baseline for Comparison
- **BPB:** 1.6383 ± 0.0028
- **Seeds:** 42, 123, 999

## Expected Results

| Technique | Expected ΔBP | Expected BPB |
|-----------|-------------|-------------|
| RoPE | -0.015 | ~1.623 |
| SwiGLU | -0.030 | ~1.608 |
| Norm Bias | -0.008 | ~1.630 |
| MoE Mini | -0.040 | ~1.598 |

## Monitor Commands

```bash
# Real-time log
tail -f /tmp/phase2_batch.log

# Check specific result
cat /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/TECHNIQUE_seedXXX/metrics.json

# Extract all BPB values when done
for f in /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/*/metrics.json; do
  name=$(basename $(dirname $f))
  bpb=$(grep '"val_bpb"' $f | head -1 | grep -o '[0-9.]*' | head -1)
  echo "$name: $bpb"
done
```

## Next Steps After Phase 2 Completes

1. **Analyze ablation results** - compare BPB improvements
2. **Phase 3: Build final stack** - combine best techniques
3. **Leave-one-out ablation** - verify additive effects
4. **Phase 4: Compression & Report** - quantize and write report

