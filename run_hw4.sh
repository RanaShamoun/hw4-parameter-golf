#!/bin/bash
# HW4 Parameter Golf: Training Script
# Usage: bash run_hw4.sh [phase] [optional_config]
# Examples:
#   bash run_hw4.sh baseline           # Run all 3 baseline seeds
#   bash run_hw4.sh rope_scaling       # Run all RoPE scaling seeds
#   bash run_hw4.sh baseline_seed42    # Run one specific config

set -e

TUTORIAL_DIR="/home/010945389@SJSUAD/Documents/hw3-llm/DeepDataMiningLearning/llm"
HW4_DIR="/home/010945389@SJSUAD/Documents/hw4-parameter-golf"
PYTHON="python3"

cd "$TUTORIAL_DIR"

PHASE="${1:-baseline}"

case "$PHASE" in
  baseline)
    echo "=== Phase 1: Baseline Reproduction (3 seeds) ==="
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/baseline/L5_golf_mini_seed42.yaml" --output-dir "$HW4_DIR/results"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/baseline/L5_golf_mini_seed123.yaml" --output-dir "$HW4_DIR/results"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/baseline/L5_golf_mini_seed999.yaml" --output-dir "$HW4_DIR/results"
    ;;
  rope_scaling)
    echo "=== Phase 2: RoPE Scaling (3 seeds) ==="
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/rope_scaling_seed42.yaml" --output-dir "$HW4_DIR/results"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/rope_scaling_seed123.yaml" --output-dir "$HW4_DIR/results"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/rope_scaling_seed999.yaml" --output-dir "$HW4_DIR/results"
    ;;
  swiglu)
    echo "=== Phase 2: SwiGLU (3 seeds) ==="
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/swiglu_seed42.yaml" --output-dir "$HW4_DIR/results"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/swiglu_seed123.yaml" --output-dir "$HW4_DIR/results"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/swiglu_seed999.yaml" --output-dir "$HW4_DIR/results"
    ;;
  norm_bias)
    echo "=== Phase 2: Norm Bias (3 seeds) ==="
    echo "⚠️ Requires norm_bias implementation in models/gpt.py"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/norm_bias_seed42.yaml" --output-dir "$HW4_DIR/results"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/norm_bias_seed123.yaml" --output-dir "$HW4_DIR/results"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/norm_bias_seed999.yaml" --output-dir "$HW4_DIR/results"
    ;;
  moe_mini)
    echo "=== Phase 2: MoE Mini (3 seeds) ==="
    echo "⚠️ Requires MoE implementation in models/gpt.py"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/moe_mini_seed42.yaml" --output-dir "$HW4_DIR/results"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/moe_mini_seed123.yaml" --output-dir "$HW4_DIR/results"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/ablations/moe_mini_seed999.yaml" --output-dir "$HW4_DIR/results"
    ;;
  final_stack)
    echo "=== Phase 3: Final Stack (3 seeds) ==="
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/stack/final_stack.yaml" --output-dir "$HW4_DIR/results"
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/stack/final_stack.yaml" --output-dir "$HW4_DIR/results" seed=123
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/stack/final_stack.yaml" --output-dir "$HW4_DIR/results" seed=999
    ;;
  single)
    echo "=== Running single config: $2 ==="
    $PYTHON -m nanolm.train -c "$HW4_DIR/configs/$2" --output-dir "$HW4_DIR/results"
    ;;
  *)
    echo "Usage: bash run_hw4.sh [baseline|rope_scaling|swiglu|norm_bias|moe_mini|final_stack|single <config>]"
    exit 1
    ;;
esac

echo "✓ Training complete!"
