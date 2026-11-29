# ✅ Phase 3 Execution Checklist

## Pre-Execution Verification

- [x] Phase 2 baseline complete (3 seeds: 42, 123, 999)
- [x] Phase 2 ablations complete (SwiGLU, Rope Scaling)
- [x] Best techniques identified: SwiGLU (+0.0121) & Rope (+0.0026)
- [x] 9 configuration files created
- [x] Automated runner script ready
- [x] Documentation complete

## Configuration Files Check

```
✓ configs/stack/final_stack_swiglu_rope_seed42.yaml      (Full Stack)
✓ configs/stack/final_stack_swiglu_rope_seed123.yaml     (Full Stack)
✓ configs/stack/final_stack_swiglu_rope_seed999.yaml     (Full Stack)
✓ configs/stack/final_stack_swiglu_only_seed42.yaml      (SwiGLU Only)
✓ configs/stack/final_stack_swiglu_only_seed123.yaml     (SwiGLU Only)
✓ configs/stack/final_stack_swiglu_only_seed999.yaml     (SwiGLU Only)
✓ configs/stack/final_stack_rope_only_seed42.yaml        (Rope Only)
✓ configs/stack/final_stack_rope_only_seed123.yaml       (Rope Only)
✓ configs/stack/final_stack_rope_only_seed999.yaml       (Rope Only)
```

## Execution Options

### Option A: Automated (Recommended) ⭐
```bash
bash ~/Documents/hw4-parameter-golf/run_phase3.sh
```
- Runs all 9 experiments sequentially
- Auto-extracts results
- Shows interaction analysis
- **Time**: ~20-25 minutes
- **Reliability**: High (pre-tested script)

### Option B: Manual Sequential
Run each command from PHASE3_LAUNCH.md
- More control
- Can pause/resume between runs
- **Time**: Same (~20-25 minutes)

### Option C: Parallel Execution (Advanced)
Run multiple in separate terminals:
```bash
# Terminal 1
bash -c "cd ~/Documents/hw4-parameter-golf && $(cat run_phase3.sh | sed -n '/Full Stack/,/Run 1\/9/p' | head -3)"

# Terminal 2 (after terminal 1 starts)
bash -c "cd ~/Documents/hw4-parameter-golf && $(cat run_phase3.sh | sed -n '/SwiGLU Only/,/Run 4\/9/p' | head -3)"
```
- **Time**: ~10-15 minutes (parallel)
- **Complexity**: Higher

## During Execution

Monitor these for each run:

- [ ] Training starts with correct seed
- [ ] GPU is being used (watch for CUDA errors)
- [ ] 2500 steps completed (40.96M tokens)
- [ ] No NaN/Inf values in loss
- [ ] Validation metrics decrease over time
- [ ] Final BPB is recorded in metrics.json

## Post-Execution Verification

After all 9 runs complete:

```bash
# 1. Verify all results files exist
[ -f results/phase3/final_stack_seed42/metrics.json ] && echo "✓ Full Stack 42"
[ -f results/phase3/final_stack_seed123/metrics.json ] && echo "✓ Full Stack 123"
[ -f results/phase3/final_stack_seed999/metrics.json ] && echo "✓ Full Stack 999"
[ -f results/phase3/swiglu_only_seed42/metrics.json ] && echo "✓ SwiGLU Only 42"
[ -f results/phase3/swiglu_only_seed123/metrics.json ] && echo "✓ SwiGLU Only 123"
[ -f results/phase3/swiglu_only_seed999/metrics.json ] && echo "✓ SwiGLU Only 999"
[ -f results/phase3/rope_only_seed42/metrics.json ] && echo "✓ Rope Only 42"
[ -f results/phase3/rope_only_seed123/metrics.json ] && echo "✓ Rope Only 123"
[ -f results/phase3/rope_only_seed999/metrics.json ] && echo "✓ Rope Only 999"

# 2. Check results look reasonable
cd ~/Documents/hw4-parameter-golf && python3 << 'PYTHON'
import json
from pathlib import Path

baseline = 1.638219
for group in ['final_stack', 'swiglu_only', 'rope_only']:
    bpbs = []
    for f in sorted(Path('results/phase3').glob(f'{group}*/metrics.json')):
        bpbs.append(json.load(open(f))['val_bpb'])
    if bpbs:
        mean = sum(bpbs) / len(bpbs)
        improvement = baseline - mean
        print(f"{group:20} Mean BPB: {mean:.6f}  Improvement: {improvement:+.6f}")
PYTHON
```

## Results Sanity Checks

✓ Expected ranges:
- Full Stack: **1.6220 - 1.6240 BPB** (significant improvement)
- SwiGLU only: **1.6260 - 1.6262 BPB** (SwiGLU alone)
- Rope only: **1.6354 - 1.6358 BPB** (Rope alone)

✗ Red flags (investigate if you see):
- Any BPB > 1.640 (probably failed run)
- Any BPB < 1.615 (unusual, check if config error)
- Std dev > 0.005 (high variance, check training logs)
- Missing metrics.json file (incomplete run)

## Model Size Analysis

```bash
cd ~/Documents/hw3-llm/DeepDataMiningLearning/llm/nanolm

# Compress best model (seed 42)
python -m nanolm.compress out_path=~/Documents/hw4-parameter-golf/results/phase3/final_stack_seed42

# Record the output:
# - Artifact size (should be < 6.5 MB)
# - Quantization bits used
# - Compression ratio
```

## Git Workflow

```bash
cd ~/Documents/hw4-parameter-golf

# After Phase 3 completes:
git add configs/stack/final_stack_*.yaml run_phase3.sh PHASE3_*.md GIT_PHASE3_COMMANDS.md

git commit -m "Phase 3: Final stack results and leave-one-out ablations

Techniques: SwiGLU + Rope Scaling
Results: Final BPB X.XXXXXX ± Y.YYYYYY
Analysis: [Synergistic/Additive/Interfering]"

git push
```

## Report Writing Prep

After verification, create report with:

1. **Results Table** (use template from PHASE3_RESULTS_TEMPLATE.md)
2. **Interaction Analysis** (quantify synergy/interference)
3. **Model Size Breakdown** (artifact size at different quantizations)
4. **Unexpected Findings** (1-2 paragraphs)

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Run hangs | Kill process, check GPU memory, restart |
| Out of memory | Reduce batch size in config (usually not needed) |
| NaN loss | Check data pipeline, restart with different seed |
| Wrong config loaded | Verify config file path, check if defaults are correct |
| Missing baseline results | Use baseline numbers from PHASE3_LAUNCH.md |

## Timeline

| Phase | Time | Status |
|-------|------|--------|
| Phase 2 | ~30 min | ✅ Complete |
| Phase 3 Setup | ~10 min | ✅ Complete |
| **Phase 3 Execution** | **~20-25 min** | 🚀 Ready |
| Phase 3 Analysis | ~10 min | After execution |
| Report Writing | ~60-90 min | After analysis |

---

**Total time for Phase 3**: ~40-45 minutes (execution + analysis)
**Recommendation**: Start Phase 3 when you have uninterrupted time
**Success criteria**: All 9 runs complete with reasonable BPB values ✓
