# Quick Start: Phase 2 Ablation Runs

## Setup (One-time)

```bash
cd /home/010945389@SJSUAD/Documents/hw3-llm/DeepDataMiningLearning/llm
```

## Run All 12 Ablations

You can run them in parallel (with multiple GPUs) or sequentially.

### Option 1: Run All in Background (Parallel)

```bash
# RoPE Scaling (3 seeds)
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/rope_scaling_seed42.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/rope_scaling_seed42 > /tmp/rope42.log 2>&1 &
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/rope_scaling_seed123.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/rope_scaling_seed123 > /tmp/rope123.log 2>&1 &
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/rope_scaling_seed999.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/rope_scaling_seed999 > /tmp/rope999.log 2>&1 &

# SwiGLU (3 seeds)
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/swiglu_seed42.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/swiglu_seed42 > /tmp/swiglu42.log 2>&1 &
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/swiglu_seed123.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/swiglu_seed123 > /tmp/swiglu123.log 2>&1 &
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/swiglu_seed999.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/swiglu_seed999 > /tmp/swiglu999.log 2>&1 &

# Norm Bias (3 seeds)
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/norm_bias_seed42.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/norm_bias_seed42 > /tmp/norm42.log 2>&1 &
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/norm_bias_seed123.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/norm_bias_seed123 > /tmp/norm123.log 2>&1 &
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/norm_bias_seed999.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/norm_bias_seed999 > /tmp/norm999.log 2>&1 &

# MoE Mini (3 seeds)
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/moe_mini_seed42.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/moe_mini_seed42 > /tmp/moe42.log 2>&1 &
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/moe_mini_seed123.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/moe_mini_seed123 > /tmp/moe123.log 2>&1 &
nohup python3 -m nanolm.train /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/moe_mini_seed999.yaml --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/moe_mini_seed999 > /tmp/moe999.log 2>&1 &
```

Then monitor with:
```bash
tail -f /tmp/rope42.log  # or any other log
ps aux | grep nanolm.train  # see active jobs
```

### Option 2: Run One at a Time (Sequential)

```bash
# Example: Run one seed of rope_scaling first to verify setup
python3 -m nanolm.train \
  /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/rope_scaling_seed42.yaml \
  --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/rope_scaling_seed42

# When done, run next one:
python3 -m nanolm.train \
  /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/rope_scaling_seed123.yaml \
  --save_path /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/rope_scaling_seed123

# ... continue for all 12
```

## Monitor Results

After runs complete, check BPB scores:

```bash
# View all results
for dir in /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/*/; do
  name=$(basename "$dir")
  bpb=$(tail -1 "$dir/eval_final.txt" 2>/dev/null || echo "RUNNING")
  echo "$name: $bpb"
done

# Or manually check one:
cat /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations/rope_scaling_seed42/eval_final.txt
```

## Expected Results Summary

After all runs complete, you should have:

| Technique | Seed 42 | Seed 123 | Seed 999 | Mean ± Std |
|-----------|---------|----------|----------|-----------|
| Baseline | 1.6353 | 1.6388 | 1.6408 | 1.6383 ± 0.0028 |
| RoPE | ~1.620 | ~1.623 | ~1.625 | ~1.623 ± ? |
| SwiGLU | ~1.608 | ~1.611 | ~1.613 | ~1.611 ± ? |
| Norm Bias | ~1.630 | ~1.632 | ~1.634 | ~1.632 ± ? |
| MoE | ~1.558 | ~1.562 | ~1.564 | ~1.561 ± ? |

**Success Criteria:**
- Each ablation BPB < 1.6383 (better than baseline)
- MoE should show largest improvement (~0.08 BPB)
- Results reproducible across 3 seeds (low std)

## Extracting Final Metrics

After Phase 2 completes, extract BPB values:

```bash
cd /home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/ablations

# Create summary table
echo "Technique,Seed,BPB" > summary.csv
for dir in */; do
  name=$(basename "$dir" | sed 's/_seed[0-9]*$//')
  seed=$(basename "$dir" | grep -o 'seed[0-9]*')
  bpb=$(tail -1 "$dir/eval_final.txt" 2>/dev/null)
  echo "$name,$seed,$bpb" >> summary.csv
done

cat summary.csv
```

## Troubleshooting

**If a run fails:**
1. Check log file: `tail -100 /tmp/rope42.log`
2. Verify config exists: `ls /home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/ablations/rope_scaling_seed42.yaml`
3. Ensure nanolm installed: `python3 -c "from nanolm.models import build_model; print('OK')"`

**If NaNs occur:**
- May happen with MoE routing instability
- Try different learning rate or gradient clipping
- Check gradient flow with test suite first

**Expected run time:**
- Each run: ~2-3 hours on GPU
- 12 runs sequentially: ~24-36 hours
- 12 runs in parallel (with multiple GPUs): ~2-3 hours

