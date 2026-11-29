# Phase 2: Ablation Launch Commands

**Reference:** Use these commands to launch each ablation study technique

---

## 📋 Prerequisites

Before launching Phase 2 ablations:

```bash
# 1. Verify Phase 1 is complete
ps aux | grep nanolm | grep -v grep  # Should show no processes or only baseline running

# 2. Check baseline results
ls results/*/metrics.json  # Should show 3 files

# 3. Verify configs exist
ls configs/ablations/*.yaml  # Should show all technique configs
```

---

## 🚀 Launch Commands

### Technique 1: RoPE Scaling (Config-only, no code changes)

```bash
# Launch all 3 seeds sequentially OR in parallel with & operator
bash run_hw4.sh rope_scaling seed42 &
bash run_hw4.sh rope_scaling seed123 &
bash run_hw4.sh rope_scaling seed999 &
wait  # Wait for all to complete

# Or launch with nohup to persist through logout
nohup bash run_hw4.sh rope_scaling seed42 > logs/rope_seed42.log 2>&1 &
nohup bash run_hw4.sh rope_scaling seed123 > logs/rope_seed123.log 2>&1 &
nohup bash run_hw4.sh rope_scaling seed999 > logs/rope_seed999.log 2>&1 &
```

### Technique 2: SwiGLU (Config-only, no code changes)

```bash
# Same as RoPE
nohup bash run_hw4.sh swiglu seed42 > logs/swiglu_seed42.log 2>&1 &
nohup bash run_hw4.sh swiglu seed123 > logs/swiglu_seed123.log 2>&1 &
nohup bash run_hw4.sh swiglu seed999 > logs/swiglu_seed999.log 2>&1 &
```

### Technique 3: Norm Bias (Needs implementation first)

```bash
# BEFORE RUNNING: Implement in nanolm/models/gpt.py and pass causality test
# 1. Implement RMSNorm.bias parameter
# 2. Run pytest to verify gradient flow
pytest tests/test_nanolm.py::test_norm_bias_causality -v

# Then launch:
nohup bash run_hw4.sh norm_bias seed42 > logs/norm_bias_seed42.log 2>&1 &
nohup bash run_hw4.sh norm_bias seed123 > logs/norm_bias_seed123.log 2>&1 &
nohup bash run_hw4.sh norm_bias seed999 > logs/norm_bias_seed999.log 2>&1 &
```

### Technique 4: MoE Mini (Needs implementation first)

```bash
# BEFORE RUNNING: Implement MoELayer in nanolm/models/gpt.py and add test
# 1. Create MoELayer class
# 2. Integrate into GPT forward pass
# 3. Add causality test in tests/test_nanolm.py
pytest tests/test_nanolm.py::test_moe_causality -v

# Then launch:
nohup bash run_hw4.sh moe_mini seed42 > logs/moe_seed42.log 2>&1 &
nohup bash run_hw4.sh moe_mini seed123 > logs/moe_seed123.log 2>&1 &
nohup bash run_hw4.sh moe_mini seed999 > logs/moe_seed999.log 2>&1 &
```

---

## 🔍 Monitoring

### Monitor all jobs
```bash
# Real-time process monitor
watch -n 10 "ps aux | grep nanolm | grep -v grep"

# Check GPU utilization
nvidia-smi  # or
watch -n 2 nvidia-smi

# Count jobs running
ps aux | grep nanolm | grep -v grep | wc -l  # Should match number of ablations

# Monitor specific run logs
tail -f logs/rope_seed42.log
tail -f logs/swiglu_seed123.log
# etc.
```

### Extract results as they finish
```bash
# After each run completes
for dir in results/*/; do
  echo "=== $(basename $dir) ==="
  tail -1 "$dir/eval_log.jsonl" | python3 -c "import sys, json; d=json.load(sys.stdin); print(f\"BPB: {d.get('bpb', '?')}, Loss: {d.get('loss', '?')}\")"
done
```

---

## 📊 Results Collection

After ALL Phase 2 runs complete, extract results:

```bash
# Create results summary
python3 << 'PYTHON'
import json
import os
from pathlib import Path

results = {}
for config_dir in Path("configs/ablations").glob("*.yaml"):
    technique = config_dir.stem.split("_seed")[0]
    seed = config_dir.stem.split("seed")[1]
    
    # Find corresponding result directory
    result_dirs = list(Path("results").glob(f"*{technique}*{seed}*"))
    if result_dirs:
        result_dir = result_dirs[0]
        metrics_file = result_dir / "metrics.json"
        if metrics_file.exists():
            with open(metrics_file) as f:
                metrics = json.load(f)
                if technique not in results:
                    results[technique] = []
                results[technique].append({
                    'seed': seed,
                    'bpb': metrics.get('bpb'),
                    'loss': metrics.get('loss')
                })

# Print summary
for technique, runs in sorted(results.items()):
    bpbs = [r['bpb'] for r in runs if r['bpb']]
    if bpbs:
        import statistics
        mean = statistics.mean(bpbs)
        stdev = statistics.stdev(bpbs) if len(bpbs) > 1 else 0
        print(f"{technique:15} | Mean BPB: {mean:.4f} ± {stdev:.4f} | Seeds: {[r['seed'] for r in runs]}")
PYTHON
```

---

## 🚨 Troubleshooting

### If a run crashes:
```bash
# 1. Check the log
tail -100 logs/technique_seedXX.log | head -50  # First error

# 2. Test implementation with smaller model
pytest tests/test_nanolm.py::test_technique_name -v

# 3. Re-run the failed seed
bash run_hw4.sh technique seed42
```

### If GPU memory error:
```bash
# Reduce batch size in config (but don't—keep consistent with baseline)
# Instead, kill other jobs to free memory
ps aux | grep nanolm | grep -v grep | awk '{print $2}' | head -1 | xargs kill

# Check available memory
nvidia-smi --query-gpu=memory.free --format=csv,nounits
```

### If results seem suspicious (much worse than baseline):
```bash
# 1. Check if correct config was used
grep -n "rope_base\|mlp_mult\|norm_bias\|moe" results/*/config.yaml

# 2. Verify training completed
wc -l results/*/eval_log.jsonl  # Should have many lines

# 3. Compare final BPB to baseline
paste <(tail -1 results/baseline*/eval_log.jsonl | jq .bpb) \
      <(tail -1 results/technique*/eval_log.jsonl | jq .bpb)
```

---

## ✅ Phase 2 Completion Checklist

```
Pre-launch:
  ☐ Phase 1 baseline runs complete (all 3 seeds)
  ☐ Norm Bias implemented and pytest passing
  ☐ MoE Mini implemented and pytest passing
  ☐ All technique config files exist

Execution:
  ☐ RoPE Scaling: 3 seeds launched
  ☐ SwiGLU: 3 seeds launched
  ☐ Norm Bias: 3 seeds launched
  ☐ MoE Mini: 3 seeds launched (12 total ablation runs)

Verification:
  ☐ All 12 runs completed successfully
  ☐ No NaN/Inf issues in any run
  ☐ Results extracted and recorded
  ☐ Mean ± std calculated for each technique

Analysis:
  ☐ Techniques ranked by improvement
  ☐ Statistical significance assessed
  ☐ Best 2-3 techniques selected for final stack
  ☐ Phase 3 config created
```

---

**Timeline:** Phase 2 ≈ 36-48 hours of GPU time (depending on parallelization)

